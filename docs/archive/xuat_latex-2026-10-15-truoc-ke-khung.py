"""Chuyển mục 1.1, 1.2.1, 1.2.2 (markdown trong docs/report) sang LaTeX cho dự án Overleaf của nhóm.

Chạy từ gốc repo:  python3 tools/xuat_latex.py
Kết quả nằm ở docs/report/overleaf/ theo đúng cấu trúc thư mục trên Overleaf:
  BTL/content_updated.tex (1.1, 1.2.1, 1.2.2 và danh mục nguồn dạng thebibliography trong một file,
  đúng tên file mà main.tex của nhóm \\input)
  và Pics/ (18 ảnh của 1.1).
  BTL/semantic-constraints.tex (1.3) từ docs/report/1-3-semantic-constraints-group.md, bản chép từ
  Google Doc của nhóm phụ trách 1.3; content_updated.tex nạp file này qua HOOK_13.
  BTL/introduction.tex (Introduction không đánh số: Rationale, Objectives, Task assignment) từ phần
  sau bìa của docs/report/0-front-matter.md; content_updated.tex nạp file này qua HOOK_INTRO.
  BTL/part3-mapping.tex (Part 3) từ docs/mapping/mapping.md, kèm Pics/schema-u0-report.pdf (cả lược đồ
  và hai nửa phóng to); content_updated.tex nạp file này qua HOOK_P3.
File tự mở Part 1 (\\section* và đặt số mục là 1), nên 1.1 là \\subsection và 1.1.1 là \\subsubsection.
"""
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPORT = ROOT / "docs/report"
OUT = REPORT / "overleaf"

SECTION_LABELS = {"1.1": "sec:1-1", "1.1.1": "sec:1-1-1", "1.1.2": "sec:1-1-2", "1.1.3": "sec:1-1-3",
                  "1.1.4": "sec:1-1-4", "1.2": "sec:1-2", "1.2.1": "sec:1-2-1", "1.2.2": "sec:1-2-2",
                  "1.3": "sec:1-3"}


def esc(s):
    """Thoát ký tự đặc biệt của LaTeX trong văn bản thường."""
    s = s.replace("\\", r"\textbackslash{}")
    for a, b in [("&", r"\&"), ("%", r"\%"), ("$", r"\$"), ("#", r"\#"), ("_", r"\_"),
                 ("{", r"\{"), ("}", r"\}"), ("~", r"\textasciitilde{}"), ("^", r"\textasciicircum{}")]:
        s = s.replace(a, b)
    s = re.sub(r'"([^"]+)"', r"``\1''", s)
    return s


def inline(s, figs, in_table=False):
    """Đổi một đoạn markdown sang LaTeX: link, đậm, trích nguồn, tham chiếu hình và mục."""
    links = []

    def keep_link(m):
        links.append((m.group(1), m.group(2)))
        return f"\x00{len(links) - 1}\x00"
    s = re.sub(r"\[([^\]]+)\]\((https?://[^)]+)\)", keep_link, s)
    s = esc(s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"\\textbf{\1}", s)
    # [1], [2] liền nhau thành một \cite.
    s = re.sub(r"\[(\d+)\](?:, \[(\d+)\])*",
               lambda m: r"\cite{" + ",".join(f"ref{n}" for n in re.findall(r"\d+", m.group(0))) + "}", s)
    lab = lambda n: r"\ref{" + figs[int(n) - 1] + "}"
    s = re.sub(r"\b(Figures|Figs\.) (\d+) (to|and) (\d+)",
               lambda m: f"{m.group(1)}~{lab(m.group(2))} {m.group(3)}~{lab(m.group(4))}", s)
    s = re.sub(r"\b(Figure|Fig\.) (\d+)", lambda m: f"{m.group(1)}~{lab(m.group(2))}", s)
    s = re.sub(r"\bSection (1\.[123](?:\.\d)?)\b",
               lambda m: f"Section~\\ref{{{SECTION_LABELS[m.group(1)]}}}" if m.group(1) in SECTION_LABELS else m.group(0), s)
    # Cho phép xuống dòng sau dấu gạch dưới của tên dài như COURSE_QUESTION, kể cả trong văn xuôi.
    s = s.replace(r"\_", r"\_\allowbreak{}")
    if in_table:
        # Ở cột hẹp còn cho xuống dòng sau dấu chấm của INSTRUCTOR_APPLICATION.Status.
        s = re.sub(r"(?<=[a-z])\.(?=[A-Z])", r".\\allowbreak{}", s)
        s = re.sub(r"(?<=[A-Z])\.(?=[A-Z])", r".\\allowbreak{}", s)
    for i, (text, url) in enumerate(links):
        s = s.replace(f"\x00{i}\x00", r"\href{" + url.replace("%", r"\%").replace("#", r"\#") + "}{" + esc(text) + "}")
    return s


