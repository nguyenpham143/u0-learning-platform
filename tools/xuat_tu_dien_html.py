#!/usr/bin/env python3
"""Dựng trang HTML của từ điển dữ liệu để gửi nhóm xem.

Cách chạy:
    python3 tools/xuat_tu_dien_html.py

Đọc docs/design/data-dictionary.md, ghi ra docs/design/data-dictionary.html.
Chạy lại mỗi khi từ điển đổi, rồi đăng lại trang cùng đường dẫn.
"""
import re
import unicodedata
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "docs/design/data-dictionary.md"
OUT = ROOT / "docs/design/data-dictionary.html"

KINDS = {
    "key": "k-key", "secondary key": "k-key", "partial key": "k-pkey", "simple": "k-simple",
    "composite (FirstName, LastName)": "k-comp", "component of FullName": "k-simple",
    "multivalued": "k-mv", "derived": "k-der",
}


def slugify(value, separator):
    value = unicodedata.normalize("NFKD", value.replace("đ", "d").replace("Đ", "D"))
    value = value.encode("ascii", "ignore").decode("ascii").lower()
    return re.sub(r"[^a-z0-9]+", separator, value).strip(separator)


def tag_tables(html):
    """Gắn lớp cho từng bảng theo dòng tiêu đề và bọc bảng trong khung cuộn ngang."""
    def one(match):
        table = match.group(0)
        head = re.search(r"<thead>(.*?)</thead>", table, re.S).group(1)
        cols = re.findall(r"<th[^>]*>(.*?)</th>", head)
        if cols[:1] == ["Attribute"] and "Kind" in cols:
            kind = "attr"
        elif cols[:2] == ["#", "Relationship"]:
            kind = "rel"
        elif cols[:2] == ["#", "Entity"]:
            kind = "ent"
        elif cols[:1] == ["#"] and len(cols) > 1 and cols[1].startswith("Điểm"):
            kind = "g0"
        else:
            kind = "plain"
        table = table.replace("<table>", f'<table class="{kind}">', 1)
        if kind == "attr":
            table = re.sub(r"<td>(%s)</td>" % "|".join(re.escape(k) for k in KINDS),
                           lambda m: f'<td><span class="kind {KINDS[m.group(1)]}">{m.group(1)}</span></td>', table)
        return f'<div class="tbl">{table}</div>'
    return re.sub(r"<table>.*?</table>", one, html, flags=re.S)


def build():
    text = SRC.read_text(encoding="utf-8")
    title_line, body = text.split("\n", 1)
    md = markdown.Markdown(extensions=["tables", "toc"], extension_configs={"toc": {"slugify": slugify}})
    html = tag_tables(md.convert(body))
    nav = "".join(f'<a href="#{t["id"]}">{t["name"]}</a>' for t in md.toc_tokens)
    title = title_line.lstrip("# ").strip()
    # Dòng phiên bản là câu in đậm đầu tiên của file, ví dụ "Phiên bản v1.1, ngày 9/10/2026 (v1.0 frozen ngày 5/10/2026)."
    version = re.search(r"\*\*Phiên bản (.+?)\.\*\*", body).group(1)
    page = TEMPLATE.replace("{{TITLE}}", title).replace("{{VERSION}}", version).replace("{{NAV}}", nav)
    OUT.write_text(page.replace("{{BODY}}", html), encoding="utf-8")
    print(f"Đã ghi {OUT.relative_to(ROOT)}")


