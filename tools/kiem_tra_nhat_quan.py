#!/usr/bin/env python3
"""Kiểm tra nhất quán cho BTL1 CSDL (Online Learning Platform, thiết kế U0).

Cách chạy:
    python3 tools/kiem_tra_nhat_quan.py tu-dien
    python3 tools/kiem_tra_nhat_quan.py eerd [file.drawio]
    python3 tools/kiem_tra_nhat_quan.py van-ban [file.md]

Chế độ tu-dien soát docs/design/data-dictionary.md: đối chiếu với bảng thực thể
và bảng quan hệ trong docs/design/thiet-ke-U0.md, rồi kiểm tra quy ước đặt tên
và các con số mà EERD bắt buộc phải có.

Chế độ eerd đọc trang EERD của docs/eerd/eerd-u0.drawio (XML không nén) và so
từng phần tử trên hình với từ điển: tên thực thể và loại, tên quan hệ, quan hệ
định danh, tỉ số, ràng buộc tham gia, tên vai trò, chuyên biệt hóa, tên và loại
của từng thuộc tính cùng thực thể chủ của nó. Sau đó đếm các ký hiệu bắt buộc và
soát hình học: không hình nào đè lên nhau, không nét nào cắt nét khác.

Chế độ van-ban soát một file văn bản của báo cáo (mặc định docs/report/1-2-proposed-system.md).
Về tên: mọi tên viết hoa nối gạch dưới phải là thực thể hoặc quan hệ trong từ điển,
mọi tên PascalCase phải là thuộc tính hoặc tên vai trò. Về độ phủ (chỉ trong mục
1.2.2): mọi thực thể, mọi quan hệ đều được nhắc, và mỗi thuộc tính xuất hiện trong
ít nhất một đoạn có nhắc tới thực thể hay quan hệ chủ của nó. Về hình thức: không
dòng nào bắt đầu bằng ký hiệu danh sách, không bảng, không em dash hay en dash,
không dòng nhãn kiểu "Key and attributes:". Từ có dấu gạch nối chỉ được liệt kê
để người viết tự xem lại.

Chế độ rang-buoc soát mục 1.3 (mặc định docs/report/1-3-semantic-constraints-group.md,
bản 25 ràng buộc đã nộp). Trước hết chạy mọi phép soát của chế độ van-ban trên file đó.
Sau đó: mỗi ràng buộc là một đoạn mở đầu bằng phần in đậm, dạng "**1. Tiêu đề:**"
(mã R01) hoặc dạng cũ "**C01.**"; mã đi liền từ R01 (hoặc C01) và khớp đúng bảng ở
mục 9 của từ điển, tối thiểu 10 mã; đoạn nào cũng có chữ "must" hoặc "may"; không
đoạn nào gọi tên thuộc tính dẫn xuất; mỗi thuộc tính được nhắc phải thuộc một thực
thể hay quan hệ cũng được nhắc trong đoạn đó; tên trong đoạn (không tính tiêu đề in
đậm) khớp đúng cột Elements của mục 9; cột Enforcement không được trống. Với bản dạng
"**1. Tiêu đề:**" đã nộp, văn bản không sửa được nữa nên lỗi thuộc tính không đúng
chủ chỉ là cảnh báo; các phép soát đồng bộ với từ điển vẫn là lỗi.

Chế độ luoc-do soát kết quả ánh xạ (T5). Nó tự suy ra lược đồ mong đợi từ từ điển
theo chín bước của slide 3A (thực thể mạnh, thực thể yếu, 1:1, 1:N, N:M, đa trị,
chuyên biệt hóa 8A, không lưu thuộc tính dẫn xuất), rồi so với lược đồ thật mà
SQLite dựng từ docs/mapping/schema-check.sql: tên bảng, cột, kiểu, NOT NULL, khóa
chính, khóa ngoại, UNIQUE và CHECK tập giá trị. Sau đó nạp docs/mapping/sample-data.sql
khi khóa ngoại đang bật: phần đầu phải chèn được, mỗi câu sau dòng đánh dấu phải bị
từ chối. Nếu đã có hình docs/mapping/schema-u0.drawio thì so hình với lược đồ; nếu đã có
docs/mapping/mapping.md thì soát tên, hình thức và bảng đếm bảng (từng dòng nguồn và
dòng Total) và bảng cột được NULL; từ 16/10 Part 3 không còn mục Step hay bảng truy vết.

Mọi chế độ thoát với mã 1 nếu có lỗi.
"""
import html
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DICT_PATH = ROOT / "docs/design/data-dictionary.md"
U0_PATH = ROOT / "docs/design/thiet-ke-U0.md"
EERD_PATH = ROOT / "docs/eerd/eerd-u0.drawio"

# Con số lấy từ thiet-ke-U0.md, bản nhóm đã duyệt.
EXPECTED = {
    "Thực thể": 19,
    "Thực thể mạnh": 12,
    "Lớp con": 3,
    "Thực thể yếu": 4,
    "Quan hệ": 25,
    "Quan hệ 1:N": 20,
    "Quan hệ N:M": 4,
    "Quan hệ 1:1": 1,
    "Quan hệ định danh": 4,
    "Quan hệ đệ quy": 1,
    "Thuộc tính đa trị": 2,
    "Thuộc tính dẫn xuất": 5,
    "Thuộc tính phức hợp": 1,
}

ENTITY_NAME = re.compile(r"^[A-Z][A-Z0-9]*(_[A-Z0-9]+)*$")
ATTR_NAME = re.compile(r"^[A-Z][A-Za-z0-9]*$")


def read_tables(path):
    """Trả về các bảng markdown của file, mỗi bảng là (tiêu đề gần nhất, header, các dòng)."""
    lines = path.read_text(encoding="utf-8").splitlines()
    tables, heading, i = [], "", 0
    while i < len(lines):
        line = lines[i].strip()
        if line.startswith("#"):
            heading = line.lstrip("#").strip()
        if line.startswith("|") and i + 1 < len(lines) and re.match(r"^\|\s*:?-{3,}", lines[i + 1].strip()):
            header = split_row(line)
            rows, i = [], i + 2
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append(split_row(lines[i]))
                i += 1
            tables.append((heading, header, rows))
            continue
        i += 1
    return tables


def split_row(line):
    return [c.strip() for c in line.strip().strip("|").split("|")]


def strip_md(text):
    return text.replace("**", "").replace("`", "").strip()


def split_top(text):
    """Tách theo dấu phẩy nằm ngoài ngoặc nhọn và ngoặc tròn."""
    parts, depth, cur = [], 0, ""
    for ch in text:
        if ch in "{(":
            depth += 1
        elif ch in "})":
            depth -= 1
        if ch == "," and depth == 0:
            parts.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        parts.append(cur.strip())
    return parts


def bare(name):
    """Bỏ phần chú thích vai trò, ví dụ 'CATEGORY (ParentCategory)' thành 'CATEGORY'."""
    return re.sub(r"\s*\(.*\)$", "", strip_md(name)).strip()


# Đọc thiết kế U0

U0_KIND = {"khóa": "key", "khóa thứ hai": "secondary key", "khóa riêng phần": "partial key",
           "đa trị": "multivalued", "dẫn xuất": "derived"}


def load_u0():
    entities, rels = {}, {}
    for heading, header, rows in read_tables(U0_PATH):
        if heading.startswith("Thực thể") and header[:3] == ["Thực thể", "Loại", "Thuộc tính"]:
            for name, kind, attrs in rows:
                ent = {"type": None, "owner": None, "attrs": {}}
                if kind.startswith("Yếu"):
                    ent["type"] = "Weak"
                    ent["owner"] = kind.split("chủ là")[-1].strip()
                elif kind.startswith("Lớp con"):
                    ent["type"] = "Subclass"
                else:
                    ent["type"] = "Strong"
                for item in split_top(attrs):
                    m = re.match(r"^(\w+)\s*\{(.*)\}$", item)
                    if m:
                        ent["attrs"][m.group(1)] = "composite"
                        for comp in split_top(m.group(2)):
                            ent["attrs"][comp] = "component"
                        continue
                    m = re.match(r"^(\w+)(?:\s*\((.*)\))?$", item)
                    note = (m.group(2) or "").strip()
                    ent["attrs"][m.group(1)] = U0_KIND.get(note, "simple")
                entities[name] = ent
        if heading.startswith("Mối quan hệ") and header[1] == "Quan hệ":
            for row in rows:
                num, name, ends, ratio, note = row[:5]
                if not num.isdigit() or num == "0":
                    continue
                m = re.search(r"Thuộc tính ([A-Za-z, ]+?)(?:\.|$)", note)
                rels[name] = {
                    "ends": [e.strip() for e in ends.split(",")],
                    "ratio": ratio,
                    "identifying": "Định danh" in note,
                    "attrs": sorted(a.strip() for a in m.group(1).split(",")) if m else [],
                    "total": re.findall(r"([A-Z_]+) toàn phần", note),
                }
    return entities, rels


