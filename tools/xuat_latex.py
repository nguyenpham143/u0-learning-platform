"""Chuyển mục 1.1, 1.2.1, 1.2.2 (markdown trong btl1/report) sang LaTeX cho dự án Overleaf của nhóm.

Chạy từ gốc repo:  python3 tools/xuat_latex.py
Kết quả nằm ở btl1/report/overleaf/ theo đúng cấu trúc thư mục trên Overleaf:
  BTL/content_updated.tex (1.1, 1.2.1, 1.2.2 và danh mục nguồn dạng thebibliography trong một file,
  đúng tên file mà main.tex của nhóm \\input)
  và Pics/ (ảnh của 1.1).
  BTL/semantic-constraints.tex (1.3) từ btl1/report/1-3-semantic-constraints-group.md, bản chép từ
  Google Doc của nhóm phụ trách 1.3; content_updated.tex nạp file này qua HOOK_13.
  BTL/introduction.tex (Introduction không đánh số: Rationale, Objectives, Task assignment) từ phần
  sau bìa của btl1/report/0-front-matter.md; content_updated.tex nạp file này qua HOOK_INTRO.
  BTL/part3-mapping.tex (Part 3) từ btl1/mapping/mapping.md, kèm Pics/schema-u0-report.pdf (bản chép của
  hình lược đồ); content_updated.tex nạp file này qua HOOK_P3.
  BTL/part4-physical-design.tex và BTL/part5-application.tex (Part 4 và Part 5 của BTL2) từ
  btl2/docs/bao-cao/, kèm ảnh kết quả chạy chép từ btl2/docs/hinh/ vào Pics/; nạp qua HOOK_P4, HOOK_P5.
File tự mở Part 1 (\\section* và đặt số mục là 1), nên 1.1 là \\subsection và 1.1.1 là \\subsubsection.
"""
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPORT = ROOT / "btl1/report"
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


# Độ rộng cột của bảng đếm bảng và bảng cột được NULL (thêm 17/10) trong Part 3, tra theo ô tiêu đề đầu
# tiên. Bảng khác dùng độ rộng chỉnh cho 1.1 theo số cột.
TABLE_WIDTHS = {"Source of the tables": [0.60, 0.15, 0.15], "Reason": [0.32, 0.58]}
# Cột liệt kê tên cột kiểu COURSE.PublishedAt, ngăn bằng dấu phẩy: mỗi tên đặt trong \mbox để chỉ xuống dòng
# sau dấu phẩy, không ngắt giữa CATEGORY. và ParentCategoryID.
KEEP_ITEMS = {"Reason": 1}


