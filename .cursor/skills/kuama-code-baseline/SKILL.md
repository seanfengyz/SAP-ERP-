---
name: kuama-code-baseline
description: References 库犸 historical FS and ABAP samples in trAE (FICO015/016, ZMMR, ZPP, bank parser). Use when implementing similar requirements, code review, or avoiding duplicate Z objects—not as DS4 config source.
---

# 库犸代码基线

## 索引

详见 `knowledge/samples-index.md`。

## 核心样板

| 样板 | 路径 | 注意 |
|------|------|------|
| FICO015 | `FICO015/` + `FS FICO0031/FICO015_V2_FS.md` | DS4 用 `ZE_PIORD` 非 `ZPIORD` |
| FICO016 | `FICO016/` + `FS FICO0031/FICO016_V2_FS.md` | 多对象未部署 |
| 部署工具 | `ABAP自动化部署/` | ZFICO015/016_DEPLOY |
| 银行流水 | `bank_statement_parser/` | 规划态，DS4 无表 |

## DS4 已部署程序（查 MCP）

| 程序 | 描述 | 包 |
|------|------|-----|
| ZMMR001 | 供应商批导 | ZDEV |
| ZMMR002 | 信息记录批导 | ZDEV |
| ZMMR003 | 物料批导 | ZDEV |
| ZPP001–006 | PP 增强 | ZDEV |

## 工作流

```
需求 → SAPSearch 是否已有类似对象
     → samples-index 找样板
     → 读源码 + 对照 FS
     → SAPRead 验证 DS4 部署状态
     → 按 abap-dev-standards 命名新对象
```

## 边界

- **不**替代 `ds4-baseline` 做配置问答  
- **不**迁移其他客户项目整包代码  
- 样板标注 SAP 816 / S/4 On-Premise