# Đọc từ điển dữ liệu

def load_dict():
    entities, attrs, rels, values, spec = {}, {}, {}, [], []
    for heading, header, rows in read_tables(DICT_PATH):
        if header[:2] == ["#", "Entity"]:
            for row in rows:
                cells = dict(zip(header, row))
                type_cell = cells["Type"]
                etype = "Weak" if type_cell.startswith("Weak") else "Subclass" if type_cell.startswith("Subclass") else "Strong"
                entities[strip_md(cells["Entity"])] = {"type": etype, "owner": bare(cells["Owner"]) if cells["Owner"] else None,
                                                       "superclass": "superclass" in type_cell}
        elif header and header[0] == "Attribute" and "Kind" in header:
            owner = heading.split()[0]
            for row in rows:
                cells = dict(zip(header, row))
                attrs.setdefault(owner, {})[strip_md(cells["Attribute"])] = cells
        elif header[:2] == ["#", "Relationship"]:
            for row in rows:
                cells = dict(zip(header, row))
                rels[strip_md(cells["Relationship"])] = cells
        elif header and header[0] == "Attribute" and "Values" in header:
            values = [dict(zip(header, r)) for r in rows]
        elif header and header[0] == "Superclass":
            spec = [dict(zip(header, r)) for r in rows]
    return entities, attrs, rels, values, spec


def kind_of(cells):
    k = cells["Kind"].lower()
    for key in ("partial key", "secondary key", "key", "multivalued", "derived", "composite", "component"):
        if k.startswith(key):
            return key
    return "simple"


def check_dictionary():
    errors = []
    if not DICT_PATH.exists():
        print(f"LỖI: chưa có {DICT_PATH.relative_to(ROOT)}")
        return 1
    u0_ent, u0_rel = load_u0()
    d_ent, d_attr, d_rel, d_values, d_spec = load_dict()

    # 1. Thực thể khớp U0
    for name in sorted(set(u0_ent) | set(d_ent)):
        if name not in d_ent:
            errors.append(f"Thực thể {name} có trong U0 nhưng thiếu trong từ điển")
        elif name not in u0_ent:
            errors.append(f"Thực thể {name} có trong từ điển nhưng không có trong U0")
        else:
            if u0_ent[name]["type"] != d_ent[name]["type"]:
                errors.append(f"{name}: loại {d_ent[name]['type']} khác U0 ({u0_ent[name]['type']})")
            if u0_ent[name]["owner"] != d_ent[name]["owner"]:
                errors.append(f"{name}: chủ {d_ent[name]['owner']} khác U0 ({u0_ent[name]['owner']})")

    # 2. Thuộc tính khớp U0, cả tên lẫn loại
    for name, ent in u0_ent.items():
        have = d_attr.get(name, {})
        for a, k in ent["attrs"].items():
            if a not in have:
                errors.append(f"{name}.{a} có trong U0 nhưng thiếu trong từ điển")
                continue
            dk = kind_of(have[a])
            if k != "simple" and dk != k:
                errors.append(f"{name}.{a}: loại '{dk}' khác U0 ('{k}')")
            # U0 chỉ ghi chú khóa ở vài thực thể, nên thuộc tính đơn trị trong U0 được phép là khóa.
            if k == "simple" and dk not in ("simple", "key"):
                errors.append(f"{name}.{a}: U0 ghi là đơn trị nhưng từ điển ghi '{dk}'")
        for a in have:
            if a not in ent["attrs"]:
                errors.append(f"{name}.{a} có trong từ điển nhưng không có trong U0")

    # 3. Quan hệ khớp U0
    for name in sorted(set(u0_rel) | set(d_rel)):
        if name not in d_rel:
            errors.append(f"Quan hệ {name} có trong U0 nhưng thiếu trong từ điển")
            continue
        if name not in u0_rel:
            errors.append(f"Quan hệ {name} có trong từ điển nhưng không có trong U0")
            continue
        r, u = d_rel[name], u0_rel[name]
        ends = [bare(r["Side A"]), bare(r["Side B"])]
        if ends != u["ends"]:
            errors.append(f"{name}: hai đầu {ends} khác U0 {u['ends']}")
        if r["Ratio"] != u["ratio"]:
            errors.append(f"{name}: tỉ số {r['Ratio']} khác U0 ({u['ratio']})")
        if (r["Identifying"].lower() == "yes") != u["identifying"]:
            errors.append(f"{name}: cột Identifying không khớp U0")
        attrs = sorted(a.strip() for a in r["Attributes"].split(",") if a.strip())
        if attrs != u["attrs"]:
            errors.append(f"{name}: thuộc tính {attrs} khác U0 {u['attrs']}")
        for ent in u["total"]:
            side = "Participation A" if ends[0] == ent else "Participation B"
            if r[side].lower() != "total":
                errors.append(f"{name}: U0 ghi {ent} toàn phần nhưng từ điển ghi '{r[side]}'")
        for attr in attrs:
            if attr not in d_attr.get(name, {}):
                errors.append(f"{name}.{attr}: thiếu dòng mô tả trong bảng thuộc tính của quan hệ")

    # 4. Ràng buộc nội bộ của từ điển
    for name, r in d_rel.items():
        if not ENTITY_NAME.match(name):
            errors.append(f"Tên quan hệ {name} sai quy ước")
        for side in ("Participation A", "Participation B"):
            if r[side].lower() not in ("total", "partial"):
                errors.append(f"{name}: {side} phải là total hoặc partial, đang là '{r[side]}'")
        a, b = bare(r["Side A"]), bare(r["Side B"])
        for e in (a, b):
            if e not in d_ent:
                errors.append(f"{name}: đầu {e} không phải thực thể trong từ điển")
        if a == b and not (re.search(r"\(\w+\)", r["Side A"]) and re.search(r"\(\w+\)", r["Side B"])):
            errors.append(f"{name}: quan hệ đệ quy phải ghi tên vai trò ở cả hai đầu")
        if not r["Mapping"]:
            errors.append(f"{name}: chưa ghi cách ánh xạ")
    for name, e in d_ent.items():
        if not ENTITY_NAME.match(name):
            errors.append(f"Tên thực thể {name} sai quy ước")
        if name not in d_attr:
            errors.append(f"{name}: chưa có bảng thuộc tính")
        else:
            kinds = [kind_of(c) for c in d_attr[name].values()]
            want = {"Strong": ("key", 1), "Weak": ("partial key", 1), "Subclass": ("key", 0)}[e["type"]]
            if kinds.count(want[0]) != want[1]:
                errors.append(f"{name}: phải có đúng {want[1]} thuộc tính loại '{want[0]}'")
        if e["type"] == "Weak":
            ident = [n for n, r in d_rel.items() if r["Identifying"].lower() == "yes"
                     and bare(r["Side A"]) == e["owner"] and bare(r["Side B"]) == name]
            if not ident:
                errors.append(f"{name}: thực thể yếu chưa có quan hệ định danh từ {e['owner']}")
            elif d_rel[ident[0]]["Participation B"].lower() != "total":
                errors.append(f"{name}: thực thể yếu phải tham gia toàn phần trong {ident[0]}")
    for owner, table in d_attr.items():
        for a, cells in table.items():
            if not ATTR_NAME.match(a):
                errors.append(f"{owner}.{a}: tên thuộc tính sai quy ước")
            for col in ("Domain", "SQL type", "Null"):
                if not cells.get(col):
                    errors.append(f"{owner}.{a}: cột {col} còn trống")
    for row in d_values:
        owner, _, attr = row["Attribute"].partition(".")
        if attr not in d_attr.get(owner, {}):
            errors.append(f"Tập giá trị cho {row['Attribute']} nhưng thuộc tính này không có")
    if len(d_spec) != 1:
        errors.append("Phải có đúng một dòng chuyên biệt hóa trong bảng Superclass")

    # 5. Đếm thành phần
    all_kinds = [kind_of(c) for t in d_attr.values() for c in t.values()]
    got = {
        "Thực thể": len(d_ent),
        "Thực thể mạnh": sum(e["type"] == "Strong" for e in d_ent.values()),
        "Lớp con": sum(e["type"] == "Subclass" for e in d_ent.values()),
        "Thực thể yếu": sum(e["type"] == "Weak" for e in d_ent.values()),
        "Quan hệ": len(d_rel),
        "Quan hệ 1:N": sum(r["Ratio"] == "1:N" for r in d_rel.values()),
        "Quan hệ N:M": sum(r["Ratio"] == "N:M" for r in d_rel.values()),
        "Quan hệ 1:1": sum(r["Ratio"] == "1:1" for r in d_rel.values()),
        "Quan hệ định danh": sum(r["Identifying"].lower() == "yes" for r in d_rel.values()),
        "Quan hệ đệ quy": sum(bare(r["Side A"]) == bare(r["Side B"]) for r in d_rel.values()),
        "Thuộc tính đa trị": all_kinds.count("multivalued"),
        "Thuộc tính dẫn xuất": all_kinds.count("derived"),
        "Thuộc tính phức hợp": all_kinds.count("composite"),
    }
    print(f"{'Chỉ số':<22}{'Mong đợi':>9}{'Từ điển':>9}")
    for k, v in EXPECTED.items():
        mark = "" if got[k] == v else "  <-- lệch"
        print(f"{k:<22}{v:>9}{got[k]:>9}{mark}")
        if got[k] != v:
            errors.append(f"{k}: mong đợi {v}, từ điển có {got[k]}")
    print(f"{'Tổng số thuộc tính':<22}{'':>9}{len(all_kinds):>9}")

    print()
    if errors:
        print(f"{len(errors)} LỖI:")
        for e in errors:
            print("  " + e)
        return 1
    print("SẠCH: từ điển khớp U0 và đủ thành phần bắt buộc.")
    return 0