def table(lines, figs, fmt=None, widths=None, size=r"\small"):
    """fmt đổi một ô markdown sang LaTeX (mặc định inline của BTL1); widths là độ rộng cột tính theo
    \\linewidth, dùng cho Part 4 và Part 5 của BTL2 (bảng của BTL1 tra TABLE_WIDTHS hoặc theo số cột)."""
    fmt = fmt or (lambda c, in_table=False: inline(c, figs, in_table))
    head = [c.strip() for c in lines[0].strip("|").split("|")]
    rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in lines[2:]]
    n = len(head)
    if widths:
        spec = "".join(r"p{%.3f\linewidth}" % w for w in widths)
    elif head[0] in TABLE_WIDTHS:
        spec = "".join(r"p{%.2f\linewidth}" % w for w in TABLE_WIDTHS[head[0]])
    elif n == 4:
        spec = r"p{0.04\linewidth}p{0.30\linewidth}p{0.13\linewidth}p{0.43\linewidth}"
    elif n == 5:
        spec = r"p{0.05\linewidth}p{0.25\linewidth}p{0.12\linewidth}p{0.31\linewidth}p{0.16\linewidth}"
    else:
        spec = "".join(r"p{%.2f\linewidth}" % w for w in ([0.25, 0.35, 0.27] if n == 3 else [0.9 / n] * n))
    spec = "|" + spec.replace("}p{", "}|p{") + "|"
    spec = spec.replace("p{", r">{\raggedright\arraybackslash}p{")
    hdr = " & ".join(r"\textbf{" + fmt(c, True) + "}" for c in head)
    keep = None if widths else KEEP_ITEMS.get(head[0])
    cell = lambda k, c: (", ".join(r"\mbox{" + fmt(x) + "}" for x in c.split(", "))
                         if k == keep else fmt(c, True))
    cells = [" & ".join(cell(k, c) for k, c in enumerate(r)) for r in rows]
    # Khung đủ bốn phía, chữ và đường kẻ màu đen: \arrayrulecolor ở trang bìa của main.tex đổi màu đường kẻ
    # cho cả tài liệu, nên phải đặt lại. main.tex không nạp longtable, nên mỗi dòng là một tabular riêng xếp
    # sát nhau: TeX ngắt trang được giữa hai dòng bất kỳ, đường kẻ dưới của dòng trên đè đúng lên đường kẻ
    # trên của dòng dưới (lùi lại một \arrayrulewidth), dòng đầu trang mới vẫn có khung trên, và dòng tiêu
    # đề không bị tách khỏi dòng dữ liệu đầu tiên.
    row = lambda c: r"\begin{tabular}{" + spec + r"}\hline" + "\n" + c + r" \\ \hline\end{tabular}\par"
    sep = r"\nointerlineskip\vskip-\arrayrulewidth"
    out = [r"\par\begingroup" + size + r"\setlength{\tabcolsep}{4pt}\setlength{\parskip}{0pt}"
           r"\renewcommand{\arraystretch}{1.2}\centering",
           r"\ifdefined\arrayrulecolor\arrayrulecolor{black}\fi", r"\medskip",
           row(hdr), r"\nobreak" + sep]
    for k, c in enumerate(cells):
        out += [row(c)] + ([sep] if k < len(cells) - 1 else [])
    out.append(r"\medskip\endgroup")
    return "\n".join(out)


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
            out += [table(block, figs), ""]
            continue
        m = re.match(r"^!\[[^\]]*\]\(figures/([^)]+)\)$", line)
        if m:
            name = m.group(1)
            j = i + 1
            while not lines[j].strip():
                j += 1
            cap = re.match(r"^\*Figure \d+\. (.*)\*$", lines[j]).group(1)
            # Hình đặt tại chỗ (minipage + \captionof) chứ không thả nổi: ngày 16/10, khi 1.1 ngắn lại, LaTeX đẩy
            # cả bảy hình của 1.1 xuống giữa 1.2.1. minipage giữ hình và chú thích trên cùng một trang.
            out += [r"\par\medskip\noindent\begin{minipage}{\linewidth}\centering",
                    r"\includegraphics[width=0.9\linewidth,height=0.4\textheight,keepaspectratio]{Pics/" + name + "}",
                    r"\captionof{figure}{" + inline(cap, figs) + r"}\label{fig:" + name[:-4] + "}",
                    r"\end{minipage}\par\medskip", ""]
            i = j + 1
            continue
        out += [inline(line, figs), ""]
        i += 1
    return "\n".join(out).rstrip() + "\n"


HEADER = ("% {title}\n% Sinh tự động bởi tools/xuat_latex.py từ btl1/report/{src}. Sửa file markdown rồi chạy lại script.\n"
          "% emergencystretch cho TeX giãn dòng thêm khi một tên dài như COURSE_QUESTION rơi vào cuối dòng.\n"
          "% uchyph=0 cấm ngắt từ bắt đầu bằng chữ hoa, để tên thuộc tính như ReviewedAt không bị tách hai dòng.\n"
          "\\setlength{{\\emergencystretch}}{{4em}}\n\\uchyph=0\n\n")


# main.tex của nhóm để Introduction không đánh số và \input file này ngay sau mục lục, nên file tự mở
# Part 1 và ép số mục về 1 để 1.1 không thành 0.1. Part sau dùng \section thường sẽ thành 2.
PART1 = (r"\section*{Part 1. Data requirements analysis}" "\n"
         r"\phantomsection\addcontentsline{toc}{section}{Part 1. Data requirements analysis}" "\n"
         r"\setcounter{section}{1}\setcounter{subsection}{0}" "\n\n")
