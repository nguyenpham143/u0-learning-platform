#!/usr/bin/env python3
"""Ghép các phần báo cáo đã có thành một bản nháp HTML và PDF để nhóm đọc liền mạch.

Cách chạy (sau khi các phần đã sạch theo kiem_tra_nhat_quan.py):
    python3 tools/ghep_bao_cao.py

Thứ tự ghép theo đánh số của đề: bìa và Introduction (0-front-matter.md), Part 1 gồm 1.1
(1-1-reference-systems.md), 1.2 và 1.3, Part 2 EERD (2-eerd.md), Part 3 mapping (mapping.md),
References (references.md). Các file nguồn giữ nguyên, script chỉ dời cấp tiêu đề và thêm
khung ghi chú nháp tiếng Việt (class draft-note), nên sửa nội dung thì sửa file nguồn rồi chạy lại.

File ra trong btl1/report/draft/ (sinh ra, không sửa tay):
    BTL1-Nhom5-draft.html   bản HTML, mở được bằng trình duyệt
    BTL1-Nhom5-draft.pdf    bản PDF A4 in bằng Chrome headless, mục lục có số trang, có bookmark
    BTL1-Nhom5-1-3-constraints.pdf, BTL1-Nhom5-part3-mapping.pdf  riêng 1.3 và Part 3, tách từ
                            bản trên để gửi duyệt G4 và G5 (danh sách ở EXTRACTS)

Hình EERD và lược đồ không nhúng ảnh mà dành trọn một trang rồi dán trang vector tương ứng của
eerd-u0-a4.pdf và schema-u0-a4.pdf vào, nên trên PDF vẫn là hình vector như bản xuất gốc.
Trước khi ghép, script soát ba file mới viết tay (0-front-matter.md, 1-1-reference-systems.md,
2-eerd.md): tên và cặp THỰC_THỂ.ThuộcTính khớp từ điển, không dash, không bullet, bảng thành phần
bắt buộc ở 2.2 khớp từ điển, nguồn [n] được trích đều có trong references.md và ngược lại, hình
được nhắc trong 1.1 đều có, cột Status của bảng truy vết ở 1.1 (nếu có) đúng tập giá trị.
"""
import html
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

import fitz
import markdown

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kiem_tra_nhat_quan import ACRONYMS, bare, load_dict, read_tables  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
REPORT = ROOT / "btl1/report"
OUT = REPORT / "draft"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SQL = ROOT / "btl1/mapping/schema-check.sql"
EXTRACTS = {  # file tách riêng: (tiêu đề bắt đầu, tiêu đề ngay sau phần đó)
    "1-3-constraints": ("1.3 Semantic Constraints", "Part 2. EERD Design"),
    "part3-mapping": ("Part 3. Mapping to the Relational Schema", "References"),
}
NEW_FILES = [REPORT / "0-front-matter.md", REPORT / "1-1-reference-systems.md", REPORT / "2-eerd.md"]
CITING_FILES = [REPORT / "1-1-reference-systems.md", REPORT / "1-2-proposed-system.md",
                REPORT / "1-3-semantic-constraints.md", REPORT / "2-eerd.md", ROOT / "btl1/mapping/mapping.md"]
DRAFT_DATE = "9 October 2026"
MM = 72 / 25.4
SLOT_MARGIN = 12 * MM  # lề của trang hình, khớp @page landscape và figp trong CSS
EXPORT_MARGIN = 28     # lề MARGIN của xuat_eerd.py trong các trang A4 xuất sẵn

