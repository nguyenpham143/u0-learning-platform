#!/usr/bin/env python3
"""Sinh hình lược đồ quan hệ docs/mapping/schema-u0.drawio từ docs/mapping/schema-check.sql.

Cách chạy:
    python3 tools/ve_luoc_do.py

Nguồn duy nhất là file SQL: script cho SQLite dựng lược đồ rồi đọc lại tên bảng, cột,
khóa chính và khóa ngoại, nên hình không thể lệch lược đồ. Kiểu vẽ theo
~/Downloads/lab3-relational.drawio: tên bảng in đậm, mỗi bảng một hàng ô, khóa chính
gạch chân, mũi tên đi từ khóa ngoại về khóa chính mà nó trỏ tới. Khóa ngoại nhiều cột có
ngoặc vuông dưới các cột nguồn và ngoặc trên các cột đích, mỗi khóa ngoại đúng một mũi tên.

Bảng xếp thành các dải từ trên xuống theo thứ tự bảng được trỏ tới đứng trước, nên mọi
mũi tên đi lên. Mũi tên đi dọc trong hai kênh hai bên lề: ra khỏi ô theo chiều dọc, chạy
ngang ở khoảng trống dưới hàng nguồn, đi dọc trong kênh, chạy ngang ở khoảng trống trên
hàng đích rồi cắm vào ô. Script thử đổi kênh từng mũi tên để số chỗ cắt nhau ít nhất,
rồi in ra số chỗ cắt còn lại.

Không sửa tay file .drawio: chạy lại script sẽ ghi đè. Muốn đổi bố cục thì sửa BANDS.
"""
import html
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SQL = ROOT / "docs/mapping/schema-check.sql"
OUT = ROOT / "docs/mapping/schema-u0.drawio"

# Mỗi dải là một hàng ngang gồm một hoặc vài bảng. Thứ tự: tài khoản, danh mục và khóa học,
# nội dung khóa (MODULE, LESSON), học tập và tương tác, cuối cùng là quiz. Đặt cụm học tập
# trước cụm quiz cho 16 chỗ cắt thay vì 20 khi giữ đúng thứ tự cụm của EERD (đã thử năm cách xếp).
BANDS = [
    ["USER_ACCOUNT"],
    ["LEARNER", "INSTRUCTOR", "ADMINISTRATOR"],
    ["INSTRUCTOR_APPLICATION"],
    ["CATEGORY", "TOPIC"],
    ["COURSE"],
    ["COURSE_LEARNING_OUTCOME", "COURSE_REQUIREMENT"],
    ["TAGGED_WITH", "TEACHES"],
    ["PUBLICATION_REVIEW"],
    ["MODULE"],
    ["LESSON"],
    ["ENROLLMENT"],
    ["COURSE_REVIEW"],
    ["LESSON_PROGRESS"],
    ["COURSE_QUESTION"],
    ["QUESTION_REPLY"],
    ["QUIZ"],
    ["QUIZ_QUESTION"],
    ["ANSWER_OPTION"],
    ["QUIZ_ATTEMPT"],
    ["SELECTS"],
]

# Kích thước lấy theo lab3-relational.drawio: ô cao 26, rộng 7.2 điểm mỗi ký tự cộng 18, tối thiểu 52.
CELL_H, LABEL_H, MIN_W, CHAR_W, PAD_W = 26, 18, 52, 7.2, 18
TABLE_GAP = 36     # khoảng cách giữa hai bảng cùng dải
LEVEL = 8          # khoảng cách giữa hai đoạn ngang cùng khoảng trống
BRACKET = 7        # chiều cao ngoặc của khóa nhiều cột
LANE = 8           # khoảng cách giữa hai làn dọc trong kênh
BAND_GAP = 10      # khoảng trống thêm giữa hai dải
CLEAR = 8          # khoảng cách từ mép ngoặc tới đoạn ngang gần nhất, để ngoặc không trông như vẽ đôi
MARGIN = 20

STYLE_LABEL = ("text;html=1;strokeColor=none;fillColor=none;align=left;verticalAlign=middle;whiteSpace=nowrap;"
               "fontFamily=Helvetica;fontSize=12;fontColor=#000000;fontStyle=1;")
STYLE_CELL = ("rounded=0;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;fontFamily=Helvetica;"
              "fontSize=12;fontColor=#000000;")
STYLE_BRACKET_SRC = "shape=partialRectangle;html=1;top=0;fillColor=none;strokeColor=#000000;"
STYLE_BRACKET_DST = "shape=partialRectangle;html=1;bottom=0;fillColor=none;strokeColor=#000000;"
STYLE_EDGE = ("endArrow=block;endFill=1;endSize=6;html=1;rounded=0;edgeStyle=none;strokeColor=#000000;"
              "strokeWidth=1;")