# Độ rộng cột và số dòng mỗi tabular của các bảng trong Part 3, tra theo ô tiêu đề đầu tiên. Bảng khác
# dùng độ rộng chỉnh cho 1.1 theo số cột.
TABLE_LAYOUT = {"Relationship": ([0.18, 0.21, 0.19, 0.19, 0.13], 9),
                "EERD element": ([0.27, 0.17, 0.08, 0.38], 16),
                "Source of the tables": ([0.60, 0.15, 0.15], 9)}


def table(lines, figs, long):
    head = [c.strip() for c in lines[0].strip("|").split("|")]
    rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in lines[2:]]
    n = len(head)
    widths, size = TABLE_LAYOUT.get(head[0], (None, 9 if long else len(rows)))
    if widths:
        spec = "".join(r"p{%.2f\linewidth}" % w for w in widths)
    elif n == 4:
        spec = r"p{0.04\linewidth}p{0.30\linewidth}p{0.13\linewidth}p{0.43\linewidth}"
    elif n == 5:
        spec = r"p{0.05\linewidth}p{0.25\linewidth}p{0.12\linewidth}p{0.31\linewidth}p{0.16\linewidth}"
    else:
        spec = "".join(r"p{%.2f\linewidth}" % w for w in ([0.25, 0.35, 0.27] if n == 3 else [0.9 / n] * n))
    spec = r">{\raggedright\arraybackslash}" + spec.replace("}p{", r"}>{\raggedright\arraybackslash}p{")
    hdr = " & ".join(r"\textbf{" + inline(c, figs, True) + "}" for c in head) + r" \\"
    cells = [" & ".join(inline(c, figs, True) for c in r) + r" \\" for r in rows]
    # Bảng dài được chia thành nhiều tabular liền nhau, mỗi phần lặp lại dòng tiêu đề, thay vì dùng
    # longtable: main.tex của nhóm không nạp longtable, và file này phải biên dịch được với preamble đó.
    parts = []
    for k in range(0, len(cells), size):
        parts.append("\n".join([r"\begin{center}", r"{\small\setlength{\tabcolsep}{4pt}",
                                 r"\begin{tabular}{" + spec + "}", r"\toprule", hdr, r"\midrule",
                                 "\n".join(cells[k:k + size]), r"\bottomrule", r"\end{tabular}}", r"\end{center}"]))
    return "\n".join(parts)


