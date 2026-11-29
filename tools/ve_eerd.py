#!/usr/bin/env python3
"""Sinh EERD của U0 thành docs/eerd/eerd-u0.drawio từ từ điển dữ liệu.

Cách chạy:
    python3 tools/ve_eerd.py

Tên thực thể, tên quan hệ, tỉ số, ràng buộc tham gia, quan hệ định danh, chuyên
biệt hóa và mọi thuộc tính (kể cả loại khóa, đa trị, dẫn xuất, phức hợp) đều đọc
từ docs/design/data-dictionary.md. File này chỉ giữ vị trí và style, nên muốn đổi
tên hay đổi quan hệ thì sửa từ điển rồi chạy lại.
Style chép từ ~/Downloads/lab2-eerd.drawio, bảng tra ở docs/eerd/ky-hieu.md.

File ra có hai trang. Trang EERD là sơ đồ đầy đủ thuộc tính. Trang Frame là khung
bố cục nhóm đã duyệt (chỉ thực thể, quan hệ, tỉ số, tham gia, chuyên biệt hóa).
Thuộc tính được đặt tự động: mỗi ellipse tìm chỗ gần thực thể của nó nhất mà
không đè lên hình, nét hay nhãn nào, và nét nối không cắt nét khác (tools/hinh_hoc.py).
"""
import math
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from hinh_hoc import Scene, Shape, box, convex_overlap, dist_point_bbox, point_on_polyline, seg_bbox  # noqa: E402
from kiem_tra_nhat_quan import ROOT, bare, kind_of, load_dict  # noqa: E402

OUT = ROOT / "docs/eerd/eerd-u0.drawio"

# Style, giữ nguyên chuỗi của lab2-eerd.drawio.
BASE = "whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;fontFamily=Helvetica;fontSize=12;fontColor=#000000;"
S_ENTITY = "rounded=0;" + BASE
S_WEAK = "shape=ext;double=1;rounded=0;" + BASE
S_REL = "rhombus;" + BASE
S_IDREL = "rhombus;" + BASE + "double=1;"
S_CIRCLE = "ellipse;" + BASE + "fontStyle=1;"
S_ATTR = "ellipse;" + BASE
S_ATTR_KIND = {"key": "fontStyle=4;", "secondary key": "fontStyle=4;", "multivalued": "shape=doubleEllipse;",
               "derived": "dashed=1;"}
S_EDGE = "endArrow=none;startArrow=none;html=1;rounded=0;edgeStyle=none;strokeColor=#000000;"
S_TOTAL = S_EDGE + "shape=link;width=4;"
S_LABEL = ("edgeLabel;html=1;align=center;verticalAlign=middle;labelBackgroundColor=none;"
           "fontFamily=Helvetica;fontSize=12;fontColor=#000000;fontSize=13;")
S_ROLE = S_LABEL + "fontSize=12;"
S_SUBSET = "shape=requiredInterface;html=1;fillColor=none;strokeColor=#000000;strokeWidth=1.3;rotation={:.1f};"
PARTIAL_KEY = '<span style="text-decoration: underline dashed;">{}</span>'

ENT_H, REL_H, CIRCLE_D, ATTR_H = 40, 60, 30, 32
RATIO_GAP = 24  # khoảng cách từ mép hình thoi tới nhãn tỉ số, như các cạnh ngắn trong lab2

# Khung đã duyệt ngày 5/10 vẽ ở tỉ lệ 1. Trang EERD giãn tọa độ khung theo hai hệ số
# này để chừa chỗ cho thuộc tính; vị trí tương đối giữa các hình giữ nguyên.
SCALE_X, SCALE_Y = 1.4, 1.4

# Tâm của từng thực thể trên khung. Bố cục: cụm Tài khoản bên trái, COURSE ở góc
# trên của tứ giác COURSE, MODULE, LESSON, ENROLLMENT; cụm Quiz nằm trong tứ giác
# đó; cụm Học tập và tương tác ở cạnh dưới và góc dưới bên trái.
ENT_POS = {
    "INSTRUCTOR_APPLICATION": (100, 140),
    "USER_ACCOUNT": (100, 520),
    "ADMINISTRATOR": (490, 140),
    "INSTRUCTOR": (490, 520),
    "LEARNER": (490, 1060),
    "PUBLICATION_REVIEW": (875, 140),
    "CATEGORY": (1120, 170),
    "TOPIC": (1560, 230),
    "COURSE": (1120, 400),
    "MODULE": (2040, 400),
    "QUIZ": (1330, 620),
    "QUIZ_QUESTION": (1715, 620),
    "QUIZ_ATTEMPT": (1330, 880),
    "ANSWER_OPTION": (1715, 880),
    "LESSON": (2040, 1060),
    "ENROLLMENT": (1120, 1060),
    "COURSE_REVIEW": (805, 800),
    "COURSE_QUESTION": (1120, 1300),
    "QUESTION_REPLY": (700, 1300),
}

