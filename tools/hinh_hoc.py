"""Hình học phẳng cho EERD: hình, đoạn thẳng và phép thử chồng lấn.

Dùng chung cho tools/ve_eerd.py (đặt thuộc tính sao cho không đè lên gì) và cho
chế độ eerd của tools/kiem_tra_nhat_quan.py (soát file .drawio đã sinh). Mọi hình
trên EERD đều lồi, nên phép thử chồng lấn dùng định lý trục tách (SAT).
"""
import math

ELLIPSE_SIDES = 20


class Shape:
    """Một hình trên trang: rect, rhombus hoặc ellipse, xác định bằng tâm và kích thước."""

    def __init__(self, sid, kind, cx, cy, w, h):
        self.id, self.kind, self.cx, self.cy, self.w, self.h = sid, kind, cx, cy, w, h

    @property
    def center(self):
        return self.cx, self.cy

    def bbox(self, pad=0):
        return (self.cx - self.w / 2 - pad, self.cy - self.h / 2 - pad,
                self.cx + self.w / 2 + pad, self.cy + self.h / 2 + pad)

    def polygon(self, pad=0):
        a, b = self.w / 2 + pad, self.h / 2 + pad
        if self.kind == "rect":
            return [(self.cx - a, self.cy - b), (self.cx + a, self.cy - b),
                    (self.cx + a, self.cy + b), (self.cx - a, self.cy + b)]
        if self.kind == "rhombus":
            return [(self.cx, self.cy - b), (self.cx + a, self.cy), (self.cx, self.cy + b), (self.cx - a, self.cy)]
        return [(self.cx + a * math.cos(2 * math.pi * i / ELLIPSE_SIDES),
                 self.cy + b * math.sin(2 * math.pi * i / ELLIPSE_SIDES)) for i in range(ELLIPSE_SIDES)]

    def boundary_toward(self, px, py):
        """Điểm trên chu vi theo hướng từ tâm tới (px, py), như draw.io nối cạnh thẳng."""
        dx, dy = px - self.cx, py - self.cy
        n = math.hypot(dx, dy)
        if n == 0:
            return self.center
        ux, uy = dx / n, dy / n
        a, b = self.w / 2, self.h / 2
        if self.kind == "rect":
            t = min(a / abs(ux) if ux else math.inf, b / abs(uy) if uy else math.inf)
        elif self.kind == "rhombus":
            t = 1 / (abs(ux) / a + abs(uy) / b)
        else:
            t = 1 / math.sqrt((ux / a) ** 2 + (uy / b) ** 2)
        return self.cx + ux * t, self.cy + uy * t

    def anchor(self, rx, ry):
        """Điểm (rx, ry) theo tọa độ tương đối 0 đến 1 của khung bao, như exitX, exitY của draw.io."""
        return self.cx - self.w / 2 + rx * self.w, self.cy - self.h / 2 + ry * self.h


def box(sid, cx, cy, w, h):
    return Shape(sid, "rect", cx, cy, w, h)


def bbox_overlap(a, b):
    return a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]


def _axes(points):
    if len(points) == 2:
        (x1, y1), (x2, y2) = points
        dx, dy = x2 - x1, y2 - y1
        return [(-dy, dx), (dx, dy)]
    out = []
    for i, (x1, y1) in enumerate(points):
        x2, y2 = points[(i + 1) % len(points)]
        out.append((-(y2 - y1), x2 - x1))
    return out


def convex_overlap(p, q, eps=0.5):
    """True nếu hai hình lồi (hoặc đoạn thẳng, khi chỉ có hai điểm) lấn vào nhau quá eps."""
    for ax, ay in _axes(p) + _axes(q):
        n = math.hypot(ax, ay)
        if n == 0:
            continue
        ax, ay = ax / n, ay / n
        pp = [x * ax + y * ay for x, y in p]
        qq = [x * ax + y * ay for x, y in q]
        if max(pp) - eps <= min(qq) or max(qq) - eps <= min(pp):
            return False
    return True


def seg_bbox(p1, p2, pad=0):
    return min(p1[0], p2[0]) - pad, min(p1[1], p2[1]) - pad, max(p1[0], p2[0]) + pad, max(p1[1], p2[1]) + pad


def dist_point_bbox(px, py, b):
    dx = max(b[0] - px, 0, px - b[2])
    dy = max(b[1] - py, 0, py - b[3])
    return math.hypot(dx, dy)


def point_on_polyline(points, t):
    """Điểm ở vị trí t (0 đến 1) theo chiều dài đường gấp khúc."""
    lens = [math.dist(points[i], points[i + 1]) for i in range(len(points) - 1)]
    goal = t * sum(lens)
    for i, seg in enumerate(lens):
        if goal <= seg or i == len(lens) - 1:
            f = goal / seg if seg else 0
            (x1, y1), (x2, y2) = points[i], points[i + 1]
            return x1 + (x2 - x1) * f, y1 + (y2 - y1) * f
        goal -= seg
    return points[-1]


