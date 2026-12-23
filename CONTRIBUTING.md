# Claude Sentinel 协作与贡献指南

本指南补充 [`AGENTS.md`](AGENTS.md)，说明从准备环境到合入 `main` 的标准流程。

## 1. 仓库与权限

- 官方仓库：<https://github.com/ZBHD/Claude-Sentinel>
- 远端名：`origin`
- 稳定主干：`main`
- 所有变更通过短期分支与 Pull Request 合入，仓库初始化提交除外。

## 2. 开始工作

```powershell
git status --short --branch
git fetch origin --prune
git switch main
git pull --ff-only
git switch -c docs/improve-governance
```

分支前缀使用 `feat/`、`fix/`、`docs/`、`chore/` 或 `hotfix/`，主题使用简洁小写英文与连字符。开始编辑前先阅读 [`AGENTS.md`](AGENTS.md)；涉及源码时还必须阅读 [`Code/AGENTS.md`](Code/AGENTS.md)。

## 3. 变更要求

1. 架构、接口、配置、部署、依赖或重要功能变更先更新 `Docs/Plans/`、`Docs/Design/` 或 `Docs/ADR/`。
2. 源码改动保持在受影响的最小范围，并补齐对应测试。
3. 每次任务都在 `Logs/Dev/<GitHub账号小写>/YYYY-MM-DD.md` 记录目标、过程、根因或判断、方案、验证与后续事项。
4. 提交前运行受影响范围的测试或检查，并执行仓库卫生校验：

   ```powershell
   pwsh -NoProfile -File ./Tools/check-repo-hygiene.ps1
   ```

5. 检查 `git diff` 与 `git status`，确认未包含 `Temp/`、`Logs/Runtime/`、真实 `.env`、数据库或凭据。

## 4. 提交规范

提交说明只使用中文，格式为 `<类型>: <简明中文说明>`：

```text
文档: 初始化项目目录与治理规范
新增: 增加配置加载模块
修复: 处理空配置导致的启动异常
测试: 补充配置解析回归用例
```

允许类型：`新增`、`修复`、`优化`、`重构`、`文档`、`测试`、`配置`、`安全`、`回滚`、`发布`、`同步`。一次提交只解决一个明确问题。

## 5. Pull Request

- PR 标题同样遵循 `<类型>: <简明中文说明>`，且必须包含中文说明。
- 填写 `.github/PULL_REQUEST_TEMPLATE.md` 中的变更摘要、影响范围、验证结果与治理自检。
- 建议单次 PR 控制在 500 行以内；大型任务拆分为可独立验证的里程碑。
- 合入前必须通过 `仓库规范校验` 与 `PR 治理审计`，并解决全部阻断评论。
- 涉及认证、授权、密钥、部署、`.github/` 治理或 `Tools/check-repo-hygiene.ps1` 的变更，由 `CODEOWNERS` 指定负责人复核。

## 6. 发布与回滚

- 达到发布条件后由维护者在 `main` 打语义化版本 Tag，例如 `v0.1.0`。
- 发布说明使用中文，列出新增、修复、配置变化、验证结果与已知限制。
- 部署或配置变更必须提供可执行的回滚方案；发生故障时优先恢复到最近可验证版本，再定位根因。
