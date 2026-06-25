# 库犸代码 / FS 样板索引

> 路径：相对 `trAE/` 根目录  
> 用途：实现参考；**部署状态以 DS4 为准**

## 金样板清单

| ID | 模块 | 类型 | FS | 代码路径 | DS4 状态 | 可复用点 |
|----|------|------|-----|---------|---------|---------|
| KB-FI-015 | FI | 表+增强设计 | `FS FICO0031/FICO015_V2_FS.md` | `FICO015/` | ⚠️ 部分部署：`ZTFI_PIORD` 有；`CI_COBL`/`ZH_PIORD` 无 | PI 单号表结构 |
| KB-FI-016 | FI | BTE 增强 | `FS FICO0031/FICO016_V2_FS.md` | `FICO016/` | ❌ `ZFI016_LOG` 未找到 | BTE 1120 模式 |
| KB-FI-DEPLOY | FI | 部署脚本 | — | `ABAP自动化部署/` | 工具 | ZFICO015/016 部署 |
| KB-MM-BATCH | MM | 批导 | — | DS4 `ZMMR001–003` | ✅ ZDEV | 供应商/信息记录/物料批导 |
| KB-MM-ZCFG | MM | Z 配置表 | — | DS4 `ZTMM001` 等 | ✅ 见 MM §31 | 工厂-采购类型映射 |
| KB-PP-ENH | PP | 增强 | — | DS4 `ZPP001–006` | ✅ ZBCT001 | BOM/订单/MIGO 增强 |
| KB-FI-BANK | FI | 外围+RFC | 本地设计 | `bank_statement_parser/` | ❌ `ZTFI_BANK_PARSE` 未建 | 银行流水解析（规划） |

## 使用规则

1. **先** `SAPSearch` 确认对象在 DS4 是否存在  
2. **再** 参考样板代码结构与 FS 章节对应关系  
3. 设计稿与 DS4 冲突 → 记差异，不直接照搬未部署对象  

## 待扩充（低优先级）

- [ ] 从 `30 SAP实施项目案例总集合` 抽取库犸相关片段（仅模式，不整包迁入）
- [ ] SD 封版后补充 SD FS 样板
- [ ] ZDEV 全量对象树 → DEVC 只读盘点

## 模式文档（待写）

`knowledge/patterns/` — batch-import.md、 badi-enhancement.md、 bte-fi.md
