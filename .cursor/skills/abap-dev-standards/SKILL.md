---
name: abap-dev-standards
description: Applies 库犸 project ABAP naming, formatting, and package rules from 项目ABAP开发规范.docx. Use when writing ABAP, naming Z objects, code review, or filling FS section 8.
---

# 库犸 ABAP 开发规范

## 权威文档

`Desktop/100 AI /技能包/项目ABAP开发规范.docx`

## 规范结构（docx 目录）

1. **说明** — 目的、使用对象
2. **SAP 命名规范** — 术语、开发命名规则（程序/表/域/元素/包）
3. **格式规范** — 程序标题、子程序标题、代码格式、变更、注释

## 与项目实践对齐

| 项 | 库犸约定 |
|----|---------|
| 主开发包 | **ZDEV**（表、正式程序） |
| 临时/测试 | **$TMP**（ZABAP03_* 等） |
| 报表批导 | ZMMR001–003 等 |
| 增强登记 | ZBCT001（当前仅 PP001–PP010） |
| FS §8.3 | 列出对象名、类型、包、新建/修改 |

## 写代码前检查

```
- [ ] 对象名符合 Z* 命名规范（查规范 docx §2.3）
- [ ] SAPSearch 确认对象未重复
- [ ] 包归属 ZDEV（非临时程序）
- [ ] 程序头注释含描述、作者、日期
- [ ] 增强类型已选型（见 abap-reference）
```

## 与 DS4 关系

- 命名按本规范；**是否存在**查 `ds4-baseline`
- 设计稿（FICO015/016）与 DS4 不一致时，以 DS4 为准并记差异

## FS 开发顾问章节（§8）

| 子节 | 内容 |
|------|------|
| 8.1 简明概要设计 | 架构、调用链 |
| 8.2 主要逻辑及注意事项 | 性能、权限、错误处理 |
| 8.3 开发对象 | 序号、程序/事务码、描述 |

详细命名规则见 docx；编码时 **Read** 规范文件获取 §2.3 细则。
