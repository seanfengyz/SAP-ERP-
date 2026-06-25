---
name: kuama-knowledge-router
description: Routes 库犸 SAP questions to DS4 config baseline, KUMA FS template, ABAP standards, module PDFs, HOPL help, or code samples. Use for FS writing, ABAP development, config lookup, or any 库犸 S/4 DS4 question.
---

# 库犸 SAP 知识库 — 总路由

## 优先级（冲突时）

1. **DS4 实例** — `arc-1-ds4` + `docs/DS4-*`（配置、对象是否存在）
2. **项目规范** — KUMA FS 模板、ABAP 开发规范
3. **库犸样板** — `knowledge/` 历史 FS+代码
4. **SAP 标准** — 模块 PDF / HOPL MCP（业务流程，非库犸配置值）

**禁止**：将 S22、Cloud 配置默认当作 DS4；在 DS4 上执行写入（见 `ds4-readonly` 规则）。

## 问题 → 技能 / 工具

| 问题类型 | 加载技能 | 实时工具 |
|---------|---------|---------|
| 公司代码/工厂/采购类型/移动类型/评估类 | `ds4-baseline` | `SAPRead` |
| 销售/定价/交货/开票配置 | `ds4-baseline` → SD 清单 | `SAPRead` |
| 生产订单/MRP/BOM | `ds4-baseline` → PP 清单 | `SAPRead` |
| FI/CO/内部订单/税码 | `ds4-baseline` → FICO 清单 | `SAPRead` |
| Z 对象是否存在 | `ds4-baseline` | `SAPSearch` + `SAPRead` |
| 写/审 FS | `fs-writing-guide` | DS4 交叉验证 |
| ABAP 命名/格式/包 | `abap-dev-standards` | — |
| 增强/BAPI/DDIC/语法 | `abap-reference` | — |
| 标准 SAP 业务流程/事务 | `sap-module-docs` | HOPL MCP（若已连接） |
| 类似需求以前怎么做 | `kuama-code-baseline` | `SAPSearch` 验证部署 |

## 文档地图

| 文件 | 路径（相对 trAE） |
|------|------------------|
| 总索引 | `docs/DS4-配置手册.md` |
| MM | `docs/DS4-MM-配置清单.md` |
| SD | `docs/DS4-SD-配置清单.md` |
| PP | `docs/DS4-PP-配置清单.md` |
| FI/CO | `docs/DS4-FICO-配置清单.md` |
| 代码样板索引 | `knowledge/samples-index.md` |

## FS 写作三步

1. 按 `fs-writing-guide` 填 KUMA 模板章节
2. §6 技术字段前查 `ds4-baseline`（配置表、Z 表 DDL）
3. §6.7/§8.3 查 `kuama-code-baseline` + `SAPSearch` 避免重复造对象

## 外部资料路径

- FS 模板：`Desktop/80 库犸项目/40 系统实现/KUMA开发模板.docx`
- ABAP 规范 + PDF：`Desktop/100 AI /技能包/`（见 `sap-module-docs/catalog.md`）

## 子技能清单

- [ds4-baseline](ds4-baseline/SKILL.md)
- [fs-writing-guide](fs-writing-guide/SKILL.md)
- [abap-dev-standards](abap-dev-standards/SKILL.md)
- [abap-reference](abap-reference/SKILL.md)
- [sap-module-docs](sap-module-docs/SKILL.md)
- [kuama-code-baseline](kuama-code-baseline/SKILL.md)