class Scene:
    """Tập các hình, đoạn nối và nhãn của một trang, dùng để tìm chỗ chồng lấn."""

    SHAPE_PAD = 6    # khoảng trống tối thiểu giữa hai hình
    LINE_PAD = 3     # khoảng trống tối thiểu giữa một nét và một hình không phải hai đầu của nó

    def __init__(self):
        self.shapes = {}
        self.segments = []   # (id, p1, p2, frozenset id hai đầu)
        self.labels = []     # (id, Shape, id cạnh mang nhãn)

    def add_shape(self, s):
        self.shapes[s.id] = s

    def add_segment(self, sid, a, b, p1=None, p2=None):
        """Nối hình a với hình b. Không có p1, p2 thì nối tâm tới tâm và cắt ở chu vi."""
        sa, sb = self.shapes[a], self.shapes[b]
        p1 = p1 or sa.boundary_toward(*sb.center)
        p2 = p2 or sb.boundary_toward(*sa.center)
        self.segments.append((sid, p1, p2, frozenset((a, b))))
        return p1, p2

    def add_label(self, lid, shape, edge_id):
        self.labels.append((lid, shape, edge_id))

    def near(self, area):
        """Bản sao chỉ giữ những gì chạm vùng area, để phép thử chạy nhanh hơn."""
        sub = Scene()
        sub.shapes = {k: s for k, s in self.shapes.items() if bbox_overlap(s.bbox(), area)}
        sub.segments = [g for g in self.segments if bbox_overlap(seg_bbox(g[1], g[2]), area)]
        sub.labels = [l for l in self.labels if bbox_overlap(l[1].bbox(), area)]
        return sub

    # Phép thử dùng cho cả việc đặt thuộc tính lẫn việc soát file.

    def shape_free(self, s, ignore=()):
        """Hình s không đè lên hình, nét hay nhãn nào khác."""
        bb = s.bbox(self.SHAPE_PAD)
        poly = s.polygon(self.SHAPE_PAD)
        for o in self.shapes.values():
            if o.id in ignore or o.id == s.id:
                continue
            if bbox_overlap(bb, o.bbox()) and convex_overlap(poly, o.polygon()):
                return False
        bb, poly = s.bbox(self.LINE_PAD), s.polygon(self.LINE_PAD)
        for sid, p1, p2, ends in self.segments:
            if s.id in ends:
                continue
            if bbox_overlap(bb, seg_bbox(p1, p2)) and convex_overlap(poly, [p1, p2]):
                return False
        for lid, lab, _ in self.labels:
            if bbox_overlap(bb, lab.bbox()) and convex_overlap(poly, lab.polygon()):
                return False
        return True

    def segment_free(self, p1, p2, ends):
        """Đoạn p1 p2 nối hai hình ends không cắt nét khác, không xuyên hình hay nhãn khác."""
        sb = seg_bbox(p1, p2)
        seg = [p1, p2]
        for o in self.shapes.values():
            if o.id in ends:
                continue
            if bbox_overlap(sb, o.bbox(self.LINE_PAD)) and convex_overlap(seg, o.polygon(self.LINE_PAD)):
                return False
        for sid, q1, q2, other in self.segments:
            if ends & other:
                continue
            if bbox_overlap(sb, seg_bbox(q1, q2)) and convex_overlap(seg, [q1, q2], eps=0):
                return False
        for lid, lab, _ in self.labels:
            if bbox_overlap(sb, lab.bbox()) and convex_overlap(seg, lab.polygon()):
                return False
        return True

    def problems(self):
        """Liệt kê mọi chỗ chồng lấn trên trang, dùng khi soát file."""
        out = []
        shapes = list(self.shapes.values())
        for i, a in enumerate(shapes):
            for b in shapes[i + 1:]:
                if bbox_overlap(a.bbox(2), b.bbox(2)) and convex_overlap(a.polygon(2), b.polygon(2)):
                    out.append(f"hình {a.id} đè lên hình {b.id}")
        for sid, p1, p2, ends in self.segments:
            sb, seg = seg_bbox(p1, p2), [p1, p2]
            for o in shapes:
                if o.id not in ends and bbox_overlap(sb, o.bbox()) and convex_overlap(seg, o.polygon(), eps=1):
                    out.append(f"nét {sid} xuyên qua hình {o.id}")
        for i, (sa, a1, a2, ea) in enumerate(self.segments):
            for sb_, b1, b2, eb in self.segments[i + 1:]:
                if ea & eb:
                    continue
                if bbox_overlap(seg_bbox(a1, a2), seg_bbox(b1, b2)) and convex_overlap([a1, a2], [b1, b2], eps=0):
                    out.append(f"nét {sa} cắt nét {sb_}")
        for lid, lab, edge in self.labels:
            for o in shapes:
                if bbox_overlap(lab.bbox(), o.bbox()) and convex_overlap(lab.polygon(), o.polygon()):
                    out.append(f"nhãn {lid} đè lên hình {o.id}")
            for sid, p1, p2, ends in self.segments:
                if sid != edge and bbox_overlap(lab.bbox(), seg_bbox(p1, p2)) and convex_overlap(lab.polygon(), [p1, p2]):
                    out.append(f"nhãn {lid} đè lên nét {sid}")
        return out
