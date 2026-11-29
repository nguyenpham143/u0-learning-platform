#!/usr/bin/env python3
"""Xuất trang EERD của btl1/eerd/eerd-u0.drawio ra các file dùng trong báo cáo.

Cách chạy (sau python3 tools/ve_eerd.py):
    python3 tools/xuat_eerd.py

File ra trong btl1/eerd/export/ (chỉ chứa file sinh ra, không sửa tay):
    eerd-u0.svg      hình vector, xuất thẳng từ draw.io
    eerd-u0.pdf      hình vector, cắt sát nội dung
    eerd-u0.png      ảnh 3x dựng lại từ bản PDF (draw.io xuất PNG khổ lớn bị cụt)
    eerd-u0-a4.pdf   năm trang A4 ngang: trang 1 là cả sơ đồ, trang 2 đến 5 là bốn
                     góc phóng to, đường cắt chọn ở chỗ ít chữ nhất và hai góc kề
                     nhau chồng lên nhau một dải để chữ nào cũng nằm trọn ở ít nhất một trang
    eerd-u0-part1.png đến part4.png  ảnh của bốn góc

In ra cỡ chữ thực tế trên từng trang A4 để đối chiếu với tiêu chí đọc được ở zoom 100%.
"""
import subprocess
import sys
from pathlib import Path

import fitz

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "btl1/eerd/eerd-u0.drawio"
OUT = ROOT / "btl1/eerd/export"
DRAWIO = "/Applications/draw.io.app/Contents/MacOS/draw.io"
A4 = fitz.paper_rect("a4-l")
MARGIN = 28
OVERLAP = 40  # mỗi góc lấn sang góc kề khoảng chừng này điểm, tối đa gấp đôi


def drawio_export(fmt, out, *extra, src=SRC):
    subprocess.run([DRAWIO, "-x", "-f", fmt, "-p", "1", *extra, "-o", str(out), str(src)],
                   check=True, capture_output=True)


def best_cut(words, lo, hi, axis):
    """Vị trí cắt trong [lo, hi] mà ít từ bị cắt ngang nhất, hòa thì lấy chỗ gần giữa."""
    mid = (lo + hi) / 2
    a, b = (0, 2) if axis == "x" else (1, 3)
    return min(range(int(lo), int(hi)),
               key=lambda c: (sum(w[a] < c < w[b] for w in words), abs(c - mid)))


def fit(rect, paper=A4):
    box = fitz.Rect(MARGIN, MARGIN, paper.width - MARGIN, paper.height - MARGIN)
    k = min(box.width / rect.width, box.height / rect.height)
    w, h = rect.width * k, rect.height * k
    x0, y0 = box.x0 + (box.width - w) / 2, box.y0 + (box.height - h) / 2
    return fitz.Rect(x0, y0, x0 + w, y0 + h), k


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    drawio_export("svg", OUT / "eerd-u0.svg")
    drawio_export("pdf", OUT / "eerd-u0.pdf", "--crop")
    src = fitz.open(OUT / "eerd-u0.pdf")
    page = src[0]
    page.get_pixmap(matrix=fitz.Matrix(3, 3)).save(OUT / "eerd-u0.png")

    font = max(s["size"] for b in page.get_text("dict")["blocks"] for l in b.get("lines", []) for s in l["spans"])
    words = page.get_text("words")
    r = page.rect
    cx = best_cut(words, r.width * 0.47, r.width * 0.53, "x")
    cy = best_cut(words, r.height * 0.45, r.height * 0.55, "y")
    # Mép của từng góc cũng đặt ở chỗ ít chữ nhất trong dải chồng lấn, để không chữ nào bị cắt đôi.
    x1, x0 = best_cut(words, cx + 15, cx + OVERLAP * 2, "x"), best_cut(words, cx - OVERLAP * 2, cx - 15, "x")
    y1, y0 = best_cut(words, cy + 15, cy + OVERLAP * 2, "y"), best_cut(words, cy - OVERLAP * 2, cy - 15, "y")
    tiles = [fitz.Rect(0, 0, x1, y1), fitz.Rect(x0, 0, r.width, y1),
             fitz.Rect(0, y0, x1, r.height), fitz.Rect(x0, y0, r.width, r.height)]

    out = fitz.open()
    print(f"Hình gốc {r.width:.0f} x {r.height:.0f} pt, chữ lớn nhất {font:.1f} pt")
    for i, clip in enumerate([r] + tiles):
        target, k = fit(clip)
        out.new_page(width=A4.width, height=A4.height).show_pdf_page(target, src, 0, clip=clip)
        name = "cả sơ đồ" if i == 0 else f"góc {i}"
        print(f"Trang {i + 1} ({name}): thu còn {k:.2f}, chữ còn {font * k:.1f} pt")
        if i:
            page.get_pixmap(matrix=fitz.Matrix(3, 3), clip=clip).save(OUT / f"eerd-u0-part{i}.png")
    out.save(OUT / "eerd-u0-a4.pdf")
    print(f"Đã ghi các file eerd-u0.* trong {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    sys.exit(main())