# Đọc EERD từ file .drawio

def style_map(style):
    out = {}
    for part in (style or "").split(";"):
        if part:
            k, _, v = part.partition("=")
            out[k] = v if _ else True
    return out


def plain_text(value):
    return re.sub(r"<[^>]+>", "", html.unescape(value or "")).strip()


def load_eerd(path, page_name="EERD"):
    """Đọc một trang của file .drawio thành các hình, cạnh và nhãn đã phân loại."""
    tree = ET.parse(path)
    page = next((d for d in tree.getroot().iter("diagram") if d.get("name") == page_name), None)
    if page is None:
        sys.exit(f"LỖI: {path.name} không có trang {page_name}")
    cells = {c.get("id"): c for c in page.iter("mxCell")}
    vertices, edges, labels = {}, {}, []
    for cid, c in cells.items():
        st = style_map(c.get("style"))
        if c.get("edge") == "1":
            edges[cid] = {"source": c.get("source"), "target": c.get("target"), "style": st}
        elif c.get("vertex") == "1":
            g = c.find("mxGeometry")
            if c.get("parent") in cells and cells[c.get("parent")].get("edge") == "1":
                off = g.find("mxPoint")
                labels.append({"id": cid, "edge": c.get("parent"), "text": plain_text(c.get("value")),
                               "x": float(g.get("x", 0)), "dx": float(off.get("x", 0)) if off is not None else 0,
                               "dy": float(off.get("y", 0)) if off is not None else 0})
                continue
            if st.get("shape") == "requiredInterface":
                continue
            raw = c.get("value") or ""
            if "rhombus" in st:
                kind = "identifying" if st.get("double") == "1" else "relationship"
            elif "ellipse" in st:
                kind = "circle" if st.get("fontStyle") == "1" else "attribute"
            else:
                kind = "weak" if st.get("double") == "1" else "entity"
            w, h = float(g.get("width")), float(g.get("height"))
            vertices[cid] = {"kind": kind, "name": plain_text(raw), "raw": html.unescape(raw), "style": st,
                             "cx": float(g.get("x", 0)) + w / 2, "cy": float(g.get("y", 0)) + h / 2, "w": w, "h": h}
    return vertices, edges, labels


def attr_kind_on_figure(v):
    st = v["style"]
    if "underline dashed" in v["raw"]:
        return "partial key"
    if st.get("fontStyle") == "4":
        return "key"
    if st.get("shape") == "doubleEllipse":
        return "multivalued"
    if st.get("dashed") == "1":
        return "derived"
    return "simple"


def eerd_scene(vertices, edges, labels):
    """Dựng lại hình học của trang từ file để soát chồng lấn, theo cách draw.io nối cạnh thẳng."""
    from hinh_hoc import Scene, Shape, box, point_on_polyline
    scene = Scene()
    for cid, v in vertices.items():
        kind = {"identifying": "rhombus", "relationship": "rhombus", "circle": "ellipse",
                "attribute": "ellipse"}.get(v["kind"], "rect")
        scene.add_shape(Shape(cid, kind, v["cx"], v["cy"], v["w"], v["h"]))
    ends = {}
    for cid, e in edges.items():
        st = e["style"]
        a, b = scene.shapes[e["source"]], scene.shapes[e["target"]]
        p1 = a.anchor(float(st["exitX"]), float(st["exitY"])) if "exitX" in st else None
        p2 = b.anchor(float(st["entryX"]), float(st["entryY"])) if "entryX" in st else None
        ends[cid] = scene.add_segment(cid, e["source"], e["target"], p1, p2)
    for lab in labels:
        x, y = point_on_polyline(ends[lab["edge"]], (lab["x"] + 1) / 2)
        w = 7.5 * len(lab["text"]) + 4 if len(lab["text"]) == 1 else 6.8 * len(lab["text"]) + 4
        scene.add_label(lab["id"], box(lab["id"], x + lab["dx"], y + lab["dy"], w, 16), lab["edge"])
    return scene


