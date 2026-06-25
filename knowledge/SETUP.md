# 库犸 AI 知识库 — 搭建与运维清单

> 更新：2026-06-25

## 进度

| 步骤 | 内容 | 状态 |
|------|------|------|
| 1 | trAE Git 仓库 | ✅ 已 `git init` + 首次 commit |
| 2 | HOPL / 帮助文档 MCP | ✅ 已登记（见下） |
| 3 | 技能路由实测 | ✅ 通过（见下） |
| 4 | SD 封版 → 周六 Automation | ⏸ 等待 SD 封版 |

## 1. Git 仓库

- 本地路径：`Desktop/100 AI /trAE`
- 已忽略：`.env*`、`*.pdf`、`*.docx`、密码文件
- **待你完成**：在 GitHub/GitLab 建私有仓 `kuama-trae-knowledge`，然后：

```bash
cd "/Users/fengyongzhi/Desktop/100 AI /trAE"
git remote add origin <你的仓库 URL>
git push -u origin main
```

## 2. HOPL / SAP 帮助

### 当前结论

本机 Cursor MCP 目录**未发现**独立名为 `HOPL` 的 MCP 服务。已连接 SAP 相关 MCP：

| serverName | 用途 |
|------------|------|
| **arc-1-ds4** | DS4 只读（配置、对象、源码） |
| arc-1-s22 | S22（勿与 DS4 混用） |
| arc-1-cloud | Cloud 试用 |

### HOPL 文档（本地）

`Desktop/100 AI /技能包/` 内 FI/MM/PP/SD 官方 PDF 为 **SAP Help / 产品文档导出**，技能 `sap-module-docs` 通过 [catalog.md](../.cursor/skills/sap-module-docs/catalog.md) 索引。

**标准业务流程** → 先 `sap-module-docs`（PDF）；**库犸配置** → `ds4-baseline` + `arc-1-ds4`。

### 若另有在线 HOPL MCP

在 [cursor.com → MCP](https://cursor.com) 添加后，将 **serverName** 填入：

- `.cursor/skills/sap-module-docs/catalog.md` → HOPL 节
- 同步 `~/.cursor/skills/sap-module-docs/catalog.md`

### Cloud Agent 用 DS4

在 cursor.com Dashboard **单独配置 arc-1-ds4**（本机 `mcp.json` 不会随 Cloud 带走）。

## 3. 技能实测记录（2026-06-25）

**问题**：工厂 2000 委外采购类型（配置类 → `ds4-baseline`）

| 路由 | 文档 | MCP 验证 |
|------|------|---------|
| MM §31 ZTMM001 | `DS4-MM-配置清单.md` | Z004 量产工序委外 / Z005 试产工序委外 |

结论：配置问答链路正常。

**建议你本地验证**：Restart Cursor → 对话中说「按库犸知识库路由」并提一个 FS 写法问题。

## 4. 周六 00:00 自动更新（延后）

**前置条件**（未完成前不建 Automation）：

- [ ] SD 清单标为基线封版
- [ ] Git 已 push 到远程
- [ ] cursor.com 已配置 arc-1-ds4 MCP

**计划**：每周六 00:00 CST，`cron: 0 0 * * 6`（编辑器内需确认时区）

**Automation 职责**：只读刷新 `docs/DS4-*` 差异；不改 PDF、不写 DS4。

SD 当前：**V1.8 续盘中（§1–100）** — 封版后执行本步骤。
