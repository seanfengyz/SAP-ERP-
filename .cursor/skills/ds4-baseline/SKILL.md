---
name: ds4-baseline
description: Queries 库犸 DS4 S/4HANA IMG and Z customization baseline (MM/SD/PP/FI-CO). Use when asking what is configured in DS4, config table values, NRIV, Z tables, or object existence on client 200.
---

# DS4 配置基线

## 环境

| 项 | 值 |
|----|-----|
| 系统 | `https://vhxmods4ci.sap.mammotion.com:44300` |
| 客户端 | 200 |
| MCP | `arc-1-ds4`（**只读**） |
| 规则 | `.cursor/rules/ds4-readonly.mdc` |

## 文档（优先于历史设计稿）

| 模块 | 文件 | 状态 |
|------|------|------|
| 总索引 | `docs/DS4-配置手册.md` | 持续更新 |
| MM | `docs/DS4-MM-配置清单.md` | V1.1 封版 §1–31 |
| SD | `docs/DS4-SD-配置清单.md` | 续盘中 |
| PP | `docs/DS4-PP-配置清单.md` | A4 封版 §1–45 |
| FI/CO | `docs/DS4-FICO-配置清单.md` | A0 封版 §1–17 |

## 只读工具

- `SAPRead` — TABLE_QUERY / TABLE_CONTENTS / TABL / DEVC
- `SAPSearch` — 对象存在性
- `SAPContext` / `SAPNavigate` — 诊断

**禁止**：SAPWrite、Activate、Transport 写入、读业务表（`VBAK`/`EKKO`/`MARA`/`BKPF` 等）除非用户明确授权。

## 快速索引

| 主题 | 表/对象 | 文档节 |
|------|--------|--------|
| 公司代码 | T001 | MM §1 / FICO §1 |
| 工厂 | T001W | MM §2 |
| 采购凭证 | T161 | MM §8 |
| 移动类型 Z* | T156 | MM §12 |
| 评估类/过账 | T025/T030 | MM §19 |
| 销售订单类型 | TVAK | SD 清单 |
| 生产订单 ZP*/ZW* | T003O | PP §12 |
| 控制范围 | TKA01/TKA02 | FICO §8–9 |
| Z 表 FI | ZTFI_* | FICO §12–13 |
| Z 表 MM | ZTMM* | MM §31 |

## 已知设计 vs DS4 差异

见 `docs/DS4-配置手册.md` 附录 A（如 FICO015 `ZPIORD` → DS4 用 `ZE_PIORD`）。

## 存在性验证

对象是否在 DS4 存在：**一律** `SAPSearch` + `SAPRead`，不以 FICO015/016 设计文件为准。
