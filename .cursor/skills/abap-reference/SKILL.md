---
name: abap-reference
description: Indexes 库犸 ABAP technical PDFs (dictionary, data model, enhancement framework, BAPI, tools) for syntax, DDIC, BAdI/BTE, and API selection. Use when implementing enhancements, CDS, BAPI calls, or ABAP language questions on S/4 816.
---

# ABAP 技术参考索引

## 资料路径

`Desktop/100 AI /技能包/`

| 文件 | 何时查阅 |
|------|---------|
| **ABAP词典2025FPS01.pdf** | 语句、语法、内置函数 |
| **ABAP数据模型.pdf** | CDS、DDIC、关联建模、Z 表设计 |
| **ABAP增强框架.pdf** | BAdI / Enhancement Spot / 与 CMOD 选型 |
| **BAPI 用户手册.pdf** | 主数据/凭证 BAPI 调用 |
| **ABAP 工具.pdf** | ADT、检查、调试、重构 |

## 增强选型（库犸上下文）

| 场景 | 优先查 | DS4 现状 |
|------|--------|---------|
| 生产订单增强 | 增强框架 PDF | ZPP001–006、CI_AUFK |
| FI 凭证行 | 增强框架 + BTE | FICO016 设计（DS4 未全部署） |
| BOM/采购 | 增强框架 | ZBCT001 PP 条目 |
| 新增强 | BAdI > 新 CMOD | ZFI001 CMOD 描述空 |

## 与规范分工

- **本技能** — 用什么技术（BAPI/BAdI/CDS）
- **abap-dev-standards** — 怎么命名、怎么排版
- **kuama-code-baseline** — 库犸已写过的类似代码

## 使用方式

PDF 体积大，不要全文加载。按上表 **@引用单个 PDF** 或指定章节关键词检索。

SAP 版本：**816 / S/4HANA On-Premise**（与 DS4 一致）。