LINK_11 = "https://claude.ai/code/artifact/534dd484-5604-403a-b393-53cfe43f7e80"
NOTES = {
    "status": """<p><b>Bản nháp ghép để nhóm đọc, chưa phải bản nộp.</b> Dựng ngày 9/10/2026 bằng
<code>python3 tools/ghep_bao_cao.py</code> từ các file trong repo. Chữ tô vàng là chỗ còn trống.
Khung xanh như khung này chỉ có trong bản nháp.</p>
<table><tr><th>Phần</th><th>File nguồn</th><th>Tình trạng</th></tr>
<tr><td>Bìa, Introduction</td><td>btl1/report/0-front-matter.md</td><td>Nháp mới, thiếu MSSV, email, lớp, mã môn; bảng phân công chờ Q2</td></tr>
<tr><td>1.1</td><td>btl1/report/1-1-reference-systems.md</td><td>Xong bước 1 đến 4 của T3, chờ bước 5 (ảnh cần đăng nhập) và G3</td></tr>
<tr><td>1.2.1, 1.2.2</td><td>btl1/report/1-2-proposed-system.md</td><td>Hoàn chỉnh, chờ G2</td></tr>
<tr><td>1.3</td><td>btl1/report/1-3-semantic-constraints.md</td><td>Hoàn chỉnh, chờ G4</td></tr>
<tr><td>Part 2 EERD</td><td>btl1/report/2-eerd.md và hình đã qua G1</td><td>Hình đã chốt; phần chữ là nháp mới</td></tr>
<tr><td>Part 3 Mapping</td><td>btl1/mapping/mapping.md</td><td>Hoàn chỉnh, chờ G5</td></tr>
<tr><td>References</td><td>btl1/report/references.md</td><td>28 nguồn, đã bỏ Coursera và đánh lại số</td></tr>
</table>""",
    "1.1": """<p><b>Mục 1.1 đã xong bước 1 đến 4 của T3, chờ bước 5 và G3.</b> Nguồn là
<code>btl1/report/1-1-reference-systems.md</code>, thay cho Claude Doc. Bước 5 còn lại: các màn hình
chỉ chụp được khi đăng nhập (danh sách ở bước 5 của T3 trong kế hoạch). Bảng truy vết 1.1.3 được script
soát với từ điển.</p>""",
    "tasks": """<p>Bảng phân công chờ chốt Q2. Cột Main tasks đang điền theo đề xuất của kế hoạch
(mỗi task T1, T2, T4, T5 một thành viên đứng tên).</p>""",
}

CSS = """
@page { size: A4; margin: 20mm 20mm 22mm 20mm; }
@page landscape { size: A4 landscape; margin: 12mm 12mm 16mm 12mm; }
@page figp { size: A4 portrait; margin: 12mm 12mm 16mm 12mm; }
html { font-family: "Times New Roman", Times, serif; font-size: 11.5pt; line-height: 1.42; color: #000; }
body { margin: 0; }
p { margin: 0 0 7pt 0; }
h1 { font-size: 17pt; break-before: page; margin: 0 0 12pt 0; }
h2 { font-size: 13.5pt; margin: 16pt 0 7pt 0; break-after: avoid; }
h3 { font-size: 12pt; margin: 13pt 0 6pt 0; break-after: avoid; }
h4 { font-size: 11.5pt; font-style: italic; margin: 10pt 0 5pt 0; break-after: avoid; }
figure { margin: 8pt 0 12pt 0; break-inside: avoid; text-align: center; }
figure img { max-width: 100%; max-height: 112mm; border: 0.5pt solid #bbb; }
figcaption { font-style: italic; font-size: 10.5pt; margin-top: 4pt; text-align: center; }
table { border-collapse: collapse; width: 100%; margin: 4pt 0 10pt 0; font-size: 9.5pt; line-height: 1.3; }
th, td { border: 0.6pt solid #555; padding: 3pt 5pt; vertical-align: top; text-align: left; }
th { background: #eee; }
tr { break-inside: avoid; }
a { color: #000; text-decoration: none; }
code { font-size: 9.5pt; }
.mark { position: absolute; font-size: 1px; color: #fff; }
.todo { background: #ffe680; padding: 0 2pt; }
.draft-note { border: 1pt solid #3b7dd8; background: #eef4fd; padding: 6pt 9pt; margin: 6pt 0 12pt 0;
  font-family: "Helvetica Neue", Arial, sans-serif; font-size: 9pt; line-height: 1.35; break-inside: avoid; }
.draft-note p { text-align: left; margin: 0 0 4pt 0; }
.draft-note table { font-size: 8.5pt; margin: 4pt 0 0 0; }
.cover { text-align: center; break-after: page; padding-top: 18mm; }
.cover p { text-align: center; }
.cover-uni { font-weight: bold; font-size: 12pt; line-height: 1.6; }
.cover-course { margin-top: 30mm !important; font-size: 13pt; }
.cover-title { font-size: 26pt; font-weight: bold; margin: 8mm 0 4mm 0 !important; }
.cover-topic { font-size: 15pt; margin-bottom: 18mm !important; }
.cover table { width: auto; margin: 0 auto 8mm auto; font-size: 11pt; }
.cover-info td { border: none; padding: 2pt 8pt; }
.cover-info td:first-child { font-weight: bold; text-align: right; }
.cover-date { margin-top: 22mm !important; }
.toc { break-after: page; }
.toc-title { font-size: 17pt; font-weight: bold; margin-bottom: 10pt; }
.toc .l1, .toc .l2, .toc .l3 { display: flex; align-items: baseline; margin: 2pt 0; }
.toc .l1 { font-weight: bold; margin-top: 7pt; }
.toc .l2 { padding-left: 16pt; }
.toc .l3 { padding-left: 32pt; }
.toc .dots { flex: 1; border-bottom: 0.8pt dotted #444; margin: 0 4pt; transform: translateY(-3pt); }
.figslot { break-before: page; break-after: page; }
.figslot.landscape { page: landscape; }
.figslot.portrait { page: figp; }
.figslot .box { height: 170mm; }
.figslot.portrait .box { height: 252mm; }
.figslot img { max-width: 100%; max-height: 100%; display: block; margin: 0 auto; }
@media print { .figslot img { display: none; } }
.figslot .caption { text-align: center; font-style: italic; margin: 2mm 0 0 0; }
.refs p.ref { padding-left: 26pt; text-indent: -26pt; }
.refs p.ref a::after { content: ". " attr(href); word-break: break-all; font-size: 9.5pt; }
"""


