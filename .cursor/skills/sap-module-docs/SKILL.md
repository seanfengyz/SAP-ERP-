---
name: sap-module-docs
description: Routes SAP standard business process questions to FI/MM/PP/SD official PDFs in 技能包 or HOPL help MCP. Use for standard SAP workflow, transaction behavior, or FS sections 2-5 business logic—not for 库犸 DS4 config values.
---

# SAP 模块官方文档

## 目录

完整文件列表见 [catalog.md](catalog.md)。

## 何时用本技能

| 适用 | 不适用 |
|------|--------|
| 标准采购/销售/生产流程 | 库犸 Z 订单类型代码 |
| 事务码标准行为 | T161 里 Z004 是否已配置 |
| FS §2–§5 业务描述 | §6 技术字段取值 |
| 功能是否在 S/4 OP 范围 | Z 表是否已存在 |

## 查阅顺序

1. **HOPL MCP**（若已连接）— 搜索主题/事务码
2. **模块 PDF** — `@` 引用 `Desktop/100 AI /技能包/` 下对应文件
3. **DS4 清单** — 标注库犸差异

## 模块 → PDF 快查

| 模块 | 首选 PDF |
|------|---------|
| FI | FI模块业务.pdf |
| MM 采购 | MM-采购-01 ~ 07 |
| PP | PP-01 ~ PP-13 |
| SD 定价 | SD-价格与报价.pdf |
| SD 订单链路 | SD-销售订单与合同管理.pdf + SD-销售账单.pdf |

## FS 写作配合

业务顾问写 KUMA 模板 §2–§6 业务逻辑时：**本技能 + fs-writing-guide**；  
§6 字段技术名与配置：**ds4-baseline**。