# Tâm hình thoi khi không đặt ở vị trí mặc định (khoảng hở hai bên bằng nhau).
REL_POS = {
    "HAS_SUBCATEGORY": (1120, 40),
    "HAS_QUIZ": (1330, 500),
    "WRITES": (100, 1300),
    "UNDERGOES": (965, 285),
}

# Quan hệ đệ quy vẽ như SUPERVISION ở slide 2A trang 15: hai cạnh thẳng từ thực thể
# tới hai góc hình thoi, tên vai trò ghi bên ngoài mỗi cạnh. Mỗi vai trò ghi
# (góc trên hình thoi, điểm trên thực thể) theo tọa độ tương đối 0 đến 1.
RECURSIVE = {
    "HAS_SUBCATEGORY": {"A": ((0, 0.5), (0.1, 0)), "B": ((1, 0.5), (0.9, 0))},
}

SPEC_CIRCLE = (280, 520)

# Đặt thuộc tính: khoảng hở thử dần từ mép thực thể ra ngoài, và các góc thử.
# Điểm của một chỗ = khoảng trống xung quanh (tối đa CLEARANCE_CAP) trừ GAP_COST nhân
# khoảng hở tới thực thể; khóa trừ thêm TOP_COST cho mỗi độ lệch khỏi phía trên.
ATTR_GAPS = tuple(range(14, 300, 12))
ATTR_ANGLES = range(0, 360, 4)
ATTR_REACH = 560
CLEARANCE_CAP = 50
GAP_COST = 0.5
TOP_COST = 0.08


def ent_w(name):
    return max(110, round(7.8 * len(name) + 22))


def rel_w(name):
    return max(110, 9 * len(name) + 40)


def attr_w(name):
    return max(70, round(7.2 * len(name) + 26))


class Page:
    def __init__(self, name, page_id):
        self.diagram = ET.Element("diagram", id=page_id, name=name)
        model = ET.SubElement(self.diagram, "mxGraphModel", dx="1600", dy="1000", grid="1", gridSize="10",
                              guides="1", tooltips="1", connect="1", arrows="1", fold="1", page="0",
                              pageScale="1", pageWidth="1654", pageHeight="1169", math="0", shadow="0")
        self.root = ET.SubElement(model, "root")
        ET.SubElement(self.root, "mxCell", id="0")
        ET.SubElement(self.root, "mxCell", id="1", parent="0")
        self.scene = Scene()

    def vertex(self, cid, value, style, cx, cy, w, h, kind=None):
        c = ET.SubElement(self.root, "mxCell", id=cid, value=value, style=style, vertex="1", parent="1")
        ET.SubElement(c, "mxGeometry", x=f"{cx - w / 2:.1f}", y=f"{cy - h / 2:.1f}", width=f"{w:g}",
                      height=f"{h:g}", **{"as": "geometry"})
        if kind:
            self.scene.add_shape(Shape(cid, kind, cx, cy, w, h))

    def edge(self, cid, source, target, style, exit_=None, entry=None):
        s, t = self.scene.shapes[source], self.scene.shapes[target]
        p1 = s.anchor(*exit_) if exit_ else None
        p2 = t.anchor(*entry) if entry else None
        if exit_:
            style += f"exitX={exit_[0]};exitY={exit_[1]};exitDx=0;exitDy=0;"
        if entry:
            style += f"entryX={entry[0]};entryY={entry[1]};entryDx=0;entryDy=0;"
        c = ET.SubElement(self.root, "mxCell", id=cid, style=style, edge="1", parent="1", source=source, target=target)
        ET.SubElement(c, "mxGeometry", relative="1", **{"as": "geometry"})
        return self.scene.add_segment(cid, source, target, p1, p2)

    def label(self, cid, edge_id, ends, text, pos, offset, style=S_LABEL, char_w=7.5):
        c = ET.SubElement(self.root, "mxCell", id=cid, value=text, style=style, vertex="1", connectable="0",
                          parent=edge_id)
        g = ET.SubElement(c, "mxGeometry", relative="1", x=f"{pos:g}", **{"as": "geometry"})
        ET.SubElement(g, "mxPoint", x=f"{offset[0]:.0f}", y=f"{offset[1]:.0f}", **{"as": "offset"})
        x, y = point_on_polyline(ends, (pos + 1) / 2)
        self.scene.add_label(cid, box(cid, x + offset[0], y + offset[1], char_w * len(text) + 4, 16), edge_id)