# Soát hai file viết tay mới

def sql_columns():
    return set(re.findall(r"^\s+([A-Z][A-Za-z]+)\s", SQL.read_text(encoding="utf-8"), re.M))


def check_new_files():
    ents, attrs, rels, _, _ = load_dict()
    attr_names = {a for t in attrs.values() for a in t}
    roles = {m.group(1) for r in rels.values() for s in ("Side A", "Side B") for m in [re.search(r"\((\w+)\)", r[s])] if m}
    allowed_upper = set(ents) | set(rels) | ACRONYMS | {"COMPANY", "PDF", "ID", "FAQ"}
    allowed_pascal = attr_names | roles | sql_columns()
    errors = []
    for path in NEW_FILES:
        text = path.read_text(encoding="utf-8")
        prose = "\n".join(l for l in text.splitlines() if not l.lstrip().startswith("<"))
        prose = re.sub(r"<[^>]+>", " ", prose)
        for i, line in enumerate(text.splitlines(), 1):
            if re.search("[\u2013\u2014]", line):
                errors.append(f"{path.name} dòng {i}: có em dash hoặc en dash")
            if re.match(r"^\s*([-*+•]|\d+[.)])\s", line):
                errors.append(f"{path.name} dòng {i}: bắt đầu bằng ký hiệu danh sách")
        for tok in sorted(set(re.findall(r"\b[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+\b|\b[A-Z]{3,}\b", prose)) - allowed_upper):
            errors.append(f"{path.name}: tên lạ {tok}")
        for tok in sorted(set(re.findall(r"\b[A-Z][a-z0-9]+(?:[A-Z][a-z0-9]*)+\b", prose)) - allowed_pascal):
            errors.append(f"{path.name}: tên lạ {tok}")
        for owner, attr in sorted(set(re.findall(r"\b([A-Z][A-Z_]+)\.([A-Z]\w+)", prose))):
            if attr not in attrs.get(owner, {}):
                errors.append(f"{path.name}: {owner} không có thuộc tính {attr}")
    errors += check_sources(attrs)

    # Bảng thành phần bắt buộc ở 2.2 phải khớp từ điển.
    kind = lambda k: {a for t in attrs.values() for a, c in t.items() if c["Kind"].startswith(k)}
    expected = {
        "Entity types": {e for e, v in ents.items() if v["type"] == "Strong"},
        "Weak entity types": {e for e, v in ents.items() if v["type"] == "Weak"},
        "Superclass and subclasses": {e for e, v in ents.items() if v["superclass"] or v["type"] == "Subclass"},
        "Multivalued attributes": kind("multivalued"),
        "Derived attributes": kind("derived"),
        "Composite attributes": kind("composite") | kind("component"),
        "1:1 relationship types": {r for r, v in rels.items() if v["Ratio"] == "1:1"},
        "1:N relationship types": {r for r, v in rels.items() if v["Ratio"] == "1:N"},
        "N:M relationship types": {r for r, v in rels.items() if v["Ratio"] == "N:M"},
        "Identifying relationship types": {r for r, v in rels.items() if v["Identifying"] == "yes"},
        "Recursive relationship types": {r for r, v in rels.items() if bare(v["Side A"]) == bare(v["Side B"])},
    }
    names = set(ents) | set(rels) | attr_names
    tables = {h: rows for h, header, rows in read_tables(REPORT / "2-eerd.md")}
    rows = {r[0]: r for r in tables.get("2.2 Required Components", [])}
    for label, want in expected.items():
        if label not in rows:
            errors.append(f"2-eerd.md 2.2: thiếu dòng {label}")
            continue
        got = {t for t in re.findall(r"\b\w+\b", rows[label][1]) if t in names}
        if "attributes" not in label:
            got = {t for t in got if t in ents or t in rels}
        else:
            got = {t for t in got if t in attr_names}
        if got != want:
            errors.append(f"2-eerd.md 2.2 {label}: thiếu {sorted(want - got)}, thừa {sorted(got - want)}")
        count = rows[label][2]
        if count.isdigit() and int(count) != len(want if "Composite" not in label else kind("composite")):
            errors.append(f"2-eerd.md 2.2 {label}: số {count} sai")
    single = sum(len(t) for t in attrs.values()) - len(kind("multivalued"))
    if rows.get("Single valued attributes", [""] * 3)[2] != str(single):
        errors.append(f"2-eerd.md 2.2 Single valued attributes: số phải là {single}")
    # Ví dụ trong bảng ký hiệu ở 2.1.
    facts = [
        (ents["MODULE"]["type"] == "Weak", "MODULE là thực thể yếu"),
        (rels["HAS_MODULE"]["Identifying"] == "yes", "HAS_MODULE là quan hệ định danh"),
        (attrs["MODULE"]["ModuleNo"]["Kind"] == "partial key", "ModuleNo là khóa riêng phần"),
        (attrs["COURSE"]["CourseID"]["Kind"] == "key", "CourseID là khóa"),
        (attrs["USER_ACCOUNT"]["Email"]["Kind"] == "secondary key", "Email là khóa thứ hai"),
        (attrs["COURSE"]["LearningOutcome"]["Kind"] == "multivalued", "LearningOutcome đa trị"),
        (attrs["COURSE"]["AverageRating"]["Kind"] == "derived", "AverageRating dẫn xuất"),
        ("IsOwner" in attrs["TEACHES"], "IsOwner là thuộc tính của TEACHES"),
        (rels["CLASSIFIES"]["Ratio"] == "1:N", "CLASSIFIES là 1:N"),
        (rels["HAS_MODULE"]["Participation A"] == "partial", "COURSE tham gia bán phần trong HAS_MODULE"),
        (rels["HAS_MODULE"]["Participation B"] == "total", "MODULE tham gia toàn phần trong HAS_MODULE"),
    ]
    errors += [f"2-eerd.md 2.1: ví dụ sai, {why}" for ok, why in facts if not ok]
    return errors