def load_schema(sql_path=SQL):
    conn = sqlite3.connect(":memory:")
    conn.executescript(sql_path.read_text(encoding="utf-8"))
    order = [r[0] for r in conn.execute("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY rowid")]
    tables, fks = {}, []
    for t in order:
        info = conn.execute(f"PRAGMA table_info({t})").fetchall()
        tables[t] = {"cols": [r[1] for r in info], "pk": [r[1] for r in sorted((r for r in info if r[5]), key=lambda r: r[5])]}
        groups = {}
        for r in conn.execute(f"PRAGMA foreign_key_list({t})").fetchall():
            groups.setdefault(r[0], []).append(r)
        for gid in sorted(groups, reverse=True):
            rows = sorted(groups[gid], key=lambda r: r[1])
            fks.append({"table": t, "cols": [r[3] for r in rows], "ref": rows[0][2], "ref_cols": [r[4] for r in rows]})
    return tables, fks


def cell_width(text):
    return max(MIN_W, round(CHAR_W * len(text) + PAD_W, 1))


class Layout:
    def __init__(self, tables, fks, bands=BANDS):
        self.tables, self.fks, self.bands = tables, fks, bands
        placed = [t for b in bands for t in b]
        if sorted(placed) != sorted(tables):
            missing = set(tables) - set(placed)
            extra = set(placed) - set(tables)
            raise SystemExit(f"BANDS lệch lược đồ. Thiếu: {sorted(missing)}. Thừa: {sorted(extra)}")
        self.band_of = {t: i for i, b in enumerate(bands) for t in b}
        for f in fks:
            if self.band_of[f["ref"]] > self.band_of[f["table"]]:
                raise SystemExit(f"{f['table']} nằm trên bảng {f['ref']} mà nó trỏ tới; đổi thứ tự BANDS")

    def cells(self, x0):
        """Vị trí ngang của từng ô: (bảng, cột) tới (x trái, rộng)."""
        out, right = {}, x0
        for band in self.bands:
            x = x0
            for t in band:
                for c in self.tables[t]["cols"]:
                    w = cell_width(c)
                    out[(t, c)] = (x, w)
                    x += w
                x += TABLE_GAP
            right = max(right, x - TABLE_GAP)
        return out, right

    def span(self, t, cols):
        xs = [self.cx[(t, c)] for c in cols]
        return min(x for x, _ in xs), max(x + w for x, w in xs)

    def solve(self, restarts=60, seed=5):
        """Chọn kênh cho từng mũi tên để số chỗ cắt nhau ít nhất.

        Leo đồi bằng cách đổi kênh từng mũi tên, khởi đầu từ "tất cả bên trái" rồi từ nhiều
        cách chia ngẫu nhiên (hạt giống cố định nên chạy lại ra cùng một hình).
        """
        import random
        rng = random.Random(seed)
        n = len(self.fks)
        starts = [{i: "L" for i in range(n)}] + [{i: rng.choice("LR") for i in range(n)} for _ in range(restarts)]
        best = None
        for side in starts:
            cur = self.route(side)
            improved = True
            while improved:
                improved = False
                for i in range(n):
                    trial = dict(side)
                    trial[i] = "R" if side[i] == "L" else "L"
                    r = self.route(trial)
                    if r["cost"] < cur["cost"]:
                        side, cur, improved = trial, r, True
            if best is None or cur["cost"] < best["cost"]:
                best = cur
        # Pha hai: đổi kênh từng cặp mũi tên, thoát được những chỗ đổi một mũi tên không thoát nổi.
        side, cur = dict(best["side"]), best
        improved = True
        while improved:
            improved = False
            for i in range(n):
                for j in range(i + 1, n):
                    trial = dict(side)
                    trial[i] = "R" if side[i] == "L" else "L"
                    trial[j] = "R" if side[j] == "L" else "L"
                    r = self.route(trial)
                    if r["cost"] < cur["cost"]:
                        side, cur, improved = trial, r, True
        best = cur
        self.result = self.route(best["side"])
        return self.result

    def route(self, side):
        n = len(self.fks)
        # Vị trí ngang tạm để biết thứ tự ô; kênh trái tính lại sau khi biết số làn.
        self.cx, right0 = self.cells(0)
        src_x, dst_x = {}, {}
        for i, f in enumerate(self.fks):
            a, b = self.span(f["table"], f["cols"])
            src_x[i] = (a + b) / 2
        # Nhiều mũi tên vào cùng một ô hay một ngoặc thì rải đều trên bề ngang đích.
        targets = {}
        for i, f in enumerate(self.fks):
            targets.setdefault((f["ref"], tuple(f["ref_cols"])), []).append(i)
        for key, ids in targets.items():
            a, b = self.span(key[0], list(key[1]))
            inset = 6 if len(key[1]) > 1 else 0
            a, b = a + inset, b - inset
            # Kênh trái: mũi tên từ nguồn càng thấp thì cắm càng xa về bên phải, để nó vừa nằm làn
            # ngoài vừa chạy ngang ở mức cao hơn mà không cắt mũi tên kia. Kênh phải thì ngược lại.
            depth = lambda i: (self.band_of[self.fks[i]["table"]], src_x[i] if side[i] == "L" else -src_x[i])
            lefts = sorted((i for i in ids if side[i] == "L"), key=depth)
            rights = sorted((i for i in ids if side[i] == "R"), key=depth, reverse=True)
            ids = lefts + rights
            for k, i in enumerate(ids):
                dst_x[i] = a + (b - a) * (k + 1) / (len(ids) + 1)
        # Thứ tự đoạn ngang trong từng khoảng trống.
        out_level, in_level = {}, {}
        n_out, n_in = [0] * len(self.bands), [0] * len(self.bands)
        for bi in range(len(self.bands)):
            outs = [i for i in range(n) if self.band_of[self.fks[i]["table"]] == bi]
            left = sorted((i for i in outs if side[i] == "L"), key=lambda i: src_x[i])
            rightl = sorted((i for i in outs if side[i] == "R"), key=lambda i: -src_x[i])
            for k, i in enumerate(left + rightl):
                out_level[i] = k
            n_out[bi] = len(outs)
            ins = [i for i in range(n) if self.band_of[self.fks[i]["ref"]] == bi]
            left = sorted((i for i in ins if side[i] == "L"), key=lambda i: dst_x[i])
            rightl = sorted((i for i in ins if side[i] == "R"), key=lambda i: -dst_x[i])
            for k, i in enumerate(left + rightl):
                in_level[i] = k
            n_in[bi] = len(ins)
        # Tọa độ dọc của từng dải.
        y = MARGIN
        band_y = []
        for bi in range(len(self.bands)):
            label_y = y
            row_top = label_y + LABEL_H + BRACKET + CLEAR + 4 + max(0, n_in[bi] - 1) * LEVEL
            row_bottom = row_top + CELL_H
            band_y.append((label_y, row_top, row_bottom))
            y = row_bottom + BRACKET + CLEAR + max(0, n_out[bi] - 1) * LEVEL + 6 + BAND_GAP
        height = y + MARGIN
        y_out = {i: band_y[self.band_of[self.fks[i]["table"]]][2] + BRACKET + CLEAR + out_level[i] * LEVEL for i in range(n)}
        y_in = {i: band_y[self.band_of[self.fks[i]["ref"]]][1] - BRACKET - CLEAR - in_level[i] * LEVEL for i in range(n)}
        # Làn trong kênh: mũi tên ngắn nằm trong, mũi tên bao ngoài nằm ngoài, không chồng thì dùng chung làn.
        lane = {}
        for s in "LR":
            ids = sorted((i for i in range(n) if side[i] == s), key=lambda i: y_out[i] - y_in[i])
            for i in ids:
                over = [lane[j] for j in lane if side[j] == s and not (y_out[j] < y_in[i] or y_out[i] < y_in[j])]
                lane[i] = 1 + max(over) if over else 0
        n_left = 1 + max([lane[i] for i in range(n) if side[i] == "L"], default=-1)
        n_right = 1 + max([lane[i] for i in range(n) if side[i] == "R"], default=-1)
        x0 = MARGIN + n_left * LANE + 14
        self.cx, right = self.cells(x0)
        shift = x0
        paths = {}
        for i, f in enumerate(self.fks):
            bs = band_y[self.band_of[f["table"]]]
            bt = band_y[self.band_of[f["ref"]]]
            xs, xt = src_x[i] + shift, dst_x[i] + shift
            ys = bs[2] + (BRACKET if len(f["cols"]) > 1 else 0)
            yt = bt[1] - (BRACKET if len(f["ref_cols"]) > 1 else 0)
            xl = x0 - 14 - lane[i] * LANE if side[i] == "L" else right + 14 + lane[i] * LANE
            paths[i] = [(xs, ys), (xs, y_out[i]), (xl, y_out[i]), (xl, y_in[i]), (xt, y_in[i]), (xt, yt)]
        width = right + 14 + n_right * LANE + MARGIN
        crossings = count_crossings(paths)
        return {"cost": len(crossings) * 1000 + n_left + n_right, "crossings": crossings, "paths": paths,
                "band_y": band_y, "side": side, "width": width, "height": height, "lanes": (n_left, n_right)}