def label_offset(src, dst, dist=12):
    """Lệch nhãn vuông góc với cạnh, về phía trên hoặc bên phải cạnh."""
    dx, dy = dst[0] - src[0], dst[1] - src[1]
    n = math.hypot(dx, dy) or 1
    nx, ny = -dy / n, dx / n
    if ny > 0 or (ny == 0 and nx < 0):
        nx, ny = -nx, -ny
    return nx * dist, ny * dist


def rect_clip(dx, dy, w, h):
    """Khoảng từ tâm tới mép hộp w x h theo hướng (dx, dy)."""
    n = math.hypot(dx, dy)
    ux, uy = abs(dx) / n, abs(dy) / n
    return min((w / 2) / ux if ux else math.inf, (h / 2) / uy if uy else math.inf)


def balanced_center(pa, wa, pb, wb):
    """Đặt hình thoi trên đoạn nối hai tâm sao cho khoảng hở tới hai hộp bằng nhau."""
    dx, dy = pb[0] - pa[0], pb[1] - pa[1]
    n = math.hypot(dx, dy)
    s = (n + rect_clip(dx, dy, wa, ENT_H) - rect_clip(dx, dy, wb, ENT_H)) / 2
    return pa[0] + dx / n * s, pa[1] + dy / n * s


def ratio_labels(ratio):
    return {"1:N": ("1", "N"), "N:M": ("M", "N"), "1:1": ("1", "1")}[ratio]


def eid(name):
    return "E_" + name


def scaled(p):
    return p[0] * SCALE_X, p[1] * SCALE_Y


def build_frame(page, d_ent, d_rel, d_spec, scale):
    pos = {n: scaled(p) if scale else p for n, p in ENT_POS.items()}
    rel_pos = {n: scaled(p) if scale else p for n, p in REL_POS.items()}
    for name, e in d_ent.items():
        page.vertex(eid(name), name, S_WEAK if e["type"] == "Weak" else S_ENTITY, *pos[name], ent_w(name), ENT_H,
                    "rect")

    for name, r in d_rel.items():
        a, b = bare(r["Side A"]), bare(r["Side B"])
        center = rel_pos.get(name) or balanced_center(pos[a], ent_w(a), pos[b], ent_w(b))
        rid = "R_" + name
        page.vertex(rid, name, S_IDREL if r["Identifying"].lower() == "yes" else S_REL,
                    center[0], center[1], rel_w(name), REL_H, "rhombus")
        la, lb = ratio_labels(r["Ratio"])
        for side, ent, part, ratio in (("A", a, r["Participation A"], la), ("B", b, r["Participation B"], lb)):
            xid = f"X_{name}_{side}"
            style = S_TOTAL if part.lower() == "total" else S_EDGE
            if a == b:
                corner, port = RECURSIVE[name][side]
                ends = page.edge(xid, rid, eid(ent), style, exit_=corner, entry=port)
                length = math.dist(*ends)
                out = -1 if side == "A" else 1
                page.label(f"L_{xid}", xid, ends, ratio, -1 + 2 * RATIO_GAP / length, (12 * out, 0))
                role = r[f"Side {side}"].split("(")[1].rstrip(")")
                page.label(f"T_{xid}", xid, ends, role, 0.1, (out * (6 + 3.4 * len(role)), 0), S_ROLE, 6.8)
            else:
                ends = page.edge(xid, rid, eid(ent), style)
                length = math.dist(*ends)
                if length < 2.5 * RATIO_GAP:
                    print(f"CẢNH BÁO: cạnh {name} tới {ent} chỉ dài {length:.0f}px, nhãn tỉ số sẽ chạm thực thể")
                pos_t = -1 + 2 * RATIO_GAP / length
                off = label_offset(center, pos[ent])
                # Nhãn mặc định nằm phía trên hoặc bên phải cạnh; nếu chạm hình thoi thì lật sang phía kia.
                x, y = point_on_polyline(ends, (pos_t + 1) / 2)
                if convex_overlap(box("_", x + off[0], y + off[1], 12, 16).polygon(6),
                                  page.scene.shapes[rid].polygon()):
                    off = (-off[0], -off[1])
                page.label(f"L_{xid}", xid, ends, ratio, pos_t, off)

    spec = d_spec[0]
    sup = spec["Superclass"]
    subs = [s.strip() for s in spec["Subclasses"].split(",")]
    letter = spec["Disjointness"].split("(")[1].rstrip(")")
    circle = scaled(SPEC_CIRCLE) if scale else SPEC_CIRCLE
    page.vertex("C_SPEC", letter, S_CIRCLE, *circle, CIRCLE_D, CIRCLE_D, "ellipse")
    style = S_TOTAL if spec["Completeness"].lower() == "total" else S_EDGE
    page.edge("X_SPEC_SUPER", "C_SPEC", eid(sup), style)
    for sub in subs:
        page.edge(f"X_SPEC_{sub}", "C_SPEC", eid(sub), S_EDGE)
        cx, cy = subset_mark(circle, pos[sub], ent_w(sub), ENT_H)
        angle = math.degrees(math.atan2(pos[sub][1] - circle[1], pos[sub][0] - circle[0]))
        page.vertex(f"U_{sub}", "", S_SUBSET.format(angle), cx, cy, 9, 18)
        page.scene.add_label(f"U_{sub}", box(f"U_{sub}", cx, cy, 18, 18), f"X_SPEC_{sub}")