def check_sources(attrs):
    """Nguồn [n] và số hình của 1.1: không trích nguồn không có, không bỏ sót nguồn, hình được nhắc phải có."""
    errors = []
    refs = [int(n) for n in re.findall(r"^\\\[(\d+)\\\]", (REPORT / "references.md").read_text(encoding="utf-8"), re.M)]
    if refs != list(range(1, len(refs) + 1)):
        errors.append(f"references.md: số nguồn không liền mạch {refs}")
    cited = set()
    for path in CITING_FILES:
        found = {int(n) for n in re.findall(r"\[(\d+)\]", path.read_text(encoding="utf-8"))}
        errors += [f"{path.name}: trích nguồn [{n}] không có trong references.md" for n in sorted(found - set(refs))]
        cited |= found
    errors += [f"references.md: nguồn [{n}] không được trích ở đâu" for n in refs if n not in cited]
    text = (REPORT / "1-1-reference-systems.md").read_text(encoding="utf-8")
    n_fig = len(re.findall(r"^\*Figure \d+\.", text, re.M))
    for a, b in re.findall(r"\b(?:Figures?|Figs?\.) (\d+)(?: (?:to|and) (\d+))?", text):
        if max(int(a), int(b or 0)) > n_fig:
            errors.append(f"1-1-reference-systems.md: nhắc tới hình {a} {b} nhưng 1.1 chỉ có {n_fig} hình")
    for heading, header, rows in read_tables(REPORT / "1-1-reference-systems.md"):
        if "Status" not in header:
            continue
        for r in rows:
            cells = dict(zip(header, r))
            st = cells["Status"]
            if not (st in ("Modeled", "Out of scope") or st.startswith("Changed: ") or st.startswith("Modeled, ")):
                errors.append(f"Bảng truy vết 1.1 dòng {r[0]}: Status lạ {st}")
            if (st == "Out of scope") != (cells["Element in the proposed system"] == "Not modeled"):
                errors.append(f"Bảng truy vết 1.1 dòng {r[0]}: Out of scope phải đi với Not modeled")
    return errors


