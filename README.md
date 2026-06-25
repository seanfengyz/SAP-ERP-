# 库犸 trAE — AI 知识库

SAP S/4 DS4 配置基线、Cursor 技能包、FS/代码样板。

## 目录

| 路径 | 说明 |
|------|------|
| `docs/DS4-*.md` | DS4 各模块配置清单（只读盘点） |
| `.cursor/skills/` | Cursor Agent 技能（入口：`kuama-knowledge-router`） |
| `knowledge/` | 代码样板索引、搭建清单 |
| `FICO015/`、`FICO016/` | FS 与 ABAP 设计样板 |

## 外部资料（不入库）

- PDF/Word：`Desktop/100 AI /技能包/`
- KUMA FS 模板：`Desktop/80 库犸项目/40 系统实现/KUMA开发模板.docx`

## 快速开始

1. 打开 Cursor，工作区指向本目录或含 `docs/`
2. 对话：「按库犸知识库，……」
3. 搭建与 Git push 见 [`knowledge/SETUP.md`](knowledge/SETUP.md)

## DS4 只读

MCP：`arc-1-ds4`，客户端 200。禁止写入，见 `.cursor/rules/ds4-readonly.mdc`（用户级规则）。