def convert(md, figs, level_of):
    out, lines, i = [], md.splitlines(), 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        m = re.match(r"^(#+) (?:(\d+(?:\.\d+)*) )?(.*)$", line)
        if m:
            cmd = level_of(len(m.group(1)))
            out.append(f"\\{cmd}{{{inline(m.group(3), figs)}}}")
            if m.group(2) in SECTION_LABELS:
                out[-1] += f"\\label{{{SECTION_LABELS[m.group(2)]}}}"
            out.append("")
            i += 1
            continue
        if line.startswith("|"):
            block = []
            while i < len(lines) and lines[i].startswith("|"):
                block.append(lines[i])
                i += 1
            out += [table(block, figs, long=len(block) > 8), ""]
            continue
        m = re.match(r"^!\[[^\]]*\]\(figures/([^)]+)\)$", line)
        if m:
            name = m.group(1)
            j = i + 1
            while not lines[j].strip():
                j += 1
            cap = re.match(r"^\*Figure \d+\. (.*)\*$", lines[j]).group(1)
            out += [r"\begin{figure}[!htbp]", r"\centering",
                    r"\includegraphics[width=0.9\linewidth,height=0.4\textheight,keepaspectratio]{Pics/" + name + "}",
                    r"\caption{" + inline(cap, figs) + "}", r"\label{fig:" + name[:-4] + "}", r"\end{figure}", ""]
            i = j + 1
            continue
        out += [inline(line, figs), ""]
        i += 1
    return "\n".join(out).rstrip() + "\n"


HEADER = ("% {title}\n% Sinh tự động bởi tools/xuat_latex.py từ docs/report/{src}. Sửa file markdown rồi chạy lại script.\n"
          "% emergencystretch cho TeX giãn dòng thêm khi một tên dài như COURSE_QUESTION rơi vào cuối dòng.\n"
          "\\setlength{{\\emergencystretch}}{{1.5em}}\n\n")


# main.tex của nhóm để Introduction không đánh số và \input file này ngay sau mục lục, nên file tự mở
# Part 1 và ép số mục về 1 để 1.1 không thành 0.1. Part sau dùng \section thường sẽ thành 2.
PART1 = (r"\section*{Part 1. Data requirements analysis}" "\n"
         r"\phantomsection\addcontentsline{toc}{section}{Part 1. Data requirements analysis}" "\n"
         r"\setcounter{section}{1}\setcounter{subsection}{0}" "\n\n")
# Part 2 chỉ gồm hình, như bài mẫu: đề chỉ đòi EERD rõ nét, nhúng trong PDF, không vẽ tay, không link.
# Sơ đồ gốc (eerd-u0.pdf, 2228 x 1356 pt, chữ 8.6 pt) quá rộng cho một trang A4, nên Part 2 gồm một trang
# toàn sơ đồ để xem tổng thể và bốn trang phóng to bốn góc, cắt từ chính file vector đó. Mỗi trang là trang
# ngang: nội dung xoay 90 độ trong một minipage cỡ \textheight x \textwidth, rồi trang được gắn /Rotate 90
# (giống gói pdflscape) để trình xem PDF hiện nó đứng thẳng. Lề hẹp bằng \newgeometry và \captionof đều
# dùng gói có sẵn trong main.tex; \pdfpageattr chỉ có ở pdfLaTeX, máy khác thì trang chỉ không tự xoay.
EERD_SRC = ROOT / "docs/eerd/export/eerd-u0.pdf"
EERD_OUT = "eerd-u0-report.pdf"
EERD_COLS, EERD_ROWS = 2, 2
TILE_NAMES = ["upper left", "upper right", "lower left", "lower right"]


def eerd_report_pdf(out_path):
    """Ghi file PDF một trang toàn sơ đồ và bốn trang góc, mỗi trang vừa khít nội dung. Trả về cỡ các trang."""
    import fitz
    from xuat_eerd import OVERLAP, best_cut
    src = fitz.open(EERD_SRC)
    page = src[0]
    words, r = page.get_text("words"), page.rect

    def edges(n, size, axis):
        cuts = [best_cut(words, size * (k / n - 0.03), size * (k / n + 0.03), axis) for k in range(1, n)]
        lo = [0] + [best_cut(words, c - OVERLAP * 2, c - 15, axis) for c in cuts]
        hi = [best_cut(words, c + 15, c + OVERLAP * 2, axis) for c in cuts] + [size]
        return list(zip(lo, hi))
    clips = [r] + [fitz.Rect(x0, y0, x1, y1) for (y0, y1) in edges(EERD_ROWS, r.height, "y")
                   for (x0, x1) in edges(EERD_COLS, r.width, "x")]
    return crop_pages(src, clips, out_path)