# Ghép

def shift_headings(text, by):
    return re.sub(r"^(#{1,5}) ", lambda m: "#" * (len(m.group(1)) + by) + " ", text, flags=re.M) if by else text


def note(key):
    return f'\n<div class="draft-note" markdown="0">\n{NOTES[key]}\n</div>\n'


def figure_slots(text, src_dir, figures):
    """Dòng chỉ có một hình X.svg hoặc X-partN.png có X-a4.pdf đi kèm thành một trang hình dành sẵn.
    Hình khác phải có ngay sau nó một dòng chú thích *Figure N. ...* với N đúng thứ tự trong cả báo cáo."""
    def slot(m):
        alt, src = m.group(1), m.group(2)
        path = (src_dir / src).resolve()
        stem, page = path.stem, 0
        part = re.match(r"(.+)-part(\d+)$", stem)
        if part:
            stem, page = part.group(1), int(part.group(2))
        a4 = path.with_name(f"{stem}-a4.pdf")
        if not a4.exists():
            sys.exit(f"Không có {a4} cho hình {src}")
        rect = fitz.open(a4)[page].rect
        orient = "landscape" if rect.width > rect.height else "portrait"
        figures.append((a4, page))
        n = len(figures)
        img = os.path.relpath(path, OUT)
        return (f'\n<div class="figslot {orient}"><div class="box"><img src="{img}" alt=""></div>'
                f'<p class="caption"><span class="mark">zzfig{n:02d}zz</span>Figure {n}. {html.escape(alt)}</p></div>\n')

    def plain(m):
        alt, src, num, caption = m.group(1), m.group(2), int(m.group(3)), m.group(4)
        path = (src_dir / src).resolve()
        if not path.exists():
            sys.exit(f"Không có hình {path}")
        figures.append(None)
        if num != len(figures):
            sys.exit(f"Chú thích Figure {num} đứng ở vị trí hình thứ {len(figures)}")
        return (f'\n<figure><img src="{os.path.relpath(path, OUT)}" alt="{html.escape(alt)}">'
                f'<figcaption>Figure {num}. {html.escape(caption)}</figcaption></figure>\n')

    def one(m):
        if m.group(3):
            return plain(m)
        return slot(m)
    pattern = r"^!\[([^\]]*)\]\(([^)]+)\)[ \t]*$(?:\n\n\*Figure (\d+)\. (.+)\*[ \t]*$)?"
    return re.sub(pattern, one, text, flags=re.M)