# Part 2 chỉ gồm một hình, như bài mẫu: đề chỉ đòi EERD rõ nét, nhúng trong PDF, không vẽ tay, không link.
# Ngày 15/10 anh bỏ bốn trang phóng to bốn góc, chỉ giữ một hình cả sơ đồ. Sơ đồ gốc (eerd-u0.pdf, 2228 x
# 1356 pt) là vector, nên phóng to trong trình xem PDF vẫn nét. Trang hình là trang ngang: nội dung xoay
# 90 độ trong một minipage cỡ \textheight x \textwidth, rồi trang được gắn /Rotate 90 (giống gói pdflscape)
# để trình xem PDF hiện nó đứng thẳng. Lề hẹp bằng \newgeometry và \captionof đều dùng gói có sẵn trong
# main.tex; \pdfpageattr chỉ có ở pdfLaTeX, máy khác thì trang chỉ không tự xoay.
EERD_SRC = ROOT / "btl1/eerd/export/eerd-u0.pdf"
EERD_OUT = "eerd-u0-report.pdf"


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
    eerd_page(0, r"EERD of the proposed online learning platform, drawn in the notation of the course textbook~\cite{ref14} and slides~\cite{ref15}.",r"{\Large\bfseries Part 2. EERD design\par}\medskip"),
    ROTATE_OFF, r"\restoregeometry", ""])

# Part 3 lấy từ btl1/mapping/mapping.md, bản nhóm chốt ngày 15/10. Hình lược đồ (schema-u0.pdf, 723 x 1562 pt)
# là trang dọc nên không cần xoay như EERD. Ngày 15/10 anh bỏ hai trang phóng to nửa trên và nửa dưới, chỉ
# giữ một hình cả lược đồ, đặt trên trang lề hẹp như Part 2. Ngày 16/10 anh chốt Part 3 bám rubric như bài
# mẫu: bỏ các mục Step 1 đến Step 9, bảng truy vết và mục kiểm tra lược đồ, chỉ còn đoạn đọc hình, hình lược
# đồ và phần biện luận đếm bảng.
SRC_P3 = ROOT / "btl1/mapping/mapping.md"
OUT_P3 = "BTL/part3-mapping.tex"  # đúng tên mà HOOK_P3 chờ
SCHEMA_SRC = ROOT / "btl1/mapping/export/schema-u0.pdf"
SCHEMA_OUT = "schema-u0-report.pdf"
PART3 = (r"\section*{Part 3. Mapping to the relational schema}" "\n"
         r"\phantomsection\addcontentsline{toc}{section}{Part 3. Mapping to the relational schema}" "\n"
         r"\setcounter{section}{3}\setcounter{subsection}{0}" "\n\n")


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
    """Part 3 tự mở bằng PART3 thay cho tiêu đề markdown; dòng hình thành một trang hình."""
    lines = SRC_P3.read_text(encoding="utf-8").splitlines()[1:]
    imgs = [(i, m.group(1)) for i, l in enumerate(lines) if (m := re.match(r"^!\[([^\]]*)\]\(export/[^)]+\)$", l))]
    first, last = imgs[0][0], imgs[-1][0]
    assert len(imgs) == 1 and all(not l.strip() or l.startswith("![") for l in lines[first:last]), imgs
    caps = [c for _, c in imgs]
    pre, post = "\n".join(lines[:first]), "\n".join(lines[last + 1:])
    levels = {1: "section*", 2: "subsection*"}.get
    return (HEADER.format(title="Part 3. Mapping to the relational schema", src="../mapping/mapping.md")
            + PART3 + unnumbered_toc(convert(pre, figs, levels)) + "\n" + schema_pages(caps) + "\n"
            + unnumbered_toc(convert(post, figs, levels))).replace(
        "btl1/report/../mapping/", "btl1/mapping/")


