# Claude Sentinel

Claude Sentinel 项目仓库。当前已完成工程治理基线、Git 跟踪与顶层目录骨架；产品边界、技术选型和首个可交付里程碑将在后续 ADR 与实施计划中确定。

## 当前目录

```text
.
├── .github/              # CI、PR 治理、Issue/PR 模板与 CODEOWNERS
├── Code/                 # 产品源码与测试（技术栈待 ADR 确定）
├── Docs/
│   ├── ADR/              # 架构决策记录
│   ├── Design/           # 架构与模块设计
│   ├── Plans/            # 实施计划
│   ├── References/       # 脱敏参考资料
│   └── Troubleshooting/  # 通用排障指南
├── Logs/
│   ├── Dev/              # 按 GitHub 账号隔离的开发日志（纳入 Git）
│   └── Runtime/          # 本地运行日志（Git 忽略）
├── Tools/                # 测试、诊断与仓库治理工具
├── Deploy/               # 可共享部署模板与变量示例
├── Temp/                 # 本地临时区（Git 忽略）
├── AGENTS.md             # 工作区总规范
├── CONTRIBUTING.md       # 协作与贡献流程
└── SECURITY.md           # 安全策略
```

## 核心入口

- 工作区总规范：[AGENTS.md](AGENTS.md)
- 协作与 PR 流程：[CONTRIBUTING.md](CONTRIBUTING.md)
- 源码编码规范：[Code/AGENTS.md](Code/AGENTS.md)
- 安全策略：[SECURITY.md](SECURITY.md)
- 治理设计：[Docs/Design/2026-12-23-workspace-governance-baseline.md](Docs/Design/2026-12-23-workspace-governance-baseline.md)
- 治理决策：[Docs/ADR/2026-12-23-adr-001-workspace-layout-and-git-governance.md](Docs/ADR/2026-12-23-adr-001-workspace-layout-and-git-governance.md)

## 本地校验

```powershell
pwsh -NoProfile -File ./Tools/check-repo-hygiene.ps1
```

官方仓库：<https://github.com/ZBHD/Claude-Sentinel>