def assemble():
    figures = []
    front = (REPORT / "0-front-matter.md").read_text(encoding="utf-8")
    cover, intro = front.split("\n# Introduction", 1)
    intro = "# Introduction" + intro.replace("## Task Assignment\n", "## Task Assignment\n" + note("tasks"), 1)
    parts = [
        intro,
        "# Part 1. Data Requirements Analysis\n\n" + figure_slots(shift_headings(
            (REPORT / "1-1-reference-systems.md").read_text(encoding="utf-8"), 1), REPORT, figures).replace(
            "Research Related Applications and Systems\n", "Research Related Applications and Systems\n" + note("1.1"), 1),
        shift_headings((REPORT / "1-2-proposed-system.md").read_text(encoding="utf-8"), 1),
        shift_headings((REPORT / "1-3-semantic-constraints.md").read_text(encoding="utf-8"), 1),
        figure_slots((REPORT / "2-eerd.md").read_text(encoding="utf-8"), REPORT, figures),
        figure_slots(re.sub(r"^# .*$", "# Part 3. Mapping to the Relational Schema",
                            (ROOT / "btl1/mapping/mapping.md").read_text(encoding="utf-8"), count=1, flags=re.M),
                     ROOT / "btl1/mapping", figures),
        '<div class="refs" markdown="1">\n\n' + (REPORT / "references.md").read_text(encoding="utf-8") + "\n</div>",
    ]
    body = markdown.markdown("\n\n".join(parts), extensions=["tables", "md_in_html"])
    headings = []

    def mark(m):
        level, inner = int(m.group(1)), m.group(2)
        headings.append((level, re.sub(r"<[^>]+>", "", html.unescape(inner)).strip()))
        return f'<h{level}><span class="mark">zzh{len(headings):03d}zz</span>{inner}</h{level}>'
    body = re.sub(r"<h([123])>(.*?)</h\1>", mark, body)
    body = re.sub(r"<p>(\[\d+\])", r'<p class="ref">\1', body)
    return cover, body, headings, figures


def page_html(cover, body, headings, pages):
    toc = ['<div class="toc"><div class="toc-title">Contents</div>']
    for i, (level, title) in enumerate(headings):
        toc.append(f'<div class="l{level}"><span>{html.escape(title)}</span><span class="dots"></span>'
                   f'<span>{pages[i] if pages else 0}</span></div>')
    toc.append(note("status") + "</div>")
    return (f'<!doctype html><html lang="en"><head><meta charset="utf-8"><title>BTL1 Group 5 draft</title>'
            f"<style>{CSS}</style></head><body>{cover}{''.join(toc)}{body}</body></html>")