def check_eerd(path=EERD_PATH):
    errors = []
    if not path.exists():
        print(f"LỖI: chưa có {path}")
        return 1
    d_ent, d_attr, d_rel, _, d_spec = load_dict()
    vertices, edges, labels = load_eerd(path)
    by_kind = {}
    for cid, v in vertices.items():
        by_kind.setdefault(v["kind"], {})[v["name"]] = cid

    def neighbours(cid):
        out = []
        for eid_, e in edges.items():
            if e["source"] == cid:
                out.append((eid_, e["target"]))
            elif e["target"] == cid:
                out.append((eid_, e["source"]))
        return out

    # 1. Thực thể
    fig_ent = {**by_kind.get("entity", {}), **by_kind.get("weak", {})}
    for name in sorted(set(d_ent) - set(fig_ent)):
        errors.append(f"Thực thể {name} có trong từ điển nhưng thiếu trên hình")
    for name in sorted(set(fig_ent) - set(d_ent)):
        errors.append(f"Thực thể {name} có trên hình nhưng không có trong từ điển")
    for name in set(d_ent) & set(fig_ent):
        weak = vertices[fig_ent[name]]["kind"] == "weak"
        if weak != (d_ent[name]["type"] == "Weak"):
            errors.append(f"{name}: hình {'là' if weak else 'không là'} thực thể yếu, từ điển ghi {d_ent[name]['type']}")

    # 2. Quan hệ, tỉ số, tham gia, vai trò
    fig_rel = {**by_kind.get("relationship", {}), **by_kind.get("identifying", {})}
    for name in sorted(set(d_rel) - set(fig_rel)):
        errors.append(f"Quan hệ {name} có trong từ điển nhưng thiếu trên hình")
    for name in sorted(set(fig_rel) - set(d_rel)):
        errors.append(f"Quan hệ {name} có trên hình nhưng không có trong từ điển")
    ratio_text = {"1:N": ("1", "N"), "N:M": ("M", "N"), "1:1": ("1", "1")}
    for name in sorted(set(d_rel) & set(fig_rel)):
        r, rid = d_rel[name], fig_rel[name]
        if (vertices[rid]["kind"] == "identifying") != (r["Identifying"].lower() == "yes"):
            errors.append(f"{name}: hình thoi đôi không khớp cột Identifying")
        links = [(e, o) for e, o in neighbours(rid) if vertices[o]["kind"] in ("entity", "weak")]
        a, b = bare(r["Side A"]), bare(r["Side B"])
        want = [(a, r["Participation A"], ratio_text[r["Ratio"]][0], r["Side A"]),
                (b, r["Participation B"], ratio_text[r["Ratio"]][1], r["Side B"])]
        if len(links) != 2:
            errors.append(f"{name}: hình thoi nối với {len(links)} thực thể, phải là 2")
            continue
        # Quan hệ đệ quy: hai cạnh cùng tới một thực thể, phân biệt bằng tên vai trò.
        for (e, o), (ent, part, ratio, side) in zip(sorted(links, key=lambda l: l[0]), want):
            if vertices[o]["name"] != ent:
                ent_match = [(e2, o2) for e2, o2 in links if vertices[o2]["name"] == ent]
                if not ent_match:
                    errors.append(f"{name}: không có cạnh tới {ent}")
                    continue
                e, o = ent_match[0]
            total = edges[e]["style"].get("shape") == "link"
            if total != (part.lower() == "total"):
                errors.append(f"{name}: phía {ent} trên hình là {'toàn phần' if total else 'bán phần'}, từ điển ghi {part}")
            texts = [l["text"] for l in labels if l["edge"] == e]
            if ratio not in texts:
                errors.append(f"{name}: phía {ent} thiếu nhãn tỉ số {ratio} (đang có {texts})")
            role = re.search(r"\((\w+)\)", side)
            if role and role.group(1) not in texts:
                errors.append(f"{name}: phía {ent} thiếu tên vai trò {role.group(1)}")

    # 3. Chuyên biệt hóa
    circles = by_kind.get("circle", {})
    spec = d_spec[0] if d_spec else None
    if spec and len(circles) != 1:
        errors.append(f"Phải có đúng một vòng tròn chuyên biệt hóa, hình có {len(circles)}")
    elif spec:
        letter, cid = next(iter(circles.items()))
        if letter != spec["Disjointness"].split("(")[1].rstrip(")"):
            errors.append(f"Vòng tròn chuyên biệt hóa ghi {letter}, từ điển ghi {spec['Disjointness']}")
        got = {vertices[o]["name"]: e for e, o in neighbours(cid)}
        subs = {x.strip() for x in spec["Subclasses"].split(",")}
        if set(got) != subs | {spec["Superclass"]}:
            errors.append(f"Vòng tròn chuyên biệt hóa nối {sorted(got)}, phải là {spec['Superclass']} và {sorted(subs)}")
        elif (edges[got[spec["Superclass"]]]["style"].get("shape") == "link") != (spec["Completeness"].lower() == "total"):
            errors.append("Cạnh từ lớp cha tới vòng tròn không khớp Completeness")

    # 4. Thuộc tính và chủ của chúng
    fig_attr = {}
    for cid, v in vertices.items():
        if v["kind"] != "attribute":
            continue
        owners = [o for _, o in neighbours(cid)]
        parent = [o for o in owners if vertices[o]["kind"] != "attribute"]
        if parent:
            owner, kind = vertices[parent[0]]["name"], attr_kind_on_figure(v)
            if any(vertices[o]["kind"] == "attribute" for o in owners):
                kind = "composite"
        else:
            comp_of = [o for o in owners if any(vertices[p]["kind"] != "attribute" for _, p in neighbours(o))]
            if not comp_of:
                errors.append(f"Thuộc tính {v['name']} không nối với thực thể hay quan hệ nào")
                continue
            whole = vertices[comp_of[0]]
            owner = vertices[[p for _, p in neighbours(comp_of[0]) if vertices[p]["kind"] != "attribute"][0]]["name"]
            kind = "component of " + whole["name"]
        if len(parent) > 1:
            errors.append(f"Thuộc tính {v['name']} nối với nhiều chủ")
        fig_attr.setdefault(owner, {})[v["name"]] = kind
    for owner in sorted(set(d_attr) | set(fig_attr)):
        want = {}
        for a, cells in d_attr.get(owner, {}).items():
            k = kind_of(cells)
            want[a] = {"secondary key": "key"}.get(k, k)
            if k == "component":
                want[a] = "component of " + cells["Kind"].split(" of ")[-1].strip()
        have = fig_attr.get(owner, {})
        for a in sorted(set(want) - set(have)):
            errors.append(f"{owner}.{a} có trong từ điển nhưng thiếu trên hình")
        for a in sorted(set(have) - set(want)):
            errors.append(f"{owner}.{a} có trên hình nhưng không có trong từ điển")
        for a in sorted(set(want) & set(have)):
            if want[a] != have[a]:
                errors.append(f"{owner}.{a}: trên hình là '{have[a]}', từ điển ghi '{want[a]}'")

    # 5. Đếm ký hiệu
    attrs = [v for v in vertices.values() if v["kind"] == "attribute"]
    got = {
        "Thực thể": len(fig_ent),
        "Thực thể yếu": len(by_kind.get("weak", {})),
        "Quan hệ": len(fig_rel),
        "Quan hệ định danh": len(by_kind.get("identifying", {})),
        "Thuộc tính đa trị": sum(a["style"].get("shape") == "doubleEllipse" for a in attrs),
        "Thuộc tính dẫn xuất": sum(a["style"].get("dashed") == "1" for a in attrs),
    }
    print(f"{'Ký hiệu trên hình':<22}{'Mong đợi':>9}{'Trên hình':>11}")
    for k, v in got.items():
        mark = "" if v == EXPECTED[k] else "  <-- lệch"
        print(f"{k:<22}{EXPECTED[k]:>9}{v:>11}{mark}")
        if v != EXPECTED[k]:
            errors.append(f"{k}: mong đợi {EXPECTED[k]}, trên hình có {v}")
    n_dict = sum(len(t) for t in d_attr.values())
    print(f"{'Thuộc tính':<22}{n_dict:>9}{len(attrs):>11}")
    if len(attrs) != n_dict:
        errors.append(f"Số ellipse thuộc tính ({len(attrs)}) khác số thuộc tính trong từ điển ({n_dict})")

    # 6. Hình học
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    problems = eerd_scene(vertices, edges, labels).problems()
    print(f"{'Chỗ chồng lấn, cắt nét':<22}{0:>9}{len(problems):>11}")
    errors += ["Hình học: " + p for p in problems]

    print()
    if errors:
        print(f"{len(errors)} LỖI:")
        for e in errors:
            print("  " + e)
        return 1
    print("SẠCH: trang EERD khớp từ điển, đủ ký hiệu bắt buộc, không hình nào đè nhau.")
    return 0


# Soát văn bản báo cáo

TEXT_PATH = ROOT / "docs/report/1-2-proposed-system.md"
ACRONYMS = {"SQL", "EERD", "URL", "ERD", "CHECK"}


def check_text(path=TEXT_PATH):
    errors = []
    if not path.exists():
        print(f"LỖI: chưa có {path}")
        return 1
    text = path.read_text(encoding="utf-8")
    d_ent, d_attr, d_rel, _, _ = load_dict()
    attr_names = {a for t in d_attr.values() for a in t}
    roles = {m.group(1) for r in d_rel.values() for side in ("Side A", "Side B")
             for m in [re.search(r"\((\w+)\)", r[side])] if m}

    # 1. Hình thức
    for i, line in enumerate(text.splitlines(), 1):
        t = line.strip()
        if re.match(r"^([-*+\u2022]|\d+[.)])\s", t):
            errors.append(f"Dòng {i}: bắt đầu bằng ký hiệu danh sách")
        if t.startswith("|") or re.search(r"[\u2500-\u257f]", t):
            errors.append(f"Dòng {i}: có bảng")
        if re.search(r"[\u2013\u2014]", t):
            errors.append(f"Dòng {i}: có em dash hoặc en dash")
        if t and not t.startswith("#") and (t.endswith(":") or re.match(r"^[A-Z][A-Za-z ]{0,40}:\s", t)):
            errors.append(f"Dòng {i}: là một dòng nhãn kết thúc bằng dấu hai chấm")
    hyphens = sorted(set(re.findall(r"\b[A-Za-z]+-[A-Za-z]+\b", text)))

    # 2. Tên
    for tok in sorted(set(re.findall(r"\b[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+\b|\b[A-Z]{3,}\b", text))):
        if tok not in d_ent and tok not in d_rel and tok not in ACRONYMS:
            errors.append(f"Tên lạ (không phải thực thể hay quan hệ): {tok}")
    for tok in sorted(set(re.findall(r"\b[A-Z][a-z0-9]+(?:[A-Z][a-z0-9]*)+\b", text))):
        if tok not in attr_names and tok not in roles:
            errors.append(f"Tên lạ (không phải thuộc tính hay vai trò): {tok}")

    # 3. Độ phủ trong mục 1.2.2
    sec = text.split("## 1.2.2", 1)[1] if "## 1.2.2" in text else ""
    if sec:
        paras = [p for p in re.split(r"\n\s*\n", sec) if p.strip()]
        has = lambda name, p: re.search(rf"\b{name}\b", p) is not None
        for name in list(d_ent) + list(d_rel):
            if not has(name, sec):
                errors.append(f"Mục 1.2.2 không nhắc tới {name}")
        for owner, table in d_attr.items():
            for a in table:
                if not any(has(owner, p) and has(a, p) for p in paras):
                    errors.append(f"{owner}.{a}: không đoạn nào của 1.2.2 nhắc tới cả {owner} lẫn {a}")
        words = len(re.findall(r"\w+", sec))
        print(f"Mục 1.2.2: {len(paras)} đoạn, {words} từ")
    else:
        print("Không có mục 1.2.2, bỏ qua phần độ phủ")

    if hyphens:
        print(f"Từ có dấu gạch nối, tự xem lại: {', '.join(hyphens)}")
    print()
    if errors:
        print(f"{len(errors)} LỖI:")
        for e in errors:
            print("  " + e)
        return 1
    print("SẠCH: tên khớp từ điển, đủ thực thể, quan hệ và thuộc tính, không bullet, bảng hay dash.")
    return 0


# Soát mục 1.3

CONSTRAINT_PATH = ROOT / "docs/report/1-3-semantic-constraints-group.md"
SUBCLASS_OF = {"LEARNER": "USER_ACCOUNT", "INSTRUCTOR": "USER_ACCOUNT", "ADMINISTRATOR": "USER_ACCOUNT"}


def load_constraint_table():
    for heading, header, rows in read_tables(DICT_PATH):
        if header[:2] == ["Code", "Candidate"]:
            return {r[0]: dict(zip(header, r)) for r in rows}
    return {}


