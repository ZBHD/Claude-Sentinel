# 工作区治理基线设计

- 日期：2026-12-23
- 状态：已落地

## 目标

为 Claude Sentinel 建立一套可执行、可扩展、不过度绑定特定技术栈的工程基线，使后续产品开发从第一天起具备清晰的目录边界、变更记录、安全底线与验证入口。

## 结构设计

```text
.github/
  ISSUE_TEMPLATE/
  workflows/
  CODEOWNERS
  PULL_REQUEST_TEMPLATE.md
Code/
  AGENTS.md
Docs/
  ADR/
  Design/
  Plans/
  References/
  Troubleshooting/
Logs/
  Dev/<github-login>/
  Runtime/
Tools/
  check-repo-hygiene.ps1
Deploy/
Temp/                     # Git 忽略
```

各目录的允许与禁止内容、分支模型和交付门禁以根目录 [`AGENTS.md`](../../AGENTS.md) 为唯一权威来源，本设计不重复维护规则文本。

## 质量门禁

### 本地与 CI 通用门禁

`Tools/check-repo-hygiene.ps1` 校验：

1. 必备治理文件和目录存在；
2. `Temp/`、运行日志、真实环境文件、敏感扩展名、本地数据库及缓存目录未被纳入 Git；
3. 待提交文件中不存在高置信度的 Anthropic Key、GitHub Token、AWS Access Key 或私钥块特征。

`repo-validation.yml` 在 `main` 推送、PR 和手动触发时运行上述脚本。

### PR 治理门禁

`pr-governance.yml` 校验 PR 标题是否符合中文类型前缀，并在 PR 更新时输出变更规模、文档/日志配套情况与高风险路径摘要。标题不合规会阻断检查。

工作流引用的第三方 Action 固定到完整提交 SHA，并通过 `.github/dependabot.yml` 每周检查 GitHub Actions 更新；升级 PR 必须重新通过两条流水线后合入。

## 决策记录

目录与 Git 治理的取舍见 [`ADR-001`](../ADR/2026-12-23-adr-001-workspace-layout-and-git-governance.md)。

## 后续演进

1. 明确 Claude Sentinel 的产品问题、目标用户与首个里程碑，写入 `Docs/Plans/`。
2. 以 ADR 确定技术栈、运行时版本、依赖管理和模块边界。
3. 选型完成后补充 `Code/AGENTS.md`、`README.md` 与 CI 构建测试流水线。
4. 根据实际部署目标增加 `Deploy/` 模板、环境变量示例与回滚说明。