def crop_pages(src, clips, out_path):
    """Mỗi vùng cắt của trang đầu thành một trang vừa khít nội dung, vẫn là vector."""
    import fitz
    out = fitz.open()
    for clip in clips:
        out.new_page(width=clip.width, height=clip.height).show_pdf_page(
            fitz.Rect(0, 0, clip.width, clip.height), src, 0, clip=clip)
    out.save(out_path)
    return [(c.width, c.height) for c in clips]


ROTATE_ON = r"\ifdefined\pdfpageattr\global\pdfpageattr\expandafter{\eerdpageattr /Rotate 90}\fi"
ROTATE_OFF = r"\ifdefined\pdfpageattr\global\pdfpageattr\expandafter{\eerdpageattr}\fi"


def eerd_page(i, caption, heading=""):
    return "\n".join([
        r"\thispagestyle{empty}", ROTATE_ON,
        r"\noindent\rotatebox{90}{\begin{minipage}[c][\eerdH][c]{\eerdW}\centering",
        heading,
        r"\includegraphics[page=%d,width=\linewidth,height=\dimexpr\eerdH-%s\relax,keepaspectratio]{Pics/%s}"
        % (i + 1, "16mm" if heading else "9mm", EERD_OUT),
        r"\captionof{figure}{%s}\label{fig:eerd-%d}" % (caption, i),
        r"\end{minipage}}", r"\clearpage", ""])


PART2 = "\n".join([
    r"\clearpage",
    r"\newgeometry{margin=8mm}",
    r"\ifdefined\pdfpageattr\xdef\eerdpageattr{\the\pdfpageattr}\fi",
    r"\edef\eerdW{\the\textheight}\edef\eerdH{\the\textwidth}",
    r"\phantomsection\addcontentsline{toc}{section}{Part 2. EERD design}",
    r"\setcounter{section}{2}\setcounter{subsection}{0}", "",
    eerd_page(0, "EERD of the proposed online learning platform. Figures that follow enlarge its four quarters.",
              r"{\Large\bfseries Part 2. EERD design\par}\medskip"),
    *(eerd_page(k + 1, "The %s quarter of the EERD, enlarged." % name) for k, name in enumerate(TILE_NAMES)),
    ROTATE_OFF, r"\restoregeometry", ""])

# Part 3 lấy từ docs/mapping/mapping.md, bản nhóm chốt ngày 15/10. Hình lược đồ (schema-u0.pdf, 723 x 1562 pt)
# là trang dọc nên không cần xoay như EERD: một trang cả lược đồ và hai trang nửa trên, nửa dưới phóng to,
# cắt bằng đúng hàm mà tools/xuat_luoc_do.py dùng cho bản A4. Ba trang hình dùng lề hẹp như Part 2.
SRC_P3 = ROOT / "docs/mapping/mapping.md"
OUT_P3 = "BTL/part3-mapping.tex"  # đúng tên mà HOOK_P3 chờ
SCHEMA_SRC = ROOT / "docs/mapping/export/schema-u0.pdf"
SCHEMA_OUT = "schema-u0-report.pdf"
# Step 1 liệt kê mười hai cụm TÊN(Khóa) liền nhau, cần giãn dòng nhiều hơn các phần khác mới không tràn lề.
PART3 = (r"\setlength{\emergencystretch}{3em}" "\n\n"
         r"\section*{Part 3. Mapping to the relational schema}" "\n"
         r"\phantomsection\addcontentsline{toc}{section}{Part 3. Mapping to the relational schema}" "\n"
         r"\setcounter{section}{3}\setcounter{subsection}{0}" "\n\n")


def schema_report_pdf(out_path):
    import fitz
    from xuat_luoc_do import cut_halves
    src = fitz.open(SCHEMA_SRC)
    return crop_pages(src, [src[0].rect] + cut_halves(src[0]), out_path)


