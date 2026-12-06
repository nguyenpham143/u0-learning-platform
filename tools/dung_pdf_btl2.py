"""Dựng bản PDF cục bộ của báo cáo BTL2 (Part 4 và Part 5), không cần Overleaf.

Chạy từ gốc repo:  python3 tools/dung_pdf_btl2.py
Các bước: gọi xuat_latex.py để sinh BTL/part4-physical-design.tex, BTL/part5-application.tex và ảnh trong
btl1/report/overleaf/, chép sang một thư mục dựng tạm cùng một main.tex tự chứa (bìa, mục lục, Introduction, hai Part), chạy
pdflatex ba lần, rồi chép kết quả ra outputs/bao-cao-btl2/group5-btl2-report.pdf (outputs/ nằm trong .gitignore).
main.tex ở đây chỉ để xem và nộp bản độc lập: nó không phải main.tex của dự án Overleaf BTL1, nên số mục vẫn
bắt đầu từ 4 để khớp với báo cáo ghép. Từ 5/12/2026 khung này dựng theo mẫu là bản PDF BTL1 đã nộp
(CO2014_Assignment1_CC06_Group5.pdf): bìa có logo, đầu trang và chân trang, phông vntex cỡ 10, khổ chữ đo từ
bản đó; logo trích từ chính bản đó nằm ở btl2/docs/bao-cao/hcmut.jpg. Cần pdflatex (TeX Live hoặc MacTeX) trong PATH.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import xuat_latex  # cùng thư mục tools/, dùng intro_bt2 để dựng Introduction

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "btl1/report/overleaf"
DEST = ROOT / "outputs/bao-cao-btl2/group5-btl2-report.pdf"
LOGO = ROOT / "btl2/docs/bao-cao/hcmut.jpg"
# Bản chép mang tên theo kiểu file BTL1 đã nộp (CO2014_Assignment1_CC06_Group5.pdf), để nộp.
NAMED = DEST.with_name("CO2014_Assignment2_CC06_Group5.pdf")

MAIN = r"""\documentclass[a4paper]{article}
% Khổ trang đo từ bản PDF BTL1 đã nộp (đơn vị bp của PDF): lề trái, bề rộng và chiều cao phần chữ.
\usepackage[a4paper,left=89.3bp,textwidth=416.7bp,top=128.96bp,textheight=589.25bp,
            headheight=40pt,headsep=25pt,footskip=30pt]{geometry}
