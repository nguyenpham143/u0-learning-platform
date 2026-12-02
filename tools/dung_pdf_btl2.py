"""Dựng bản PDF cục bộ của báo cáo BTL2 (Part 4 và Part 5), không cần Overleaf.

Chạy từ gốc repo:  python3 tools/dung_pdf_btl2.py
Các bước: gọi xuat_latex.py để sinh BTL/part4-physical-design.tex, BTL/part5-application.tex và ảnh trong
btl1/report/overleaf/, chép sang một thư mục dựng tạm cùng một main.tex tự chứa (bìa, mục lục, hai Part), chạy
pdflatex ba lần, rồi chép kết quả ra outputs/bao-cao-btl2/group5-btl2-report.pdf (outputs/ nằm trong .gitignore).
main.tex ở đây chỉ để xem và nộp bản độc lập: nó không phải main.tex của dự án Overleaf BTL1, nên số mục vẫn
bắt đầu từ 4 để khớp với báo cáo ghép. Cần pdflatex (TeX Live hoặc MacTeX) trong PATH.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "btl1/report/overleaf"
DEST = ROOT / "outputs/bao-cao-btl2/group5-btl2-report.pdf"

MAIN = r"""\documentclass[12pt,a4paper]{article}
\usepackage[utf8]{inputenc}
\usepackage[T5]{fontenc}
\usepackage{lmodern}
\usepackage[a4paper,margin=1in]{geometry}
\usepackage{graphicx,caption,array,colortbl,xcolor}
\usepackage{upquote}
\usepackage[hidelinks]{hyperref}
\begin{document}
\begin{titlepage}
\centering
{\large VIETNAM NATIONAL UNIVERSITY, HO CHI MINH CITY\\HO CHI MINH CITY UNIVERSITY OF TECHNOLOGY\\
FACULTY OF COMPUTER SCIENCE AND ENGINEERING\par}
\vspace{2cm}
{\Large Database Systems (CO2014)\par}
\vspace{1cm}
{\Huge\bfseries Assignment 2\par}
\vspace{0.6cm}
{\Large Physical Design and Application of a\\Free Online Learning Platform\par}
\vspace{1.5cm}
\begin{tabular}{ll}
Lecturer & Duong Huynh Anh Duc\\
Class and group & CC06, Group 5\\
\end{tabular}
\vspace{1cm}

\begin{tabular}{|l|l|}
\hline
\textbf{Student ID} & \textbf{Full name}\\
\hline
2412372 & Phạm Vũ Khôi Nguyên\\
2411630 & Nguyễn Đình Đăng Khoa\\
2410236 & Kiều Gia Bảo\\
2452385 & Lê Bảo Huy\\
2452357 & Nguyễn Hồng Huy Hoàng\\
\hline
\end{tabular}
\vfill
Ho Chi Minh City, December 2026
\end{titlepage}
\tableofcontents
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
        text = "".join((build / "BTL" / n).read_text(encoding="utf-8") for n in parts)
        for pic in (SRC / "Pics").glob("B*.png"):  # ảnh kết quả chạy của BTL2 có tên dạng Bnn-m-*.png
            if f"Pics/{pic.name}" in text:
                shutil.copy2(pic, build / "Pics" / pic.name)
        (build / "main.tex").write_text(MAIN, encoding="utf-8")
        for _ in range(3):
            run = subprocess.run(["pdflatex", "-interaction=nonstopmode", "-halt-on-error", "main.tex"],
                                 cwd=build, capture_output=True, text=True)
            if run.returncode:
                sys.exit("pdflatex lỗi:\n" + run.stdout[-1500:])
        log = (build / "main.log").read_text(encoding="utf-8", errors="replace")
        DEST.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(build / "main.pdf", DEST)
    print(f"Đã dựng {DEST.relative_to(ROOT)}: {log.count('Overfull')} Overfull, "
          f"{log.count('LaTeX Warning: Reference')} tham chiếu thiếu")


if __name__ == "__main__":
    main()
