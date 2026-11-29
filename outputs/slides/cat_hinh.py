"""Cắt hình EERD và lược đồ thành các vùng phóng to cho slide thuyết trình BTL1.

Chạy từ thư mục gốc: python3 outputs/slides/cat_hinh.py
Đầu ra nằm ở outputs/slides/img/, rồi tải lên artifact slide làm asset.
Tọa độ cắt tính theo điểm (pt) của hai file PDF xuất từ draw.io.
"""
import shutil
from pathlib import Path

import fitz

GOC = Path(__file__).resolve().parents[2]
RA = GOC / "outputs/slides/img"

# Bốn cụm của EERD, theo thứ tự 1.2.2 trình bày
VUNG_EERD = {
    "eerd-accounts": (0, 48, 672, 624),
    "eerd-catalogue": (720, 0, 1704, 552),
    "eerd-quizzes": (1236, 324, 2228, 948),
    "eerd-learning": (96, 708, 1344, 1356),
    "eerd-progress": (1100, 700, 2228, 1356),
}

# Các dải bảng của lược đồ, khớp BANDS trong tools/ve_luoc_do.py
DAI_LUOC_DO = {
    "schema-accounts": (0, 252),
    "schema-course": (258, 666),
    "schema-learning": (672, 1188),
    "schema-quiz": (1188, None),
}

ANH_UDEMY = ["udemy-home", "udemy-course-content", "udemy-help-quiz", "udemy-help-review-process"]


def main():
    RA.mkdir(parents=True, exist_ok=True)

    eerd = fitz.open(GOC / "docs/eerd/export/eerd-u0.pdf")[0]
    eerd.get_pixmap(matrix=fitz.Matrix(1.6, 1.6)).save(RA / "eerd-full.png")
    for ten, vung in VUNG_EERD.items():
        eerd.get_pixmap(matrix=fitz.Matrix(2.6, 2.6), clip=fitz.Rect(*vung)).save(RA / f"{ten}.png")

    ld = fitz.open(GOC / "docs/mapping/export/schema-u0.pdf")[0]
    rong, cao = ld.rect.width, ld.rect.height
    for ten, (tren, duoi) in DAI_LUOC_DO.items():
        vung = fitz.Rect(0, tren, rong, duoi or cao)
        ld.get_pixmap(matrix=fitz.Matrix(3, 3), clip=vung).save(RA / f"{ten}.png")
    # Hai nửa đặt cạnh nhau để cả lược đồ vừa một slide ngang
    giua = cao / 2
    ld.get_pixmap(matrix=fitz.Matrix(2.4, 2.4), clip=fitz.Rect(0, 0, rong, giua + 4)).save(RA / "schema-top.png")
    ld.get_pixmap(matrix=fitz.Matrix(2.4, 2.4), clip=fitz.Rect(0, giua - 4, rong, cao)).save(RA / "schema-bottom.png")

    for ten in ANH_UDEMY:
        shutil.copy(GOC / f"docs/report/overleaf/Pics/{ten}.png", RA / f"{ten}.png")


if __name__ == "__main__":
    main()