# Part 4 và Part 5 của BTL2 (1/12/2026, anh chốt nối tiếp Part 1 đến Part 3 trong cùng file Overleaf).
# Nguồn là btl2/docs/bao-cao/4-physical-design.md và 5-application.md; ảnh ở btl2/docs/hinh/. Số bảng, số hình
# và số listing đã nằm cứng trong markdown (Table 4.1, Figure 5.1, Listing 4.1), nên chú thích ở đây là chữ
# thường, không dùng bộ đếm của LaTeX: số mục của main.tex thì vẫn tự đánh (\setcounter như Part 3) và được
# soát khớp với số trong markdown. Mã SQL dùng môi trường verbatim có sẵn của LaTeX vì main.tex không nạp
# listings; dòng dài hơn CODE_WIDTH ký tự được ngắt ở dấu cách và thụt thêm bốn ký tự.
BTL2 = ROOT / "btl2/docs/bao-cao"
HINH = ROOT / "btl2/docs/hinh"
CODE_WIDTH = 96
# Từ 5/12/2026 các số dưới tính cho khung của báo cáo BTL1 đã nộp, cũng là main.tex trên Overleaf và khung của
# tools/dung_pdf_btl2.py: lớp article cỡ 10, bề rộng dòng 418.25 pt. Trước đó tính cho lớp 12pt, lề 1 inch.
LINE_PT = 418  # bề rộng dòng thấp nhất mà bảng của BTL2 phải vừa
CHAR_PT = 4.85  # bề rộng một ký tự của chữ \\small (9 pt) trong lớp cỡ 10, kể cả chữ máy chữ
CAP_RE = re.compile(r"^(Table|Listing) (\d+\.\d+): (.*)$")
IMG_RE = re.compile(r"^!\[Figure (\d+\.\d+): (.*)\]\(\.\./hinh/([^)]+)\)$")
HEAD_RE = re.compile(r"^(##|###) (\d+(?:\.\d+)+) (.*)$")
CODE_ESC = {"\\": r"\textbackslash{}", "&": r"\&", "%": r"\%", "$": r"\$", "#": r"\#", "_": r"\_\allowbreak{}",
            "{": r"\{", "}": r"\}", "~": r"\textasciitilde{}", "^": r"\textasciicircum{}",
            "<": r"\textless{}", ">": r"\textgreater{}", "|": r"\textbar{}"}


def inline2(s, in_table=False):
    """Đổi một đoạn markdown của BTL2 sang LaTeX: đoạn mã trong dấu huyền thành \\texttt, còn lại là chữ thường.
    Không đổi 'Figure 4.1' hay 'Section 4.3' thành \\ref như inline của BTL1 (chúng là chữ thường)."""
    spans = []

    def keep(m):
        spans.append(m.group(1))
        return f"\x00{len(spans) - 1}\x00"
    s = re.sub(r"`([^`\n]+)`", keep, s)
    s = esc(s).replace(r"\_", r"\_\allowbreak{}")
    for i, code in enumerate(spans):
        t = re.sub(r"[\\&%$#_{}~^<>|]", lambda m: CODE_ESC[m.group(0)], code)
        # Dấu nháy đơn trong mã giữ thẳng (U+0027) như trong SQL; \texttt mặc định in thành dấu cong.
        t = t.replace("'", r"\textquotesingle{}")
        if in_table:
            t = t.replace(".", r".\allowbreak{}")
        s = s.replace(f"\x00{i}\x00", r"\texttt{" + t + "}")
    return s


