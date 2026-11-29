#!/usr/bin/env python3
"""Xuất hình lược đồ quan hệ btl1/mapping/schema-u0.drawio ra các file dùng trong báo cáo.

Cách chạy (sau python3 tools/ve_luoc_do.py):
    python3 tools/xuat_luoc_do.py

File ra trong btl1/mapping/export/ (chỉ chứa file sinh ra, không sửa tay):
    schema-u0.svg      hình vector, xuất thẳng từ draw.io
    schema-u0.pdf      hình vector, cắt sát nội dung
    schema-u0.png      ảnh 3x dựng lại từ bản PDF (draw.io xuất PNG khổ lớn bị cụt)
    schema-u0-a4.pdf   ba trang A4 dọc: trang 1 là cả lược đồ, trang 2 và 3 là nửa trên và
                       nửa dưới phóng to; đường cắt nằm ngay trên tên bảng của một dải, dải gần
                       giữa hình nhất có mặt ở cả hai nửa, và script dừng nếu có bảng nào bị tách
                       tên khỏi hàng ô
    schema-u0-part1.png, schema-u0-part2.png  ảnh của hai nửa

Dùng lại các hàm của tools/xuat_eerd.py. In ra cỡ chữ thực tế trên từng trang A4.
"""
import sys
from pathlib import Path

import fitz

from ve_luoc_do import load_schema
from xuat_eerd import drawio_export, fit

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "btl1/mapping/schema-u0.drawio"
OUT = ROOT / "btl1/mapping/export"
A4P = fitz.paper_rect("a4")


def split_tables(words, names, clips):
    """Những bảng có tên nằm ở một nửa mà hàng ô lại ở nửa kia, hoặc bị cắt ngang."""
    bad = []
    labels = [w for w in words if w[4] in names]
    for lab in labels:
        below = [w for w in words if w[4] not in names and w[1] > lab[3] and w[0] >= lab[0] - 1]
        row_y0 = min(w[1] for w in below)
        row = [w for w in below if w[1] < row_y0 + 4]
        row_y1 = max(w[3] for w in row)
        for c in clips:
            has_label = c.y0 <= lab[1] and lab[3] <= c.y1
            has_row = c.y0 <= row_y0 and row_y1 <= c.y1
            touches = c.y0 < row_y1 and lab[1] < c.y1
            if touches and not (has_label and has_row):
                bad.append(lab[4])
    return sorted(set(bad))


def cut_halves(page):
    """Nửa trên và nửa dưới của trang lược đồ. Chỉ cắt ngay trên tên bảng của một dải; dải gần giữa hình
    nhất nằm ở cả hai nửa. Dừng nếu đường cắt tách tên bảng khỏi hàng ô."""
    words, r = page.get_text("words"), page.rect
    names = set(load_schema()[0])
    tops = sorted({round(w[1] - 3, 1) for w in words if w[4] in names})
    m = min(range(1, len(tops) - 1), key=lambda k: abs(tops[k] - r.height / 2))
    halves = [fitz.Rect(0, 0, r.width, tops[m + 1]), fitz.Rect(0, tops[m], r.width, r.height)]
    bad = split_tables(words, names, halves)
    if bad:
        raise ValueError(f"đường cắt tách tên bảng khỏi hàng ô hoặc cắt ngang bảng: {', '.join(bad)}")
    return halves


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    drawio_export("svg", OUT / "schema-u0.svg", src=SRC)
    drawio_export("pdf", OUT / "schema-u0.pdf", "--crop", src=SRC)
    src = fitz.open(OUT / "schema-u0.pdf")
    page = src[0]
    page.get_pixmap(matrix=fitz.Matrix(3, 3)).save(OUT / "schema-u0.png")

    font = max(s["size"] for b in page.get_text("dict")["blocks"] for l in b.get("lines", []) for s in l["spans"])
    r = page.rect
    try:
        halves = cut_halves(page)
    except ValueError as e:
        print(f"LỖI: {e}")
        return 1

    out = fitz.open()
    print(f"Hình gốc {r.width:.0f} x {r.height:.0f} pt, chữ lớn nhất {font:.1f} pt")
    for i, clip in enumerate([r] + halves):
        target, k = fit(clip, A4P)
        out.new_page(width=A4P.width, height=A4P.height).show_pdf_page(target, src, 0, clip=clip)
        name = "cả lược đồ" if i == 0 else ("nửa trên" if i == 1 else "nửa dưới")
        print(f"Trang {i + 1} ({name}): thu còn {k:.2f}, chữ còn {font * k:.1f} pt")
        if i:
            page.get_pixmap(matrix=fitz.Matrix(3, 3), clip=clip).save(OUT / f"schema-u0-part{i}.png")
    out.save(OUT / "schema-u0-a4.pdf")
    print(f"Đã ghi các file schema-u0.* trong {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    sys.exit(main())