def subset_mark(circle, sub, w, h):
    """Ký hiệu tập con đặt ở giữa đoạn thấy được, từ mép vòng tròn tới mép hộp lớp con."""
    dx, dy = sub[0] - circle[0], sub[1] - circle[1]
    n = math.hypot(dx, dy)
    ux, uy = dx / n, dy / n
    p1 = (circle[0] + ux * CIRCLE_D / 2, circle[1] + uy * CIRCLE_D / 2)
    t = min((w / 2) / abs(ux) if ux else math.inf, (h / 2) / abs(uy) if uy else math.inf)
    p2 = (sub[0] - ux * t, sub[1] - uy * t)
    return (p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2


# Thuộc tính

def attribute_groups(d_ent, d_rel, d_attr):
    """Danh sách (id chủ, [(tên, loại, [thành phần])]) theo thứ tự trong từ điển."""
    groups = []
    for owner, table in d_attr.items():
        if owner in d_ent:
            oid = eid(owner)
        elif owner in d_rel:
            oid = "R_" + owner
        else:
            sys.exit(f"Bảng thuộc tính {owner} không thuộc thực thể hay quan hệ nào")
        items = []
        for name, cells in table.items():
            k = kind_of(cells)
            if k == "component":
                continue
            comps = [n for n, c in table.items() if kind_of(c) == "component" and c["Kind"].endswith("of " + name)]
            items.append((name, k, comps))
        groups.append((owner, oid, items))
    return groups


def find_slot(scene, owner, width, anchors, prefer_top=False):
    """Tìm chỗ cho một ellipse rộng width quanh hình owner. Thử mọi khoảng hở và mọi góc,
    bỏ chỗ đè lên hình, nét hay nhãn và chỗ mà nét nối cắt nét khác, rồi chọn chỗ thoáng
    nhất sau khi trừ điểm theo độ xa. Ellipse phải gần owner hơn mọi hình trong anchors."""
    ox, oy = owner.center
    local = scene.near(owner.bbox(ATTR_REACH))
    best = None
    for gap in ATTR_GAPS:
        for deg in ATTR_ANGLES:
            th = math.radians(deg)
            cx = ox + (owner.w / 2 + gap + width / 2) * math.cos(th)
            cy = oy - (owner.h / 2 + gap + ATTR_H / 2) * math.sin(th)
            s = Shape("_cand", "ellipse", cx, cy, width, ATTR_H)
            d_own = dist_point_bbox(cx, cy, owner.bbox())
            if any(dist_point_bbox(cx, cy, a.bbox()) <= d_own for a in anchors if a.id != owner.id):
                continue
            if not local.shape_free(s):
                continue
            p1, p2 = owner.boundary_toward(cx, cy), s.boundary_toward(ox, oy)
            if not local.segment_free(p1, p2, frozenset((owner.id, s.id))):
                continue
            score = min(clearance(local, s, owner.id), CLEARANCE_CAP) - GAP_COST * gap
            if prefer_top:
                score -= TOP_COST * abs((deg - 90 + 180) % 360 - 180)
            if best is None or score > best[0]:
                best = (score, deg, cx, cy)
    return best and best[1:]


def clearance(scene, s, owner_id):
    """Khoảng trống quanh ellipse s: khoảng cách nhỏ nhất tới hình, nhãn và nét khác, kể cả
    các nét đi ra từ chính thực thể chủ (để thuộc tính tránh xa đường quan hệ)."""
    b = s.bbox()
    near = math.inf
    for o in list(scene.shapes.values()) + [lab for _, lab, _ in scene.labels]:
        if o.id in (owner_id, s.id):
            continue
        ob = o.bbox()
        dx = max(ob[0] - b[2], 0, b[0] - ob[2])
        dy = max(ob[1] - b[3], 0, b[1] - ob[3])
        near = min(near, math.hypot(dx, dy))
    rim = s.polygon()[::2]
    for sid, p1, p2, ends in scene.segments:
        sb = seg_bbox(p1, p2)
        if sb[2] < b[0] - CLEARANCE_CAP or sb[0] > b[2] + CLEARANCE_CAP or sb[3] < b[1] - CLEARANCE_CAP \
                or sb[1] > b[3] + CLEARANCE_CAP:
            continue
        near = min(near, min(seg_distance(q, p1, p2) for q in rim))
    return near


def seg_distance(p, a, b):
    ax, ay = b[0] - a[0], b[1] - a[1]
    n2 = ax * ax + ay * ay
    t = 0 if n2 == 0 else max(0, min(1, ((p[0] - a[0]) * ax + (p[1] - a[1]) * ay) / n2))
    return math.dist(p, (a[0] + ax * t, a[1] + ay * t))


def add_attribute(page, owner_id, name, kind, cx, cy):
    aid = f"A_{owner_id[2:]}_{name}"
    value = PARTIAL_KEY.format(name) if kind == "partial key" else name
    page.vertex(aid, value, S_ATTR + S_ATTR_KIND.get(kind, ""), cx, cy, attr_w(name), ATTR_H, "ellipse")
    page.edge("Y" + aid[1:], aid, owner_id, S_EDGE)
    return aid


def place_attributes(page, groups):
    """Đặt mọi thuộc tính, trả về danh sách thuộc tính không tìm được chỗ."""
    scene = page.scene
    failed = []
    anchors = [s for s in scene.shapes.values() if s.id[0] in "ERC"]
    # Chủ nhiều thuộc tính được đặt trước vì cần nhiều chỗ nhất.
    for owner, oid, items in sorted(groups, key=lambda g: -len(g[2])):
        own = scene.shapes[oid]
        # Thứ tự đặt: thuộc tính phức hợp (để còn chỗ cho thành phần ở vòng ngoài), khóa
        # (ưu tiên phía trên), rồi các thuộc tính còn lại từ rộng đến hẹp.
        ordered = sorted(items, key=lambda i: (not i[2], "key" not in i[1], -attr_w(i[0])))
        for name, kind, comps in ordered:
            found = find_slot(scene, own, attr_w(name), anchors, prefer_top="key" in kind)
            if not found:
                failed.append(f"{owner}.{name}")
                continue
            aid = add_attribute(page, oid, name, kind, *found[1:])
            for comp in comps:
                comp_owner = scene.shapes[aid]
                found = find_slot(scene, comp_owner, attr_w(comp), anchors + [comp_owner])
                if not found:
                    failed.append(f"{owner}.{name}.{comp}")
                    continue
                add_attribute(page, aid, comp, "component", *found[1:])
    return failed


def main():
    d_ent, d_attr, d_rel, _, d_spec = load_dict()
    missing = [n for n in d_ent if n not in ENT_POS]
    if missing:
        sys.exit(f"Chưa có vị trí cho: {', '.join(missing)}")
    full = Page("EERD", "eerd")
    build_frame(full, d_ent, d_rel, d_spec, scale=True)
    failed = place_attributes(full, attribute_groups(d_ent, d_rel, d_attr))
    frame = Page("Frame", "frame")
    build_frame(frame, d_ent, d_rel, d_spec, scale=False)

    mxfile = ET.Element("mxfile", host="Electron", pages="2")
    mxfile.append(full.diagram)
    mxfile.append(frame.diagram)
    ET.indent(mxfile)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(mxfile).write(OUT, encoding="utf-8", xml_declaration=False)
    problems = full.scene.problems()
    print(f"Đã ghi {OUT.relative_to(ROOT)}; trang EERD có {len(problems)} chỗ chồng lấn")
    for p in problems:
        print("  " + p)
    if failed:
        print(f"{len(failed)} thuộc tính không tìm được chỗ, giãn khung hoặc dời thực thể: {', '.join(failed)}")
    if failed or problems:
        sys.exit(1)


if __name__ == "__main__":
    main()
