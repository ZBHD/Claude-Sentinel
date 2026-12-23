#requires -Version 7.0
<#
.SYNOPSIS
    校验 Claude Sentinel 仓库的目录治理、禁止入库路径与高置信度凭据特征。

.DESCRIPTION
    该脚本为只读、幂等的本地与 CI 通用门禁，执行以下检查：
    1. 必备治理文件与目录是否存在；
    2. Git 待跟踪文件中是否包含 Temp、运行日志、真实环境文件、私钥、
       本地数据库或缓存目录；
    3. 文本文件中是否存在高置信度的 Anthropic Key、GitHub Token、
       AWS Access Key 或私钥块特征。

.PARAMETER 无
    本脚本不接受业务参数。

.EXAMPLE
    pwsh -NoProfile -File ./Tools/check-repo-hygiene.ps1

.NOTES
    依赖：PowerShell 7+ 与 Git。脚本只读，不修改工作区或 Git 历史。
    退出码：0 表示通过，1 表示发现治理问题，2 表示无法定位 Git 仓库。
#>

[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = @(& git rev-parse --show-toplevel 2>$null) | Select-Object -First 1
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace([string]$repoRoot)) {
    Write-Host '无法定位 Git 仓库根目录，请在仓库内运行本脚本。' -ForegroundColor Red
    exit 2
}

$repoRoot = ([string]$repoRoot).Trim()
$exitCode = 0

Push-Location -LiteralPath $repoRoot
try {
    $errors = [System.Collections.Generic.List[string]]::new()

    $requiredPaths = @(
        'AGENTS.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'README.md',
        '.gitignore',
        '.gitattributes',
        '.editorconfig',
        'Code/AGENTS.md',
        '.github/CODEOWNERS',
        '.github/PULL_REQUEST_TEMPLATE.md',
        '.github/ISSUE_TEMPLATE/config.yml',
        '.github/workflows/repo-validation.yml',
        '.github/workflows/pr-governance.yml',
        'Docs/ADR',
        'Docs/Design',
        'Docs/Plans',
        'Docs/References',
        'Docs/Troubleshooting',
        'Logs/Dev',
        'Logs/Runtime/.gitkeep',
        'Tools/check-repo-hygiene.ps1',
        'Deploy'
    )

    foreach ($requiredPath in $requiredPaths) {
        if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $requiredPath))) {
            $errors.Add("缺少必备治理路径：$requiredPath")
        }
    }

    $candidates = @(
        & git -c core.quotepath=false ls-files --cached --others --exclude-standard
    )
    if ($LASTEXITCODE -ne 0) {
        Write-Host '无法枚举 Git 待跟踪文件。' -ForegroundColor Red
        exit 2
    }
    $candidates = @($candidates | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Sort-Object -Unique)

    $secretRules = @(
        [pscustomobject]@{
            Name    = 'Anthropic API Key'
            Pattern = ('sk-' + 'ant-[A-Za-z0-9_-]{24,}')
        },
        [pscustomobject]@{
            Name    = 'GitHub Token'
            Pattern = ('(?:ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{30,}|' +
                'github_pat_[A-Za-z0-9_]{40,}')
        },
        [pscustomobject]@{
            Name    = 'AWS Access Key ID'
            Pattern = 'AKIA[0-9A-Z]{16}'
        },
        [pscustomobject]@{
            Name    = 'Private Key Block'
            Pattern = ('-----BEGIN ' + '(?:RSA |EC |OPENSSH |DSA )?' + 'PRIVATE KEY-----|' +
                '-----BEGIN PGP ' + 'PRIVATE KEY BLOCK-----')
        }
    )

    foreach ($relativePath in $candidates) {
        $normalized = $relativePath -replace '\\', '/'
        $reason = $null

        if ($normalized -match '^Temp/') {
            $reason = 'Temp/ 为本地临时区，不得纳入 Git'
        }
        elseif ($normalized -like 'Logs/Runtime/*' -and $normalized -ne 'Logs/Runtime/.gitkeep') {
            $reason = 'Logs/Runtime/ 仅允许保留 .gitkeep'
        }
        elseif ($normalized -match '(^|/)\.env(\.[^/]+)?$' -and $normalized -notmatch '\.env\.example$') {
            $reason = '真实环境文件不得入库，仅允许提交 .env.example'
        }
        elseif ($normalized -match '\.(pem|key|p12|pfx|jks|keystore)$') {
            $reason = '证书、私钥或密钥库文件不得入库'
        }
        elseif ($normalized -match '^Deploy/.*\.(db|db-journal|db-shm|db-wal|sqlite|sqlite3)$') {
            $reason = '本地数据库文件不得入库'
        }
        elseif ($normalized -match '(^|/)(node_modules|__pycache__|\.venv|venv|\.pytest_cache|\.mypy_cache|\.ruff_cache|\.idea|\.vscode)(/|$)') {
            $reason = '依赖、缓存或本地编辑器目录不得入库'
        }

        if ($null -ne $reason) {
            $errors.Add("${normalized}：$reason")
            continue
        }

        $fullPath = Join-Path $repoRoot $normalized
        if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
            continue
        }

        $fileInfo = Get-Item -LiteralPath $fullPath
        if ($fileInfo.Length -gt 1048576) {
            continue
        }

        $bytes = [System.IO.File]::ReadAllBytes($fullPath)
        if ($bytes -contains 0) {
            continue
        }

        $text = [System.Text.Encoding]::UTF8.GetString($bytes)
        $lines = $text -split "`r?`n"
        for ($index = 0; $index -lt $lines.Count; $index++) {
            $line = $lines[$index]
            foreach ($rule in $secretRules) {
                if ($line -match $rule.Pattern) {
                    $lineNumber = $index + 1
                    $errors.Add("${normalized}:${lineNumber} 疑似包含 $($rule.Name)，请移除真实凭据或改为明确占位值")
                }
            }
        }
    }

    if ($errors.Count -gt 0) {
        Write-Host "仓库卫生校验失败，共 $($errors.Count) 项：" -ForegroundColor Red
        foreach ($item in $errors) {
            Write-Host "  - $item" -ForegroundColor Red
        }
        $exitCode = 1
    }
    else {
        Write-Host "[通过] 仓库卫生校验通过：$($requiredPaths.Count) 项治理路径完整，已检查 $($candidates.Count) 个待跟踪文件。" -ForegroundColor Green
    }
}
finally {
    Pop-Location
}

exit $exitCode