def print_pdf(html_text, pdf_path):
    """In bằng Chrome headless. Chrome trên macOS in xong nhưng hay không tự thoát, nên chờ file
    PDF ghi xong (kích thước đứng yên) rồi tự tắt tiến trình."""
    html_path = OUT / "BTL1-Nhom5-draft.html"
    html_path.write_text(html_text, encoding="utf-8")
    pdf_path.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory() as profile:
        proc = subprocess.Popen([CHROME, "--headless", "--disable-gpu", "--no-pdf-header-footer",
                                 f"--user-data-dir={profile}", "--virtual-time-budget=10000",
                                 f"--print-to-pdf={pdf_path}", html_path.as_uri()],
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        size, still, start = -1, 0, time.time()
        while still < 3:
            if time.time() - start > 120:
                proc.kill()
                sys.exit("LỖI: Chrome không in được PDF sau 120 giây")
            time.sleep(0.5)
            now = pdf_path.stat().st_size if pdf_path.exists() else -1
            still = still + 1 if now > 0 and now == size else 0
            size = now
            if proc.poll() is not None and now > 0:
                break
        if proc.poll() is None:
            proc.terminate()
            proc.wait(timeout=10)
    return fitz.open(pdf_path)


def find_marks(doc, prefix):
    """Vị trí các dấu zz<prefix>NNNzz: số thứ tự, trang và hình chữ nhật của đúng chuỗi dấu."""
    found = {}
    for pno, page in enumerate(doc):
        for code in re.findall(rf"zz{prefix}(\d+)zz", page.get_text()):
            rects = page.search_for(f"zz{prefix}{code}zz")
            if rects:
                found.setdefault(int(code), (pno, rects[0]))
    return found


def main():
    errors = check_new_files()
    if errors:
        print(f"{len(errors)} LỖI ở phần viết mới:")
        for e in errors:
            print("  " + e)
        return 1
    OUT.mkdir(parents=True, exist_ok=True)
    cover, body, headings, figures = assemble()
    tmp = OUT / "pass1.pdf"
    doc = print_pdf(page_html(cover, body, headings, None), tmp)
    pages = [find_marks(doc, "h")[i + 1][0] + 1 for i in range(len(headings))]
    doc.close()
    pdf_path = OUT / "BTL1-Nhom5-draft.pdf"
    doc = print_pdf(page_html(cover, body, headings, pages), tmp)
    marks_h = find_marks(doc, "h")
    if [marks_h[i + 1][0] + 1 for i in range(len(headings))] != pages:
        print("LỖI: số trang của tiêu đề đổi sau khi điền mục lục, cần chạy thêm một vòng")
        return 1

    # Dán trang vector của hình vào các trang dành sẵn.
    marks_f = find_marks(doc, "fig")
    slots = [(n, f) for n, f in enumerate(figures, 1) if f]
    if sorted(marks_f) != [n for n, _ in slots]:
        print(f"LỖI: tìm thấy {len(marks_f)} trang hình, cần {len(slots)}")
        return 1
    for n, (a4, src_page) in slots:
        pno, cap = marks_f[n]
        page = doc[pno]
        box = fitz.Rect(SLOT_MARGIN, SLOT_MARGIN, page.rect.width - SLOT_MARGIN, cap.y0 - 6)
        src = fitz.open(a4)
        clip = src[src_page].rect + (EXPORT_MARGIN, EXPORT_MARGIN, -EXPORT_MARGIN, -EXPORT_MARGIN)
        k = min(box.width / clip.width, box.height / clip.height)
        w, h = clip.width * k, clip.height * k
        target = fitz.Rect(box.x0 + (box.width - w) / 2, box.y0 + (box.height - h) / 2, 0, 0)
        target.x1, target.y1 = target.x0 + w, target.y0 + h
        page.show_pdf_page(target, src, src_page, clip=clip)

    # Xóa dấu tìm vị trí, thêm chân trang và bookmark.
    total = doc.page_count
    for pno, page in enumerate(doc):
        for code in re.findall(r"zz(?:h|fig)\d+zz", page.get_text()):
            for r in page.search_for(code):
                page.add_redact_annot(r)
        page.apply_redactions(images=fitz.PDF_REDACT_IMAGE_NONE, graphics=fitz.PDF_REDACT_LINE_ART_NONE)
        if pno == 0:
            continue
        y = page.rect.height - 8 * MM
        page.insert_text((15 * MM, y), f"Database Systems, Assignment 1, Group 5. DRAFT of {DRAFT_DATE}, not for submission",
                         fontsize=7.5, fontname="helv", color=(0.35, 0.35, 0.35))
        label = f"Page {pno + 1} of {total}"
        page.insert_text((page.rect.width - 15 * MM - fitz.get_text_length(label, "helv", 7.5), y), label,
                         fontsize=7.5, fontname="helv", color=(0.35, 0.35, 0.35))
    doc.set_toc([[lvl, title, pages[i]] for i, (lvl, title) in enumerate(headings)])
    doc.save(pdf_path, garbage=3, deflate=True)
    # Tách riêng các phần đang chờ duyệt: từ trang của tiêu đề đầu tới trước trang của tiêu đề sau.
    titles = [t for _, t in headings]
    for name, (start, stop) in EXTRACTS.items():
        first, last = pages[titles.index(start)], pages[titles.index(stop)] - 1
        part = fitz.open()
        part.insert_pdf(doc, from_page=first - 1, to_page=max(first, last) - 1)
        part.save(OUT / f"BTL1-Nhom5-{name}.pdf", garbage=3, deflate=True)
    doc.close()
    tmp.unlink()

    html_out = page_html(cover, body, headings, pages)
    (OUT / "BTL1-Nhom5-draft.html").write_text(re.sub(r'<span class="mark">zz\w+zz</span>', "", html_out), encoding="utf-8")
    print(f"Đã ghép {len(headings)} tiêu đề, {len(figures)} hình ({len(slots)} trang hình vector), {total} trang")
    print(f"  {pdf_path.relative_to(ROOT)}")
    print(f"  {(OUT / 'BTL1-Nhom5-draft.html').relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