def check_constraints(path=CONSTRAINT_PATH):
    if not path.exists():
        print(f"LỖI: chưa có {path}")
        return 1
    print("Phần soát chung của chế độ van-ban:")
    errors = ["Phần soát chung (van-ban) báo lỗi, xem ở trên"] if check_text(path) else []
    print()
    text = path.read_text(encoding="utf-8")
    d_ent, d_attr, d_rel, _, _ = load_dict()
    table = load_constraint_table()
    owners_of = {}
    for owner, attrs in d_attr.items():
        for a, cells in attrs.items():
            owners_of.setdefault(a, set()).add(owner)
    derived = {a for t in d_attr.values() for a, c in t.items() if kind_of(c) == "derived"}
    names = set(d_ent) | set(d_rel)

    # Bản đã nộp viết "**1. Tiêu đề:**", bản cũ viết "**C01.**". Phần in đậm không được soát.
    paras, warnings, frozen = {}, [], False
    for p in re.split(r"\n\s*\n", text):
        p = p.strip()
        m = re.match(r"^\*\*(C\d{2})\.\*\*\s", p)
        g = re.match(r"^\*\*(\d{1,2})\.\s[^*]*:\*\*\s", p)
        if g:
            frozen = True
            code, body = f"R{int(g.group(1)):02d}", p[g.end():]
        elif m:
            code, body = m.group(1), p[m.end():]
        else:
            continue
        if code in paras:
            errors.append(f"Mã {code} xuất hiện hai lần")
        paras[code] = body
    prefix = "R" if frozen else "C"
    codes = list(paras)
    expected = [f"{prefix}{i:02d}" for i in range(1, len(codes) + 1)]
    if codes != expected:
        errors.append(f"Mã không đi liền từ {prefix}01: {', '.join(codes)}")
    if len(codes) < 10:
        errors.append(f"Chỉ có {len(codes)} ràng buộc, đề cần tối thiểu 10")
    for c in sorted(set(codes) ^ set(table)):
        errors.append(f"{c}: có trong {'1.3' if c in paras else 'mục 9 của từ điển'} nhưng thiếu ở {'mục 9 của từ điển' if c in paras else '1.3'}")

    for code, para in paras.items():
        if not re.search(r"\b(must|may)\b", para):
            errors.append(f"{code}: không có chữ must hay may")
        found_names = {n for n in names if re.search(rf"(?<![A-Z_]){n}(?![A-Z_])", para)}
        found_attrs = {a for a in owners_of if re.search(rf"\b{a}\b", para)}
        for a in sorted(found_attrs & derived):
            errors.append(f"{code}: gọi tên thuộc tính dẫn xuất {a}")
        for a in sorted(found_attrs):
            ok = {o for o in owners_of[a] if o in found_names or any(SUBCLASS_OF.get(n) == o for n in found_names)}
            if not ok:
                (warnings if frozen else errors).append(
                    f"{code}: thuộc tính {a} không thuộc thực thể hay quan hệ nào được nhắc trong đoạn")
        row = table.get(code)
        if not row:
            continue
        if not row.get("Enforcement", "").strip():
            errors.append(f"{code}: cột Enforcement ở mục 9 còn trống")
        listed = [e.strip() for e in row["Elements"].split(",") if e.strip()]
        listed_pairs = [tuple(e.split(".")) for e in listed if "." in e]
        for e in listed:
            if "." in e:
                o, a = e.split(".")
                if o not in d_attr or a not in d_attr[o]:
                    errors.append(f"{code}: Elements ghi {e} nhưng từ điển không có thuộc tính này")
                elif a not in found_attrs:
                    errors.append(f"{code}: Elements ghi {e} nhưng đoạn văn không nhắc {a}")
            elif e not in names:
                errors.append(f"{code}: Elements ghi {e} nhưng đó không phải thực thể hay quan hệ")
            elif e not in found_names:
                errors.append(f"{code}: Elements ghi {e} nhưng đoạn văn không nhắc")
        for n in sorted(found_names - {e for e in listed if "." not in e} - {o for o, _ in listed_pairs}):
            errors.append(f"{code}: đoạn văn nhắc {n} nhưng Elements ở mục 9 không ghi")
        for a in sorted(found_attrs - {a for _, a in listed_pairs}):
            errors.append(f"{code}: đoạn văn nhắc thuộc tính {a} nhưng Elements ở mục 9 không ghi")

    print(f"Mục 1.3: {len(codes)} ràng buộc, mục 9 của từ điển: {len(table)} dòng")
    print()
    if warnings:
        print(f"{len(warnings)} CẢNH BÁO (văn bản đã nộp, không sửa được nữa):")
        for w in warnings:
            print("  " + w)
        print()
    if errors:
        print(f"{len(errors)} LỖI:")
        for e in errors:
            print("  " + e)
        return 1
    print("SẠCH: mã liền mạch và khớp từ điển, Elements khớp đoạn văn, Enforcement đủ, mỗi đoạn có must hoặc may, không dùng thuộc tính dẫn xuất.")
    return 0


# Soát ánh xạ sang lược đồ quan hệ (T5)

MAPPING_DIR = ROOT / "docs/mapping"
SCHEMA_SQL = MAPPING_DIR / "schema-check.sql"
SAMPLE_SQL = MAPPING_DIR / "sample-data.sql"
SCHEMA_DRAWIO = MAPPING_DIR / "schema-u0.drawio"
MAPPING_MD = MAPPING_DIR / "mapping.md"
BAD_MARKER = "-- CÁC CÂU DƯỚI ĐÂY PHẢI BỊ TỪ CHỐI"
STORED_KINDS = ("key", "secondary key", "partial key", "simple", "component")


def norm_type(t):
    return re.sub(r"\s+", "", t).upper()


def expected_schema():
    """Lược đồ mong đợi, suy từ từ điển theo các bước ánh xạ của slide 3A.

    Trả về (tables, fks, uniques, checks, sources). tables: tên bảng tới danh sách
    (cột, kiểu, not_null) và khóa chính; fks: tập (bảng, cột, bảng đích, cột đích);
    uniques: tập (bảng, cột); checks: tập (bảng, cột, tập giá trị); sources: tên bảng
    tới nguồn sinh ra nó.
    """
    d_ent, d_attr, d_rel, d_values, _ = load_dict()
    tables, fks, uniques, checks, sources = {}, set(), set(), set(), {}

    def own_columns(owner):
        cols = []
        for a, c in d_attr.get(owner, {}).items():
            if kind_of(c) in STORED_KINDS:
                cols.append((a, norm_type(c["SQL type"]), c["Null"].strip() == "No"))
                if kind_of(c) == "secondary key":
                    uniques.add((owner, (a,)))
        return cols

    def key_of(owner):
        return [a for a, c in d_attr[owner].items() if kind_of(c) == "key"]

    def type_of(table, col):
        return next(t for c, t, _ in tables[table]["cols"] if c == col)

    # Bước 1: thực thể mạnh. Thành phần của thuộc tính phức hợp thành cột riêng.
    for name, e in d_ent.items():
        if e["type"] == "Strong":
            tables[name] = {"cols": own_columns(name), "pk": tuple(key_of(name))}
            sources[name] = "strong"
    # Bước 8, phương án 8A: mỗi lớp con một bảng, khóa chính là khóa của lớp cha.
    for name, e in d_ent.items():
        if e["type"] == "Subclass":
            sup = "USER_ACCOUNT"
            k = key_of(sup)
            tables[name] = {"cols": [(c, norm_type(d_attr[sup][c]["SQL type"]), True) for c in k] + own_columns(name), "pk": tuple(k)}
            fks.add((name, tuple(k), sup, tuple(k)))
            sources[name] = "subclass"
    # Bước 2: thực thể yếu, theo thứ tự để chủ là thực thể yếu được xử lý trước.
    pending = [n for n, e in d_ent.items() if e["type"] == "Weak"]
    while pending:
        for name in list(pending):
            owner = d_ent[name]["owner"]
            if owner not in tables:
                continue
            opk = tables[owner]["pk"]
            ocols = [(c, type_of(owner, c), True) for c in opk]
            own = own_columns(name)
            partial = [a for a, c in d_attr[name].items() if kind_of(c) == "partial key"]
            tables[name] = {"cols": ocols + own, "pk": tuple(opk) + tuple(partial)}
            fks.add((name, tuple(opk), owner, tuple(opk)))
            sources[name] = "weak"
            pending.remove(name)
    # Bước 3 và 4: quan hệ 1:1 và 1:N không định danh thành khóa ngoại ở phía B.
    for rname, r in d_rel.items():
        if r["Ratio"] not in ("1:N", "1:1") or r["Identifying"] == "yes":
            continue
        m = re.match(r"^FK (?:\(([^)]*)\)|(\w+)) in (\w+)(?: references (\w+))?", r["Mapping"])
        if not m:
            raise ValueError(f"Không đọc được cột Mapping của {rname}: {r['Mapping']}")
        cols = [c.strip() for c in (m.group(1) or m.group(2)).split(",")]
        table, ref = m.group(3), m.group(4) or bare(r["Side A"])
        side_b = bare(r["Side B"])
        if ref != bare(r["Side A"]):
            raise ValueError(f"{rname}: khóa ngoại phải trỏ tới phía A ({bare(r['Side A'])}), cột Mapping ghi {ref}")
        if table != side_b:
            raise ValueError(f"{rname}: khóa ngoại phải nằm ở phía B ({side_b}), cột Mapping ghi {table}")
        ref_pk = tables[ref]["pk"]
        not_null = r["Participation B"] == "total"
        for c, rc in zip(cols, ref_pk):
            tables[table]["cols"].append((c, type_of(ref, rc), not_null))
        fks.add((table, tuple(cols), ref, tuple(ref_pk)))
        if r["Ratio"] == "1:1":
            uniques.add((table, tuple(cols)))
    # Bước 5: mỗi quan hệ N:M một bảng, khóa chính gồm khóa của hai phía.
    for rname, r in d_rel.items():
        if r["Ratio"] != "N:M":
            continue
        m = re.match(r"^Table (\w+)\(([^)]*)\)", r["Mapping"])
        cols = [c.strip() for c in m.group(2).split(",")]
        a, b = bare(r["Side A"]), bare(r["Side B"])
        ka, kb = tables[a]["pk"], tables[b]["pk"]
        ca, cb, rest = cols[:len(ka)], cols[len(ka):len(ka) + len(kb)], cols[len(ka) + len(kb):]
        rel_attrs = own_columns(rname)
        if [x for x, _, _ in rel_attrs] != rest:
            raise ValueError(f"{rname}: thuộc tính quan hệ trong cột Mapping ({rest}) khác mục 3")
        tables[rname] = {"cols": [(c, type_of(a, k), True) for c, k in zip(ca, ka)]
                         + [(c, type_of(b, k), True) for c, k in zip(cb, kb)] + rel_attrs,
                         "pk": tuple(ca + cb)}
        fks.add((rname, tuple(ca), a, tuple(ka)))
        fks.add((rname, tuple(cb), b, tuple(kb)))
        sources[rname] = "N:M"
    # Bước 6: mỗi thuộc tính đa trị một bảng.
    for owner, attrs in d_attr.items():
        for a, c in attrs.items():
            if kind_of(c) == "multivalued":
                tname = re.search(r"Bảng (\w+)", c["Note"]).group(1)
                opk = tables[owner]["pk"]
                tables[tname] = {"cols": [(k, type_of(owner, k), True) for k in opk] + [(a, norm_type(c["SQL type"]), True)],
                                 "pk": tuple(opk) + (a,)}
                fks.add((tname, tuple(opk), owner, tuple(opk)))
                sources[tname] = "multivalued"
    # Tập giá trị ở mục 4 thành CHECK trên cột tương ứng.
    for row in d_values:
        owner, attr = strip_md(row["Attribute"]).split(".")
        vals = frozenset(v.strip() for v in row["Values"].split(","))
        checks.add((owner, attr, vals))
    return tables, fks, uniques, checks, sources