def segments(path):
    return [(path[k], path[k + 1]) for k in range(len(path) - 1)]


def count_crossings(paths):
    """Các cặp đoạn ngang và đoạn dọc của hai mũi tên khác nhau cắt nhau ở phần trong."""
    hs, vs = [], []
    for i, p in paths.items():
        for (x1, y1), (x2, y2) in segments(p):
            if y1 == y2 and x1 != x2:
                hs.append((i, y1, min(x1, x2), max(x1, x2)))
            elif x1 == x2 and y1 != y2:
                vs.append((i, x1, min(y1, y2), max(y1, y2)))
    out = []
    for i, y, xa, xb in hs:
        for j, x, ya, yb in vs:
            if i != j and xa < x < xb and ya < y < yb:
                out.append((i, j))
    return out


def build_xml(layout):
    r = layout.result
    cells = []
    for bi, band in enumerate(layout.bands):
        label_y, row_top, _ = r["band_y"][bi]
        for t in band:
            x, _ = layout.cx[(t, layout.tables[t]["cols"][0])]
            cells.append(vertex(f"l_{t}", html.escape(t), STYLE_LABEL, x, label_y, cell_width(t), LABEL_H))
            for c in layout.tables[t]["cols"]:
                cx, w = layout.cx[(t, c)]
                value = f"&lt;u&gt;{c}&lt;/u&gt;" if c in layout.tables[t]["pk"] else c
                cells.append(vertex(f"c_{t}_{c}", value, STYLE_CELL, cx, row_top, w, CELL_H))
    for i, f in enumerate(layout.fks):
        name = f"{f['table']}_{'_'.join(f['cols'])}"
        if len(f["cols"]) > 1:
            a, b = layout.span(f["table"], f["cols"])
            row_bottom = r["band_y"][layout.band_of[f["table"]]][2]
            cells.append(vertex(f"bs_{name}", "", STYLE_BRACKET_SRC, a + 6, row_bottom, b - a - 12, BRACKET))
        p = r["paths"][i]
        pts = "".join(f'<mxPoint x="{x:g}" y="{y:g}" />' for x, y in p[1:-1])
        cells.append(f'<mxCell id="fk_{name}" style="{STYLE_EDGE}" edge="1" parent="1">'
                     f'<mxGeometry relative="1" as="geometry"><mxPoint x="{p[0][0]:g}" y="{p[0][1]:g}" as="sourcePoint" />'
                     f'<mxPoint x="{p[-1][0]:g}" y="{p[-1][1]:g}" as="targetPoint" /><Array as="points">{pts}</Array>'
                     f'</mxGeometry></mxCell>')
    seen = set()
    for f in layout.fks:
        key = (f["ref"], tuple(f["ref_cols"]))
        if len(f["ref_cols"]) > 1 and key not in seen:
            seen.add(key)
            a, b = layout.span(f["ref"], f["ref_cols"])
            row_top = r["band_y"][layout.band_of[f["ref"]]][1]
            cells.append(vertex(f"bt_{f['ref']}_{'_'.join(f['ref_cols'])}", "", STYLE_BRACKET_DST, a + 6, row_top - BRACKET, b - a - 12, BRACKET))
    body = "\n        ".join(cells)
    return f'''<mxfile host="Electron" pages="1">
  <diagram id="schema" name="Relational schema">
    <mxGraphModel dx="1200" dy="800" grid="0" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="{r['width']:g}" pageHeight="{r['height']:g}" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        {body}
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
'''


def vertex(vid, value, style, x, y, w, h):
    return (f'<mxCell id="{vid}" value="{value}" style="{style}" vertex="1" parent="1">'
            f'<mxGeometry x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" as="geometry" /></mxCell>')


def main():
    tables, fks = load_schema()
    layout = Layout(tables, fks)
    r = layout.solve()
    OUT.write_text(build_xml(layout), encoding="utf-8")
    left = sum(1 for s in r["side"].values() if s == "L")
    print(f"Đã ghi {OUT.relative_to(ROOT)}: {len(tables)} bảng, {len(fks)} mũi tên khóa ngoại "
          f"({left} kênh trái, {len(fks) - left} kênh phải, {r['lanes'][0]} + {r['lanes'][1]} làn), "
          f"khổ {r['width']:.0f} x {r['height']:.0f}")
    print(f"Chỗ hai mũi tên cắt nhau: {len(r['crossings'])}")
    for i, j in r["crossings"]:
        fi, fj = fks[i], fks[j]
        print(f"  {fi['table']}({', '.join(fi['cols'])}) cắt {fj['table']}({', '.join(fj['cols'])})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