def schema_pages(captions):
    pages = [r"\clearpage", r"\newgeometry{margin=8mm}"]
    for i, cap in enumerate(captions):
        pages += [r"\thispagestyle{empty}",
                  r"\noindent\begin{minipage}[c][\textheight][c]{\textwidth}\centering",
                  r"\includegraphics[page=%d,width=\linewidth,height=\dimexpr\textheight-9mm\relax,keepaspectratio]{Pics/%s}"
                  % (i + 1, SCHEMA_OUT),
                  r"\captionof{figure}{%s.}\label{fig:schema-%d}" % (esc(cap), i),
                  r"\end{minipage}", r"\clearpage"]
    return "\n".join(pages + [r"\restoregeometry", ""])


def part3(figs):
    """Part 3 tự mở bằng PART3 thay cho tiêu đề markdown; ba dòng hình liền nhau thành ba trang hình."""
    lines = SRC_P3.read_text(encoding="utf-8").splitlines()[1:]
    imgs = [(i, m.group(1)) for i, l in enumerate(lines) if (m := re.match(r"^!\[([^\]]*)\]\(export/[^)]+\)$", l))]
    first, last = imgs[0][0], imgs[-1][0]
    assert len(imgs) == 3 and all(not l.strip() or l.startswith("![") for l in lines[first:last]), imgs
    caps = [c for _, c in imgs]
    pre, post = "\n".join(lines[:first]), "\n".join(lines[last + 1:])
    levels = {1: "section*", 2: "subsection*"}.get
    return (HEADER.format(title="Part 3. Mapping to the relational schema", src="../mapping/mapping.md")
            + PART3 + convert(pre, figs, levels) + "\n" + schema_pages(caps) + "\n"
            + unnumbered_toc(allow_break_before_key(convert(post, figs, levels)))).replace(
        "docs/report/../mapping/", "docs/mapping/")


def allow_break_before_key(tex):
    """Step 1 liệt kê liền nhau những cụm như INSTRUCTOR_APPLICATION(ApplicationID) không có chỗ ngắt dòng."""
    return re.sub(r"(?<=[A-Z])\(", r"\\allowbreak{}(", tex)

# Chỗ chờ cho phần của các bạn khác: tạo file có đúng tên này trên Overleaf là phần đó hiện đúng chỗ,
# không phải sửa file sinh tự động này.
HOOK_13 = r"\IfFileExists{BTL/semantic-constraints.tex}{\input{BTL/semantic-constraints}}{}"
HOOK_P3 = r"\IfFileExists{BTL/part3-mapping.tex}{\clearpage\input{BTL/part3-mapping}}{}"
HOOK_INTRO = r"\IfFileExists{BTL/introduction.tex}{\input{BTL/introduction}\clearpage}{}"

OUT_FILE = "BTL/content_updated.tex"  # trùng tên file nội dung mà main.tex của nhóm \input
SRC_13 = "1-3-semantic-constraints-group.md"
OUT_13 = "BTL/semantic-constraints.tex"  # đúng tên mà HOOK_13 chờ
OUT_INTRO = "BTL/introduction.tex"  # đúng tên mà HOOK_INTRO chờ


def unnumbered_toc(tex):
    """Introduction không đánh số nhưng vẫn phải có trong mục lục."""
    return re.sub(r"^\\(section|subsection)\*\{([^}]*)\}$",
                  lambda m: m.group(0) + "\n\\phantomsection\\addcontentsline{toc}{" + m.group(1) + "}{" + m.group(2) + "}",
                  tex, flags=re.M)