def actual_schema(conn):
    tables, fks, uniques, checks = {}, set(), set(), set()
    names = [r[0] for r in conn.execute("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY rowid")]
    for t in names:
        info = conn.execute(f"PRAGMA table_info({t})").fetchall()
        cols = [(r[1], norm_type(r[2]), bool(r[3])) for r in info]
        pk = tuple(r[1] for r in sorted((r for r in info if r[5]), key=lambda r: r[5]))
        tables[t] = {"cols": cols, "pk": pk}
        groups = {}
        for r in conn.execute(f"PRAGMA foreign_key_list({t})").fetchall():
            groups.setdefault(r[0], []).append(r)
        for rows in groups.values():
            rows.sort(key=lambda r: r[1])
            fks.add((t, tuple(r[3] for r in rows), rows[0][2], tuple(r[4] for r in rows)))
        for idx in conn.execute(f"PRAGMA index_list({t})").fetchall():
            if idx[2] and idx[3] == "u":
                cols_u = tuple(r[2] for r in conn.execute(f"PRAGMA index_info('{idx[1]}')").fetchall())
                uniques.add((t, cols_u))
        sql = conn.execute("SELECT sql FROM sqlite_master WHERE name = ?", (t,)).fetchone()[0]
        for col, vals in re.findall(r"CHECK\s*\(\s*(\w+)\s+IN\s*\(([^)]*)\)\s*\)", sql):
            checks.add((t, col, frozenset(v.strip().strip("'") for v in vals.split(","))))
    return names, tables, fks, uniques, checks


def run_sql(conn, script):
    conn.executescript(script)


def load_schema_figure(path):
    """Đọc hình lược đồ: bảng (theo hình học, không dựa vào id), cột, gạch chân, mũi tên."""
    root = ET.parse(path).getroot()
    labels, cells, brackets, edges, errors = [], [], [], [], []
    for c in root.iter("mxCell"):
        st = c.get("style") or ""
        g = c.find("mxGeometry")
        if c.get("vertex") == "1":
            x, y, w, h = (float(g.get(k, 0)) for k in ("x", "y", "width", "height"))
            val = html.unescape(c.get("value") or "")
            if st.startswith("text;") and "fontStyle=1" in st:
                labels.append((val, x, y, w, h))
            elif st.startswith("rounded=0;"):
                cells.append({"text": re.sub(r"</?u>", "", val), "pk": "<u>" in val, "x": x, "y": y, "w": w, "h": h})
            elif "partialRectangle" in st:
                brackets.append({"kind": "src" if "top=0" in st else "dst", "x": x, "y": y, "w": w, "h": h})
        elif c.get("edge") == "1":
            pt = {m.get("as"): (float(m.get("x")), float(m.get("y"))) for m in g.findall("mxPoint")}
            mids = [(float(m.get("x")), float(m.get("y"))) for m in g.findall("Array/mxPoint")]
            edges.append([pt["sourcePoint"]] + mids + [pt["targetPoint"]])
    # Gom ô thành bảng: các ô liền nhau trên cùng một hàng, tên bảng là nhãn ngay phía trên ô đầu.
    rows = {}
    for cell in cells:
        rows.setdefault(round(cell["y"], 1), []).append(cell)
    tables = {}
    for y, row in rows.items():
        row.sort(key=lambda c: c["x"])
        groups = [[row[0]]]
        for c in row[1:]:
            prev = groups[-1][-1]
            (groups[-1].append(c) if abs(prev["x"] + prev["w"] - c["x"]) < 0.5 else groups.append([c]))
        for grp in groups:
            above = [l for l in labels if abs(l[1] - grp[0]["x"]) < 0.5 and l[2] < y]
            if not above:
                errors.append(f"Hàng ô bắt đầu bằng {grp[0]['text']} không có tên bảng phía trên")
                continue
            name = max(above, key=lambda l: l[2])[0]
            for c in grp:
                c["table"] = name
            tables[name] = grp
    return tables, cells, brackets, edges, labels, errors


def figure_fk_end(point, cells, brackets, kind):
    """Các ô ở một đầu mũi tên: ô có cạnh dưới (nguồn) hay cạnh trên (đích) chứa điểm, hoặc ngoặc."""
    x, y = point
    for c in cells:
        edge_y = c["y"] + c["h"] if kind == "src" else c["y"]
        if abs(edge_y - y) < 0.5 and c["x"] < x < c["x"] + c["w"]:
            return [c]
    for b in brackets:
        edge_y = b["y"] + b["h"] if kind == "src" else b["y"]
        if b["kind"] == kind and abs(edge_y - y) < 0.5 and b["x"] <= x <= b["x"] + b["w"]:
            row_y = b["y"] if kind == "src" else b["y"] + b["h"]
            return sorted((c for c in cells if abs((c["y"] + c["h"] if kind == "src" else c["y"]) - row_y) < 0.5
                           and c["x"] < b["x"] + b["w"] and b["x"] < c["x"] + c["w"]), key=lambda c: c["x"])
    return []


