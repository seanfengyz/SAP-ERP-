#!/usr/bin/env python3
"""Export DS4-MM Markdown into 库犸 MM Word template."""
import copy
import re
import shutil
from pathlib import Path

from docx import Document
from docx.enum.text import WD_BREAK
from docx.oxml.ns import qn
from docx.shared import Pt, RGBColor

TEMPLATE = Path(
    "/Users/fengyongzhi/Desktop/80 库犸项目/40 系统实现/10 配置清单/"
    "库犸科技SAP实施项目_MM_系统配置手册文档_模板_V1.0.docx"
)
MD_FILE = Path("/Users/fengyongzhi/Desktop/100 AI /trAE/docs/DS4-MM-配置清单.md")
OUTPUT = Path(
    "/Users/fengyongzhi/Desktop/80 库犸项目/40 系统实现/10 配置清单/"
    "库犸科技SAP实施项目_MM_系统配置手册_DS4_V1.0.docx"
)
OUTPUT_COPY = Path(
    "/Users/fengyongzhi/Desktop/100 AI /trAE/docs/"
    "库犸科技SAP实施项目_MM_系统配置手册_DS4_V1.0.docx"
)


def delete_paragraph(paragraph):
    element = paragraph._element
    element.getparent().remove(element)


def delete_table(table):
    element = table._element
    element.getparent().remove(element)


def clear_body_after_cover(doc, keep_through_index=30):
    """Keep cover paragraphs 0..keep_through_index; remove the rest + all tables."""
    for table in list(doc.tables):
        delete_table(table)
    paras = list(doc.paragraphs)
    for p in paras[keep_through_index + 1 :]:
        delete_paragraph(p)


def set_cell_text(cell, text):
    cell.text = text


def fill_table_from_md_rows(table, rows):
    """Resize table to fit rows (list of list of cell strings)."""
    if not rows:
        return
    nrows, ncols = len(rows), max(len(r) for r in rows)
    # adjust row count
    while len(table.rows) < nrows:
        table.add_row()
    while len(table.rows) > nrows:
        delete_table_row(table, len(table.rows) - 1)
    for ri, row_data in enumerate(rows):
        row = table.rows[ri]
        while len(row.cells) < ncols:
            row.cells[-1]._tc.get_or_add_tcPr()
        for ci in range(ncols):
            val = row_data[ci] if ci < len(row_data) else ""
            set_cell_text(row.cells[ci], val)


def delete_table_row(table, row_index):
    tbl = table._tbl
    tr = table.rows[row_index]._tr
    tbl.remove(tr)


def add_table(doc, rows, style="Table Grid"):
    if not rows:
        return
    ncols = max(len(r) for r in rows)
    table = doc.add_table(rows=len(rows), cols=ncols, style=style)
    for ri, row_data in enumerate(rows):
        for ci in range(ncols):
            table.rows[ri].cells[ci].text = row_data[ci] if ci < len(row_data) else ""
    return table


def clean_inline_md(text):
    text = re.sub(r"\*\*(.+?)\*\*", r"\1", text)
    return text.replace("`", "")


def parse_md_table(lines):
    rows = []
    for line in lines:
        line = line.strip()
        if not line.startswith("|"):
            break
        if re.match(r"^\|[-:\s|]+\|$", line):
            continue
        cells = [clean_inline_md(c.strip()) for c in line.strip("|").split("|")]
        rows.append(cells)
    return rows


def add_paragraph(doc, text, style="Normal"):
    if not text.strip():
        return doc.add_paragraph("")
    p = doc.add_paragraph(style=style)
    # strip simple markdown bold/inline code
    p.add_run(clean_inline_md(text))
    return p


FRONT_MATTER = {"文档历史", "配置内容总览", "目 录"}


def heading_style_for(line):
    if line.startswith("#### "):
        return "Heading 3"
    if line.startswith("### "):
        return "Heading 3"
    if line.startswith("## "):
        title = re.sub(r"^##\s*", "", line).strip()
        if title in FRONT_MATTER:
            return "Normal"
        return "Heading 2"
    if line.startswith("# "):
        return "Heading 1"
    return "Normal"


def is_skip_line(line):
    s = line.strip()
    if not s:
        return True
    if s == "---":
        return True
    if s.startswith("*文档结束"):
        return True
    return False


def update_cover_date(doc, date_str="2026年06月25日"):
    for p in doc.paragraphs[:35]:
        if "年" in p.text and "月" in p.text and "日" in p.text:
            p.text = date_str
            break


def append_markdown(doc, md_text):
    lines = md_text.splitlines()
    i = 0
    skip_title = True
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        if skip_title and stripped.startswith("# 库犸科技"):
            i += 1
            continue
        if is_skip_line(line):
            i += 1
            continue

        if stripped.startswith(">"):
            add_paragraph(doc, stripped.lstrip("> ").strip())
            i += 1
            continue

        # table block
        if stripped.startswith("|"):
            block = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                block.append(lines[i])
                i += 1
            rows = parse_md_table(block)
            if rows:
                add_table(doc, rows)
            continue

        if stripped.startswith("#"):
            style = heading_style_for(stripped)
            text = re.sub(r"^#+\s*", "", stripped)
            add_paragraph(doc, text, style=style)
            i += 1
            continue

        add_paragraph(doc, stripped)
        i += 1


def main():
    if not TEMPLATE.exists():
        raise SystemExit(f"Template not found: {TEMPLATE}")
    if not MD_FILE.exists():
        raise SystemExit(f"Markdown not found: {MD_FILE}")

    shutil.copy2(TEMPLATE, OUTPUT)
    doc = Document(str(OUTPUT))
    update_cover_date(doc)
    clear_body_after_cover(doc, keep_through_index=30)

    # section break after cover
    doc.paragraphs[-1].add_run().add_break(WD_BREAK.PAGE)

    md_text = MD_FILE.read_text(encoding="utf-8")
    append_markdown(doc, md_text)

    doc.save(str(OUTPUT))
    shutil.copy2(OUTPUT, OUTPUT_COPY)
    print(f"Exported: {OUTPUT}")
    print(f"Copy:     {OUTPUT_COPY}")
    print(f"Size: {OUTPUT.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