def main():
    text11 = (REPORT / "1-1-reference-systems.md").read_text(encoding="utf-8")
    figs = ["fig:" + n[:-4] for n in re.findall(r"^!\[[^\]]*\]\(figures/([^)]+)\)$", text11, re.M)]
    (OUT / "BTL").mkdir(parents=True, exist_ok=True)
    (OUT / "Pics").mkdir(exist_ok=True)
    for f in figs:
        shutil.copy2(REPORT / "figures" / (f[4:] + ".png"), OUT / "Pics" / (f[4:] + ".png"))

    levels = {1: "subsection", 2: "subsubsection", 3: "paragraph"}.get
    text12 = (REPORT / "1-2-proposed-system.md").read_text(encoding="utf-8")
    sizes = eerd_report_pdf(OUT / "Pics" / EERD_OUT)
    refs = (REPORT / "references.md").read_text(encoding="utf-8")
    intro = next(l for l in refs.splitlines() if l.startswith("All sources"))
    items = re.findall(r"^\\\[(\d+)\\\] (.*)$", refs, re.M)
    assert [int(n) for n, _ in items] == list(range(1, len(items) + 1))
    bib = [r"\begin{thebibliography}{99}", "% " + intro, ""]
    bib += [f"\\bibitem{{ref{n}}} " + inline(entry, figs) for n, entry in items]
    bib.append(r"\end{thebibliography}")

    rule = "% " + "=" * 70 + "\n"
    body = (HEADER.format(title="Part 1 (1.1 đến 1.2.2), Part 2 (hình EERD) và danh mục nguồn",
                          src="1-1-reference-systems.md, 1-2-proposed-system.md và references.md")
            + rule + "% Introduction\n" + rule + HOOK_INTRO + "\n\n"
            + PART1 + rule + "% 1.1\n" + rule + "\n" + convert(text11, figs, levels) + "\n"
            + rule + "% 1.2 và 1.2.1\n" + rule + "\n" + convert(text12, figs, levels).replace(
                r"\subsubsection{Describe entity types", rule + "% 1.2.2\n" + rule + "\n" + r"\subsubsection{Describe entity types", 1)
            + "\n" + rule + "% 1.3 (phần của bạn khác, xem HOOK_13 trong tools/xuat_latex.py)\n" + rule + HOOK_13 + "\n\n"
            + rule + "% Part 2\n" + rule + "\n" + PART2
            + "\n" + rule + "% Part 3 (phần của bạn khác)\n" + rule + HOOK_P3 + "\n"
            + "\n" + rule + "% References\n" + rule + "\n" + "\n".join(bib) + "\n")
    (OUT / OUT_FILE).write_text(body, encoding="utf-8")
    text13 = (REPORT / SRC_13).read_text(encoding="utf-8")
    (OUT / OUT_13).write_text(HEADER.format(title="1.3 Semantic constraints", src=SRC_13)
                              + convert(text13, figs, levels), encoding="utf-8")
    front = (REPORT / "0-front-matter.md").read_text(encoding="utf-8")
    intro = "# Introduction" + front.split("\n# Introduction", 1)[1]
    intro_levels = {1: "section*", 2: "subsection*"}.get
    (OUT / OUT_INTRO).write_text(HEADER.format(title="Introduction", src="0-front-matter.md (phần sau bìa)")
                                 + unnumbered_toc(convert(intro, figs, intro_levels)), encoding="utf-8")
    schema_report_pdf(OUT / "Pics" / SCHEMA_OUT)
    (OUT / OUT_P3).write_text(part3(figs), encoding="utf-8")
    keep = {f[4:] + ".png" for f in figs} | {EERD_OUT, SCHEMA_OUT}
    for old in (OUT / "Pics").iterdir():
        if old.name not in keep:
            old.unlink()
    for old in (OUT / "BTL").glob("*.tex"):
        if old.name not in (Path(OUT_FILE).name, Path(OUT_13).name, Path(OUT_INTRO).name, Path(OUT_P3).name):
            old.unlink()
    print(f"Đã xuất {OUT_FILE}, {OUT_13}, {OUT_INTRO}, {OUT_P3}, {len(figs)} ảnh, {EERD_OUT} ({len(sizes)} trang)"
          f" và {SCHEMA_OUT} vào {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