def check_schema_figure(order, a_tables, a_fks):
    errors = []
    f_tables, cells, brackets, edges, labels, errs = load_schema_figure(SCHEMA_DRAWIO)
    errors += ["Hình lược đồ: " + e for e in errs]
    for t in sorted(set(a_tables) | set(f_tables)):
        if t not in f_tables:
            errors.append(f"Hình lược đồ thiếu bảng {t}")
        elif t not in a_tables:
            errors.append(f"Hình lược đồ có bảng lạ {t}")
        else:
            cols = [c["text"] for c in f_tables[t]]
            want = [c for c, _, _ in a_tables[t]["cols"]]
            if cols != want:
                errors.append(f"Hình lược đồ, {t}: cột {cols}, SQL có {want}")
            pk = [c["text"] for c in f_tables[t] if c["pk"]]
            if sorted(pk) != sorted(a_tables[t]["pk"]):
                errors.append(f"Hình lược đồ, {t}: gạch chân {pk}, khóa chính là {list(a_tables[t]['pk'])}")
    # Mũi tên: mỗi khóa ngoại đúng một mũi tên, từ đúng cột nguồn tới đúng cột đích.
    found = []
    for e in edges:
        src = figure_fk_end(e[0], cells, brackets, "src")
        dst = figure_fk_end(e[-1], cells, brackets, "dst")
        if not src or not dst or any("table" not in c for c in src + dst):
            errors.append(f"Hình lược đồ: mũi tên từ {e[0]} tới {e[-1]} không nối đúng ô hay ngoặc nào")
            continue
        if len({c["table"] for c in src}) != 1 or len({c["table"] for c in dst}) != 1:
            errors.append(f"Hình lược đồ: mũi tên từ {e[0]} trải qua hai bảng")
            continue
        found.append((src[0]["table"], frozenset(c["text"] for c in src), dst[0]["table"], frozenset(c["text"] for c in dst)))
    want = [(t, frozenset(c), r, frozenset(rc)) for t, c, r, rc in a_fks]
    for f in set(want) - set(found):
        errors.append(f"Hình lược đồ thiếu mũi tên {f[0]}({', '.join(sorted(f[1]))}) -> {f[2]}")
    for f in set(found) - set(want):
        errors.append(f"Hình lược đồ có mũi tên không ứng với khóa ngoại nào: {f[0]}({', '.join(sorted(f[1]))}) -> {f[2]}({', '.join(sorted(f[3]))})")
    if len(found) != len(set(found)):
        errors.append("Hình lược đồ: một khóa ngoại được vẽ hơn một mũi tên")
    # Hình học: ô và nhãn không đè nhau, đoạn nét không xuyên qua ô hay nhãn.
    rects = [(c["text"], c["x"], c["y"], c["w"], c["h"]) for c in cells] + [(l[0], l[1], l[2], l[3], l[4]) for l in labels]
    for i, a in enumerate(rects):
        for b in rects[i + 1:]:
            if a[1] < b[1] + b[3] - 0.5 and b[1] < a[1] + a[3] - 0.5 and a[2] < b[2] + b[4] - 0.5 and b[2] < a[2] + a[4] - 0.5:
                errors.append(f"Hình lược đồ: {a[0]} đè lên {b[0]}")
    for e in edges:
        for (x1, y1), (x2, y2) in zip(e, e[1:]):
            for name, x, y, w, h in rects:
                if min(x1, x2) < x + w - 0.5 and x + 0.5 < max(x1, x2) + (0 if x1 != x2 else 1e-9) and \
                   min(y1, y2) < y + h - 0.5 and y + 0.5 < max(y1, y2) + (0 if y1 != y2 else 1e-9):
                    if x1 == x2 and not (x < x1 < x + w):
                        continue
                    if y1 == y2 and not (y < y1 < y + h):
                        continue
                    errors.append(f"Hình lược đồ: một mũi tên xuyên qua {name}")
    # Đoạn ngang chạy sát mép ngoặc trông như ngoặc bị vẽ đôi; giữ cách ít nhất 6 điểm.
    for e in edges:
        for (x1, y1), (x2, y2) in zip(e, e[1:]):
            if y1 != y2:
                continue
            for b in brackets:
                edge_y = b["y"] + b["h"] if b["kind"] == "src" else b["y"]
                if min(x1, x2) < b["x"] + b["w"] - 1 and b["x"] + 1 < max(x1, x2) and abs(y1 - edge_y) < 6:
                    errors.append(f"Hình lược đồ: một mũi tên chạy sát mép ngoặc ở y = {edge_y:g}")
    hs, vs = [], []
    for k, e in enumerate(edges):
        for (x1, y1), (x2, y2) in zip(e, e[1:]):
            (hs if y1 == y2 else vs).append((k, x1, y1, x2, y2))
    cross = sum(1 for i, ax1, ay, ax2, _ in hs for j, bx, by1, _, by2 in vs
                if i != j and min(ax1, ax2) < bx < max(ax1, ax2) and min(by1, by2) < ay < max(by1, by2))
    print(f"Hình lược đồ: {len(f_tables)} bảng, {len(edges)} mũi tên, {cross} chỗ hai mũi tên cắt nhau")
    return errors


MAPPING_WORDS = {"SQL", "EER", "EERD", "ERD", "CREATE", "TABLE", "UNIQUE", "NOT", "NULL", "CHECK"}


def check_mapping_text(a_tables, a_fks, sources):
    errors = []
    text = MAPPING_MD.read_text(encoding="utf-8")
    d_ent, d_attr, d_rel, _, _ = load_dict()
    names = set(d_ent) | set(d_rel) | set(a_tables)
    columns = {c for t in a_tables.values() for c, _, _ in t["cols"]}
    attrs = {a for t in d_attr.values() for a in t}
    roles = {m.group(1) for r in d_rel.values() for side in ("Side A", "Side B") for m in [re.search(r"\((\w+)\)", r[side])] if m}
    # Hình thức: được dùng bảng, nhưng không bullet và không dash.
    for i, line in enumerate(text.splitlines(), 1):
        t = line.strip()
        if re.match(r"^([-*+\u2022]|\d+[.)])\s", t):
            errors.append(f"mapping.md dòng {i}: bắt đầu bằng ký hiệu danh sách")
        if re.search(r"[\u2013\u2014]", t):
            errors.append(f"mapping.md dòng {i}: có em dash hoặc en dash")
    prose = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", text)
    for tok in sorted(set(re.findall(r"\b[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+\b|\b[A-Z]{3,}\b", prose))):
        if tok not in names and tok not in MAPPING_WORDS:
            errors.append(f"mapping.md: tên lạ {tok}")
    for tok in sorted(set(re.findall(r"\b[A-Z][a-z0-9]+(?:[A-Z][a-z0-9]*)+\b", prose))):
        if tok not in columns and tok not in attrs and tok not in roles:
            errors.append(f"mapping.md: tên lạ {tok}")
    # Ngày 16/10 anh chốt Part 3 bám rubric như bài mẫu: chỉ hình lược đồ và biện luận đếm bảng, không trình bày
    # từng bước ánh xạ hay bảng truy vết.
    for m in re.finditer(r"^#+ (Step \d.*|Traceability)$", text, re.M):
        errors.append(f"mapping.md: còn mục {m.group(1)}, Part 3 chỉ giữ hình và phần đếm bảng")
    tables = {h: rows for _, h, rows in [(x[0], tuple(x[1]), x[2]) for x in read_tables(MAPPING_MD)]}
    # Bảng đếm: mỗi dòng nguồn và dòng Total khớp con số tính từ lược đồ.
    count = tables.get(("Source of the tables", "Tables", "Counted"), [])
    if not count:
        errors.append("mapping.md: không thấy bảng đếm bảng")
    kind_of = {"Regular": "strong", "Subclasses": "subclass", "Weak": "weak", "N:M": "N:M", "Multivalued": "multivalued"}
    for label, n_tables, n_counted in count:
        if label == "Total":
            continue
        kind = kind_of.get(label.split()[0])
        n = sum(1 for s in sources.values() if s == kind)
        want = min(n, 1) if kind == "multivalued" else n
        if kind is None or (int(n_tables), int(n_counted)) != (n, want):
            errors.append(f"mapping.md: dòng {label} của bảng đếm phải là {n} và {want}")
    if {kind_of.get(r[0].split()[0]) for r in count if r[0] != "Total"} != set(sources.values()):
        errors.append("mapping.md: bảng đếm thiếu một nguồn bảng của lược đồ")
    total = next((r for r in count if r[0] == "Total"), None)
    counted = sum(1 for s in sources.values() if s != "multivalued") + (1 if "multivalued" in sources.values() else 0)
    if not total or (int(total[1]), int(total[2])) != (len(sources), counted):
        errors.append(f"mapping.md: dòng Total của bảng đếm phải là {len(sources)} và {counted}")
    print(f"mapping.md: bảng đếm {len(count)} dòng")
    # Bảng cột được NULL (thêm 17/10): liệt kê đủ đúng các cột cho phép NULL của lược đồ, mỗi cột một lần; dòng
    # đầu là đúng các khóa ngoại cho phép NULL và không cột nào trong đó thuộc khóa chính; hai con số trong câu
    # dẫn khớp lược đồ.
    nulls = tables.get(("Reason", "Columns"), [])
    want = {f"{t}.{c}" for t, v in a_tables.items() for c, _, nn in v["cols"] if not nn}
    fk_null = {f"{t}.{c}" for t, cols, _, _ in a_fks for c in cols} & want
    listed = [x.strip() for _, cols in nulls for x in cols.split(",")]
    if not nulls:
        errors.append("mapping.md: không thấy bảng các cột được NULL")
    else:
        for x in sorted(set(listed) - want):
            errors.append(f"mapping.md: bảng NULL ghi {x} nhưng cột này NOT NULL hoặc không có")
        for x in sorted(want - set(listed)):
            errors.append(f"mapping.md: bảng NULL thiếu cột {x}")
        for x in sorted({x for x in listed if listed.count(x) > 1}):
            errors.append(f"mapping.md: bảng NULL ghi {x} hơn một lần")
        if {x.strip() for x in nulls[0][1].split(",")} != fk_null:
            errors.append(f"mapping.md: dòng đầu bảng NULL phải là đúng các khóa ngoại cho phép NULL: {', '.join(sorted(fk_null))}")
        for x in sorted(fk_null):
            t, c = x.split(".")
            if c in a_tables[t]["pk"]:
                errors.append(f"mapping.md: khóa ngoại {x} cho phép NULL nhưng thuộc khóa chính")
    words = {5: "five"}
    m = re.search(r"lists the (\d+) columns that allow NULL", text)
    if not m or int(m.group(1)) != len(want):
        errors.append(f"mapping.md: câu dẫn bảng NULL phải ghi {len(want)} columns")
    m = re.search(r"the (\w+) foreign keys that allow NULL", text)
    if not m or m.group(1) != words.get(len(fk_null), str(len(fk_null))):
        errors.append(f"mapping.md: câu dẫn bảng NULL phải ghi {len(fk_null)} foreign keys")
    print(f"mapping.md: bảng NULL {len(nulls)} dòng, {len(listed)}/{len(want)} cột, {len(fk_null)} khóa ngoại")
    return errors