def auto_widths(head, rows):
    """Độ rộng cột và cỡ chữ của bảng. Mỗi cột trước hết nhận đủ chỗ cho từ không ngắt được dài nhất (chỉ ngắt
    ở dấu cách và dấu gạch dưới; dấu chấm chỉ ngắt được trong đoạn mã, nên không tính), phần còn lại chia theo độ dài trung bình của cột. Tính cho bề rộng
    dòng LINE_PT và chữ \\small của lớp cỡ 10; bảng nhiều cột mà không đủ chỗ thì hạ cỡ chữ (\\footnotesize,
    \\scriptsize, tức 8 pt và 7 pt) cho tới khi vừa."""
    n = len(head)
    assert all(len(r) == n for r in rows), (head, [r for r in rows if len(r) != n])
    cols = [[c.replace("`", "") for c in [head[j]] + [r[j] for r in rows]] for j in range(n)]
    longest = [max(sum(1.4 if ch.isupper() else 1.0 for ch in w) for c in col for w in re.split(r"[\s_]+", c))
               for col in cols]  # chữ hoa rộng hơn chữ thường
    avg = [min(sum(len(c) for c in col) / len(col), 45) for col in cols]
    for scale, size in ((1.0, r"\small"), (0.89, r"\footnotesize"), (0.78, r"\scriptsize")):
        cw = CHAR_PT * scale * 1.08  # 1.08: tiêu đề in đậm
        need = [x * cw + 8.5 for x in longest]
        want = [max(m, a * CHAR_PT * scale + 8.5) for m, a in zip(need, avg)]
        spare = LINE_PT - 0.4 * (n + 1) - sum(need)
        if spare >= 0:
            break
    extra = sum(w - m for w, m in zip(want, need))
    k = min(1.0, spare / extra) if extra > 0 and spare > 0 else 0.0
    # Làm tròn xuống ba chữ số, vì độ rộng in ra bằng %.3f mà làm tròn lên thì tổng các cột vượt bề rộng dòng.
    return [int((m + (w - m) * k - 8) / LINE_PT * 1000) / 1000 for w, m in zip(want, need)], size


def wrap_code(line):
    out, indent = [], len(line) - len(line.lstrip(" "))
    while len(line) > CODE_WIDTH:
        cut = line.rfind(" ", indent + 8, CODE_WIDTH)
        cut = CODE_WIDTH if cut == -1 else cut
        out.append(line[:cut].rstrip())
        line = " " * (indent + 4) + line[cut:].lstrip()
    return out + [line]


def convert_bt2(lines, part, used):
    """Chuyển thân một Part của BTL2; used gom tên ảnh đã gặp để chép sang Pics/."""
    out, i, h2, h3 = [], 0, 0, 0
    seen = {"Table": 0, "Listing": 0, "Figure": 0}

    def number(kind, num):
        seen[kind] += 1
        assert num == f"{part}.{seen[kind]}", f"{kind} {num}: mong đợi {part}.{seen[kind]}"
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        m = HEAD_RE.match(line)
        if m:
            if m.group(1) == "##":
                h2, h3, cmd, want = h2 + 1, 0, "subsection", f"{part}.{h2 + 1}"
            else:
                h3, cmd, want = h3 + 1, "subsubsection", f"{part}.{h2}.{h3 + 1}"
            assert m.group(2) == want, f"mục {m.group(2)}: mong đợi {want}"
            out += [f"\\{cmd}{{{inline2(m.group(3))}}}", ""]
            i += 1
            continue
        m = CAP_RE.match(line)
        if m:
            number(m.group(1), m.group(2))
            if m.group(1) == "Listing":
                # Ngắt trang có điều kiện bằng lệnh TeX gốc (không cần gói needspace): còn chưa tới
                # khoảng sáu dòng ở cuối trang thì chú thích và mã sang trang sau, tránh chú thích
                # treo cuối trang với một dòng mã.
                out += [r"\par\vskip 0pt plus 6\baselineskip\penalty-200\vskip 0pt plus -6\baselineskip"]
            out += [r"\par\medskip\noindent\textbf{%s %s:} %s\par\nobreak\smallskip" % (
                m.group(1), m.group(2), inline2(m.group(3))), ""]
            i += 1
            continue
        if line.startswith("|"):
            block = []
            while i < len(lines) and lines[i].startswith("|"):
                block.append(lines[i])
                i += 1
            head = [c.strip() for c in block[0].strip("|").split("|")]
            rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in block[2:]]
            widths, size = auto_widths(head, rows)
            out += [table(block, None, fmt=inline2, widths=widths, size=size), ""]
            continue
        if line.startswith("```"):
            code, i = [], i + 1
            while not lines[i].startswith("```"):
                code += wrap_code(lines[i])
                i += 1
            assert not any("\\end{verbatim}" in c for c in code)
            # @beginparpenalty=10000: không cho ngắt trang giữa chú thích Listing và dòng mã đầu tiên.
            # Cỡ 8 pt đặt cứng: 96 ký tự máy chữ rộng 408 pt, vừa dòng 418 pt, không phụ thuộc cỡ chữ của lớp.
            out += [r"{\makeatletter\@beginparpenalty=10000 \makeatother\fontsize{8}{9.5}\selectfont",
                    r"\begin{verbatim}"]
            out += code + [r"\end{verbatim}}", r"\par\medskip", ""]
            i += 1
            continue
        m = IMG_RE.match(line)
        if m:
            number("Figure", m.group(1))
            assert (HINH / m.group(3)).is_file(), m.group(3)
            used.append(m.group(3))
            out += [r"\par\medskip\noindent\begin{minipage}{\linewidth}\centering",
                    r"\includegraphics[width=0.9\linewidth,height=0.9\textheight,keepaspectratio]{Pics/" + m.group(3) + "}",
                    r"\par\smallskip Figure %s: %s" % (m.group(1), inline2(m.group(2))),  # nhãn chữ thường như chú thích hình của BTL1
                    r"\end{minipage}\par\medskip", ""]
            i += 1
            continue
        assert not line.startswith(("#", "!", "-", "*")), line
        out += [inline2(line), ""]
        i += 1
    return "\n".join(out).rstrip() + "\n"