TEMPLATE = """<title>Từ điển dữ liệu U0</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap">
<style>
/* Layout: một cột tài liệu tra cứu, đầu trang là các điểm đã chốt ở G0, bảng rộng cuộn ngang trong khung riêng. Ký hiệu loại thuộc tính mô phỏng ký hiệu EERD. */
:root {
  --bg: #F3F4F8; --surface: #FFFFFF; --ink: #191C2A; --muted: #596079; --line: #D5D8E3;
  --accent: #3446D1; --accent-soft: #E3E6FB; --warn: #8A5A00; --warn-soft: #FFF3D6;
  --font-body: "Be Vietnam Pro", "Segoe UI", system-ui, sans-serif;
  --font-mono: "JetBrains Mono", ui-monospace, Menlo, monospace;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --bg: #0F111A; --surface: #171A26; --ink: #E6E8F2; --muted: #9AA0B8; --line: #2B3044;
    --accent: #8E9BFF; --accent-soft: #232A52; --warn: #F2C35B; --warn-soft: #33290F; color-scheme: dark;
  }
}
:root[data-theme="dark"] {
  --bg: #0F111A; --surface: #171A26; --ink: #E6E8F2; --muted: #9AA0B8; --line: #2B3044;
  --accent: #8E9BFF; --accent-soft: #232A52; --warn: #F2C35B; --warn-soft: #33290F; color-scheme: dark;
}
* { box-sizing: border-box; }
body { background: var(--bg); color: var(--ink); font-family: var(--font-body); font-size: 15px; line-height: 1.6; }
.wrap { max-width: 1180px; margin: 0 auto; padding-inline: 20px; padding-block: 36px 72px; display: grid; gap: 20px; }
header { display: grid; gap: 12px; }
.eyebrow { font-size: .75rem; letter-spacing: .12em; text-transform: uppercase; color: var(--muted); font-weight: 600; }
h1 { font-size: clamp(1.9rem, 4.5vw, 2.8rem); font-weight: 800; line-height: 1.1; margin: 0; letter-spacing: -0.015em; text-wrap: balance; }
h2 { font-size: 1.4rem; font-weight: 700; margin: 36px 0 4px; padding-top: 12px; border-top: 1px solid var(--line); text-wrap: balance; }
h3 { font-size: 1.05rem; font-weight: 700; margin: 20px 0 0; color: var(--muted); text-transform: uppercase; letter-spacing: .06em; font-size: .8rem; }
h4 { font-family: var(--font-mono); font-size: 1rem; font-weight: 600; margin: 18px 0 0; }
p { margin: 0; max-width: 72ch; }
code { font-family: var(--font-mono); font-size: .86em; background: var(--accent-soft); padding: 1px 5px; border-radius: 3px; }
nav { display: flex; flex-wrap: wrap; gap: 8px; }
nav a { font-size: .8125rem; color: var(--ink); text-decoration: none; border: 1px solid var(--line); background: var(--surface); padding: 4px 10px; border-radius: 3px; }
nav a:hover, nav a:focus-visible { border-color: var(--accent); color: var(--accent); }
:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
.legend { display: flex; flex-wrap: wrap; gap: 8px 16px; font-size: .8125rem; color: var(--muted); align-items: center; }
.tbl { overflow-x: auto; background: var(--surface); border: 1px solid var(--line); }
table { border-collapse: collapse; width: 100%; font-size: .85rem; }
th, td { text-align: left; padding: 7px 10px; border-bottom: 1px solid var(--line); vertical-align: top; }
th { font-size: .72rem; letter-spacing: .05em; text-transform: uppercase; color: var(--muted); font-weight: 600; background: var(--bg); white-space: nowrap; }
tr:last-child td { border-bottom: 0; }
table.attr td:first-child, table.ent td:nth-child(2), table.rel td:nth-child(2) { font-family: var(--font-mono); font-weight: 600; white-space: nowrap; }
table.rel td:nth-child(3), table.rel td:nth-child(4) { font-family: var(--font-mono); font-size: .8rem; }
table.rel td:nth-child(10) { min-width: 260px; }
table.rel { min-width: 1500px; }
table.ent { min-width: 1000px; }
table.g0 { background: var(--warn-soft); }
table.g0 th { background: var(--warn-soft); color: var(--warn); }
table td:first-child { font-variant-numeric: tabular-nums; }
.kind { display: inline-block; font-family: var(--font-mono); font-size: .75rem; padding: 1px 7px; border: 1px solid var(--line); border-radius: 999px; white-space: nowrap; }
.k-key { text-decoration: underline; text-underline-offset: 3px; border-color: var(--accent); color: var(--accent); }
.k-pkey { text-decoration: underline dashed; text-underline-offset: 3px; border-color: var(--accent); color: var(--accent); }
.k-der { border-style: dashed; font-style: italic; }
.k-mv { box-shadow: 0 0 0 2px var(--surface), 0 0 0 3px var(--muted); }
.k-comp { border-color: var(--muted); }
.k-simple { color: var(--muted); }
.pill { display: inline-flex; gap: 8px; align-items: center; width: fit-content; font-size: .8125rem; font-weight: 600; color: var(--warn); background: var(--warn-soft); padding: 5px 12px; border-radius: 4px; }
@media (prefers-reduced-motion: reduce) { * { transition: none !important; } }
</style>
<div class="wrap">
<header>
  <div class="eyebrow">BTL1 Hệ cơ sở dữ liệu · Nhóm 5 · Online Learning Platform</div>
  <h1>{{TITLE}}</h1>
  <div class="pill">{{VERSION}}</div>
  <nav aria-label="Mục lục">{{NAV}}</nav>
  <div class="legend">Loại thuộc tính:
    <span class="kind k-key">key</span><span class="kind k-pkey">partial key</span><span class="kind k-mv">multivalued</span><span class="kind k-der">derived</span><span class="kind k-comp">composite</span><span class="kind k-simple">simple</span>
  </div>
</header>
{{BODY}}
</div>
"""

if __name__ == "__main__":
    build()