def check_schema():
    import sqlite3
    errors = []
    if not SCHEMA_SQL.exists():
        print(f"LỖI: chưa có {SCHEMA_SQL.name}")
        return 1
    try:
        e_tables, e_fks, e_uniques, e_checks, sources = expected_schema()
    except ValueError as ex:
        print(f"LỖI: từ điển không suy ra được lược đồ: {ex}")
        return 1
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON")
    try:
        run_sql(conn, SCHEMA_SQL.read_text(encoding="utf-8"))
    except sqlite3.Error as ex:
        print(f"LỖI: SQLite không chạy được schema-check.sql: {ex}")
        return 1
    order, a_tables, a_fks, a_uniques, a_checks = actual_schema(conn)

    # 1. Bảng, cột, kiểu, NOT NULL, khóa chính
    for t in sorted(set(e_tables) | set(a_tables)):
        if t not in a_tables:
            errors.append(f"Thiếu bảng {t}")
            continue
        if t not in e_tables:
            errors.append(f"Bảng thừa {t}, từ điển không sinh ra bảng này")
            continue
        e_cols = {c: (ty, nn) for c, ty, nn in e_tables[t]["cols"]}
        a_cols = {c: (ty, nn) for c, ty, nn in a_tables[t]["cols"]}
        for c in sorted(set(e_cols) | set(a_cols)):
            if c not in a_cols:
                errors.append(f"{t}: thiếu cột {c}")
            elif c not in e_cols:
                errors.append(f"{t}: cột thừa {c}")
            else:
                if e_cols[c][0] != a_cols[c][0]:
                    errors.append(f"{t}.{c}: kiểu {a_cols[c][0]}, từ điển là {e_cols[c][0]}")
                if e_cols[c][1] != a_cols[c][1]:
                    errors.append(f"{t}.{c}: {'thiếu' if e_cols[c][1] else 'thừa'} NOT NULL")
        if e_tables[t]["pk"] != a_tables[t]["pk"]:
            errors.append(f"{t}: khóa chính ({', '.join(a_tables[t]['pk'])}), mong đợi ({', '.join(e_tables[t]['pk'])})")
        if [c for c, _, _ in a_tables[t]["cols"]][:len(a_tables[t]["pk"])] != list(a_tables[t]["pk"]):
            errors.append(f"{t}: các cột khóa chính phải đứng đầu bảng, đúng thứ tự")
    # Thứ tự bảng: bảng được trỏ tới phải tạo trước, để chạy được cả trên MySQL.
    pos = {t: i for i, t in enumerate(order)}
    for t, cols, ref, rcols in sorted(a_fks):
        if ref != t and ref in pos and t in pos and pos[ref] > pos[t]:
            errors.append(f"{t} được tạo trước bảng {ref} mà nó trỏ tới")

    # 2. Khóa ngoại, UNIQUE, CHECK
    fmt = lambda f: f"{f[0]}({', '.join(f[1])}) -> {f[2]}({', '.join(f[3])})"
    for f in sorted(e_fks - a_fks):
        errors.append(f"Thiếu khóa ngoại {fmt(f)}")
    for f in sorted(a_fks - e_fks):
        errors.append(f"Khóa ngoại thừa hoặc sai {fmt(f)}")
    for u in sorted(e_uniques - a_uniques):
        errors.append(f"Thiếu UNIQUE {u[0]}({', '.join(u[1])})")
    for u in sorted(a_uniques - e_uniques):
        errors.append(f"UNIQUE thừa {u[0]}({', '.join(u[1])})")
    e_chk = {(t, c): v for t, c, v in e_checks}
    a_chk = {(t, c): v for t, c, v in a_checks}
    for k in sorted(set(e_chk) | set(a_chk)):
        if k not in a_chk:
            errors.append(f"Thiếu CHECK tập giá trị cho {k[0]}.{k[1]}")
        elif k not in e_chk:
            errors.append(f"CHECK thừa trên {k[0]}.{k[1]}")
        elif e_chk[k] != a_chk[k]:
            errors.append(f"{k[0]}.{k[1]}: CHECK có {sorted(a_chk[k])}, từ điển có {sorted(e_chk[k])}")

    # 3. Đếm bảng
    by = {}
    for t, src in sources.items():
        by.setdefault(src, []).append(t)
    counted = sum(len(v) for k, v in by.items() if k != "multivalued") + (1 if by.get("multivalued") else 0)
    print(f"{'Nguồn bảng':<22}{'Bảng':>6}{'Được tính':>11}")
    for src in ("strong", "subclass", "weak", "N:M", "multivalued"):
        n = len(by.get(src, []))
        print(f"{src:<22}{n:>6}{(1 if n else 0) if src == 'multivalued' else n:>11}")
    print(f"{'Tổng':<22}{len(sources):>6}{counted:>11}")
    print(f"Khóa ngoại: {len(a_fks)} (mong đợi {len(e_fks)}), UNIQUE: {len(a_uniques)}, CHECK tập giá trị: {len(a_checks)}")
    if counted < 15:
        errors.append(f"Chỉ {counted} bảng được tính, đề cần tối thiểu 15")

    # 4. Dữ liệu mẫu
    if SAMPLE_SQL.exists():
        sample = SAMPLE_SQL.read_text(encoding="utf-8")
        good, _, bad = sample.partition(BAD_MARKER)
        try:
            run_sql(conn, good)
        except sqlite3.Error as ex:
            errors.append(f"Dữ liệu mẫu hợp lệ không chèn được: {ex}")
        empty = [t for t in order if conn.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0] == 0]
        if empty:
            errors.append(f"Bảng chưa có dòng mẫu: {', '.join(empty)}")
        stmts = [x.strip() for x in bad.split(";") if x.strip() and not all(l.strip().startswith("--") for l in x.strip().splitlines())]
        rejected = 0
        for st in stmts:
            try:
                conn.execute(st)
                errors.append(f"Câu sai vẫn chèn được: {' '.join(st.split())[:120]}")
            except sqlite3.IntegrityError:
                rejected += 1
            except sqlite3.Error as ex:
                errors.append(f"Câu sai hỏng vì lỗi khác chứ không phải ràng buộc ({ex}): {' '.join(st.split())[:80]}")
        print(f"Dữ liệu mẫu: {sum(conn.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0] for t in order)} dòng trong {len(order) - len(empty)} bảng; {rejected}/{len(stmts)} câu sai bị từ chối")
    else:
        errors.append(f"Chưa có {SAMPLE_SQL.name}")

    # 5. Hình lược đồ
    if SCHEMA_DRAWIO.exists():
        errors += check_schema_figure(order, a_tables, a_fks)
    else:
        print(f"Chưa có {SCHEMA_DRAWIO.name}, bỏ qua phần soát hình")
    # 6. Văn bản mapping
    if MAPPING_MD.exists():
        errors += check_mapping_text(a_tables, a_fks, sources)
    else:
        print(f"Chưa có {MAPPING_MD.name}, bỏ qua phần soát văn bản")

    print()
    if errors:
        print(f"{len(errors)} LỖI:")
        for e in errors:
            print("  " + e)
        return 1
    print("SẠCH: lược đồ khớp từ điển theo các bước ánh xạ, dữ liệu mẫu chèn được, câu sai bị chặn, hình và mapping.md khớp lược đồ.")
    return 0


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    if mode == "tu-dien":
        sys.exit(check_dictionary())
    if mode == "eerd":
        sys.exit(check_eerd(Path(sys.argv[2]) if len(sys.argv) > 2 else EERD_PATH))
    if mode == "van-ban":
        sys.exit(check_text(Path(sys.argv[2]) if len(sys.argv) > 2 else TEXT_PATH))
    if mode == "luoc-do":
        sys.exit(check_schema())
    if mode == "rang-buoc":
        sys.exit(check_constraints(Path(sys.argv[2]) if len(sys.argv) > 2 else CONSTRAINT_PATH))
    print(__doc__)
    sys.exit(2)