def part_bt2(md_name, part):
    """Một Part của BTL2: tiêu đề không đánh số, dòng mục lục, rồi đặt số mục như Part 3."""
    lines = (BTL2 / md_name).read_text(encoding="utf-8").splitlines()
    m = re.match(r"^# Part %d: (.*)$" % part, lines[0])
    assert m, lines[0]
    title, used = f"Part {part}. {m.group(1)}", []
    head = (r"\section*{%s}" "\n" r"\phantomsection\addcontentsline{toc}{section}{%s}" "\n"
            r"\setcounter{section}{%d}\setcounter{subsection}{0}" "\n\n") % (esc(title), esc(title), part)
    src = HEADER.replace("btl1/report/{src}", "btl2/docs/bao-cao/{src}")
    return src.format(title=title, src=md_name) + head + convert_bt2(lines[1:], part, used), used


def intro_bt2(md_name="0-introduction.md"):
    """Introduction của bản PDF BTL2 đứng riêng: mục không đánh số nhưng có trong mục lục, như Introduction của
    BTL1. Chỉ tools/dung_pdf_btl2.py gọi hàm này và ghi kết quả vào thư mục dựng tạm; main() không ghi nó vào
    btl1/report/overleaf/, vì BTL/introduction.tex ở đó là Introduction của BTL1 mà Overleaf đang nạp."""
    lines = (BTL2 / md_name).read_text(encoding="utf-8").splitlines()
    assert lines[0] == "# Introduction", lines[0]
    out, i = [], 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        m = re.match(r"^(#|##) (.*)$", line)
        if m:
            out += ["\\%s*{%s}" % ("section" if m.group(1) == "#" else "subsection", inline2(m.group(2))), ""]
            i += 1
            continue
        if line.startswith("|"):
            block = []
            while i < len(lines) and lines[i].startswith("|"):
                block.append(lines[i])
                i += 1
            head = [c.strip() for c in block[0].strip("|").split("|")]
            rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in block[2:]]
            widths, size = auto_widths(head, rows)
            out += [table(block, None, fmt=inline2, widths=widths, size=size), ""]
            continue
        assert not line.startswith(("#", "```", "![")), line
        out += [inline2(line), ""]
        i += 1
    src = HEADER.replace("btl1/report/{src}", "btl2/docs/bao-cao/{src}")
    return src.format(title="Introduction (BTL2)", src=md_name) + unnumbered_toc("\n".join(out).rstrip() + "\n")