\usepackage{fancyhdr,indentfirst}
% T5 với Computer Modern cho đúng phông vntex của mẫu; không nạp gói vietnam vì nó đổi Contents thành Mục lục.
\usepackage[utf8]{inputenc}
\usepackage[T5]{fontenc}
\usepackage{lastpage}
\usepackage{graphicx,caption,array,colortbl,xcolor}
\usepackage{upquote}
\usepackage{hyperref}
\hypersetup{colorlinks=true,urlcolor=blue,linkcolor=black,citecolor=black}
\pagestyle{fancy}
\fancyhead{}
% Đầu trang tự đặt lại cỡ chữ, tabcolsep và arraystretch: trang ngắt giữa một bảng của thân bài (nhóm đang
% dùng \small, tabcolsep 4pt, arraystretch 1.2) thì đầu trang vẫn đứng đúng chỗ như mọi trang khác.
\fancyhead[L]{\normalfont\normalsize\setlength{\tabcolsep}{6pt}\renewcommand{\arraystretch}{1}%
 \begin{tabular}{rl}
    \begin{picture}(25,15)(0,0)
    \put(0,-8){\includegraphics[width=8mm, height=8mm]{hcmut.jpg}}
   \end{picture}&
	\begin{tabular}{l}
		\ttfamily Ho Chi Minh City University of Technology\\
		\ttfamily Faculty of Computer Science and Engineering
	\end{tabular}
 \end{tabular}
}
\fancyfoot{}
\fancyfoot[L]{\normalfont\scriptsize \ttfamily Database Systems (CO2014), Semester 1, Academic Year 2026-2027}
\fancyfoot[R]{\normalfont\scriptsize \ttfamily Page {\thepage}/\pageref{LastPage}\mbox{ }}
\renewcommand{\headrulewidth}{0.3pt}
\renewcommand{\footrulewidth}{0.3pt}
\begin{document}
\begin{titlepage}
\centering
{\fontsize{14.4}{15.65}\selectfont Vietnam National University, Ho Chi Minh City\mbox{ }\\
University of Technology\\
Faculty of Computer Science and Engineering\mbox{ }\par}
\vspace{49.55pt}
\includegraphics[width=4cm]{hcmut.jpg}\par
\vspace{54.08pt}
{\Large\bfseries Database Systems (CO2014)\mbox{ }\par}
\vspace{-5.43pt}
\rule{218.9bp}{0.4pt}\par
\vspace{-1.24pt}
{\huge\bfseries ASSIGNMENT 2\par}
\vspace{0.49pt}
\rule{218.9bp}{0.4pt}\par
\vspace{49.52pt}
\hspace*{8.59pt}\begin{tabular}{rl}
\textbf{Instructor:} & Dương Huỳnh Anh Đức\\[2.85pt]
\textbf{Class:} & CC06\\[2.85pt]
\textbf{Group:} & Group 5\\
\textbf{Students:} & Phạm Vũ Khôi Nguyên - 2412372\\
& Nguyễn Đình Đăng Khoa - 2411630\\
& Kiều Gia Bảo - 2410236\\
& Lê Bảo Huy - 2452385\\
& Nguyễn Hồng Huy Hoàng - 2452357\\
\end{tabular}\par
\vspace{50.3pt}
{\footnotesize Ho Chi Minh City, December 2026\par}
\end{titlepage}
\thispagestyle{empty}
\tableofcontents
\clearpage
\input{BTL/introduction-btl2}
\clearpage
\input{BTL/part4-physical-design}
\clearpage
\input{BTL/part5-application}
\end{document}
"""


def main():
    subprocess.run([sys.executable, str(ROOT / "tools/xuat_latex.py")], check=True, stdout=subprocess.DEVNULL)
    with tempfile.TemporaryDirectory() as tmp:
        build = Path(tmp)
        (build / "BTL").mkdir()
        (build / "Pics").mkdir()
        parts = ("part4-physical-design.tex", "part5-application.tex")
        for name in parts:
            shutil.copy2(SRC / "BTL" / name, build / "BTL" / name)
        # Introduction lấy thẳng từ btl2/docs/bao-cao/0-introduction.md, chỉ ghi vào thư mục dựng tạm.
        (build / "BTL" / "introduction-btl2.tex").write_text(xuat_latex.intro_bt2(), encoding="utf-8")
        text = "".join((build / "BTL" / n).read_text(encoding="utf-8") for n in parts)
        for pic in (SRC / "Pics").glob("B*.png"):  # ảnh kết quả chạy của BTL2 có tên dạng Bnn-m-*.png
            if f"Pics/{pic.name}" in text:
                shutil.copy2(pic, build / "Pics" / pic.name)
        shutil.copy2(LOGO, build / LOGO.name)
        (build / "main.tex").write_text(MAIN, encoding="utf-8")
        for _ in range(3):
            run = subprocess.run(["pdflatex", "-interaction=nonstopmode", "-halt-on-error", "main.tex"],
                                 cwd=build, capture_output=True, text=True)
            if run.returncode:
                sys.exit("pdflatex lỗi:\n" + run.stdout[-1500:])
        log = (build / "main.log").read_text(encoding="utf-8", errors="replace")
        DEST.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(build / "main.pdf", DEST)
        shutil.copy2(DEST, NAMED)
    print(f"Đã dựng {DEST.relative_to(ROOT)}: {log.count('Overfull')} Overfull, "
          f"{log.count('LaTeX Warning: Reference')} tham chiếu thiếu")


if __name__ == "__main__":
    main()