# Chỗ chờ cho phần của các bạn khác: tạo file có đúng tên này trên Overleaf là phần đó hiện đúng chỗ,
# không phải sửa file sinh tự động này.
HOOK_13 = r"\IfFileExists{BTL/semantic-constraints.tex}{\input{BTL/semantic-constraints}}{}"
HOOK_P3 = r"\IfFileExists{BTL/part3-mapping.tex}{\clearpage\input{BTL/part3-mapping}}{}"
HOOK_INTRO = r"\IfFileExists{BTL/introduction.tex}{\input{BTL/introduction}\clearpage}{}"
HOOK_P4 = r"\IfFileExists{BTL/part4-physical-design.tex}{\clearpage\input{BTL/part4-physical-design}}{}"
HOOK_P5 = r"\IfFileExists{BTL/part5-application.tex}{\clearpage\input{BTL/part5-application}}{}"
OUT_P4 = "BTL/part4-physical-design.tex"  # đúng tên mà HOOK_P4 chờ
OUT_P5 = "BTL/part5-application.tex"  # đúng tên mà HOOK_P5 chờ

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
    shutil.copy2(EERD_SRC, OUT / "Pics" / EERD_OUT)
    refs = (REPORT / "references.md").read_text(encoding="utf-8")
    intro = next(l for l in refs.splitlines() if l.startswith("All online sources"))
    items = re.findall(r"^\\\[(\d+)\\\] (.*)$", refs, re.M)
    assert [int(n) for n, _ in items] == list(range(1, len(items) + 1))
    # thebibliography mở bằng \section* nên không tự vào mục lục; Part 3 kết thúc bằng \clearpage nên mốc này nằm đầu trang References.
    bib = [r"\phantomsection\addcontentsline{toc}{section}{References}",
           r"\begin{thebibliography}{99}", ""]
    bib += [f"\\bibitem{{ref{n}}} " + inline(entry, figs) for n, entry in items]
    bib.append(r"\end{thebibliography}")
    # Câu ngày truy cập và bản lưu đặt sau danh mục: chữ đứng trước \bibitem đầu tiên làm LaTeX báo lỗi missing \item.
    bib.append(r"{\small\noindent " + inline(intro, figs) + r"\par}")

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
            + "\n" + rule + "% Part 4 (BTL2, từ btl2/docs/bao-cao/4-physical-design.md)\n" + rule + HOOK_P4 + "\n"
            + "\n" + rule + "% Part 5 (BTL2, từ btl2/docs/bao-cao/5-application.md)\n" + rule + HOOK_P5 + "\n"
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
    shutil.copy2(SCHEMA_SRC, OUT / "Pics" / SCHEMA_OUT)
    (OUT / OUT_P3).write_text(part3(figs), encoding="utf-8")
    shots = []
    for out_name, md_name, part in ((OUT_P4, "4-physical-design.md", 4), (OUT_P5, "5-application.md", 5)):
        tex, used = part_bt2(md_name, part)
        (OUT / out_name).write_text(tex, encoding="utf-8")
        shots += used
    for name in dict.fromkeys(shots):
        shutil.copy2(HINH / name, OUT / "Pics" / name)
    keep = {f[4:] + ".png" for f in figs} | {EERD_OUT, SCHEMA_OUT} | set(shots)
    for old in (OUT / "Pics").iterdir():
        if old.name not in keep:
            old.unlink()
    for old in (OUT / "BTL").glob("*.tex"):
        if old.name not in {Path(p).name for p in (OUT_FILE, OUT_13, OUT_INTRO, OUT_P3, OUT_P4, OUT_P5)}:
            old.unlink()
    print(f"Đã xuất {OUT_FILE}, {OUT_13}, {OUT_INTRO}, {OUT_P3}, {OUT_P4}, {OUT_P5}, {len(figs)} ảnh của 1.1,"
          f" {len(set(shots))} ảnh của BTL2, {EERD_OUT} và {SCHEMA_OUT} vào {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
