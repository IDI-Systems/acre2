"""
Mesh building for the relay stations (runs inside Blender, but the builders are plain Python).

Axes while building: x = the viewer's right when looking at the front, y = depth (the front faces -y), z = up, metres.
to_arma() turns that into Object Builder's axes (the front faces +z, like vectorDir).

An Item is a group of faces that is unwrapped and baked once (a cabinet, a door, a tray, a radio). Models are put
together from items; an item used several times shares its place in the texture.
"""

import math

from mathutils import Matrix, Vector

# material names -> index, written into the bake's material map (textures.py reads it)
MATS = ["paint", "plate", "black", "galv", "dark", "rubber", "white", "lcd", "radio_olive", "radio_dark", "cable",
        "plastic", "panel", "keys", "radio_green", "radio_black", "liner", "alu", "yellow"]


class Item:
    def __init__(self, name, atlas, density=1.0):
        self.name, self.atlas, self.density = name, atlas, density
        self.v, self.f, self.mat, self.smooth, self.lod, self.low = [], [], [], [], [], []
        self.uv = None          # per face: [(u, v), ...]
        self.subs = []          # (item, matrix, last lod)
        self.prints = []        # (text, matrix, size, align)
        self.touch = []         # (point, radius): where hands wear and polish it
        self.splash = None      # (z, height): mud from the ground up to there
        self.xf = Matrix()
        self.lods = {}          # lod -> (verts, faces, uvs, smooth), filled by the build

    # ---- plumbing
    def at(self, loc=(0, 0, 0), rot=(0, 0, 0)):
        """Context: everything added inside is moved by loc and turned by rot (degrees, x then y then z)."""
        return _At(self, Matrix.Translation(loc) @ _rot(rot))

    def add(self, verts, faces, mat, smooth=False, lod=1, low=None):
        """lod: the last visual LOD the faces show up in (1 = only close up); a list gives one per face.
        low: per face the corner points it gets in LOD 2 and above (the box without its chamfers), or None."""
        o = len(self.v)
        self.v += [self.xf @ Vector(p) for p in verts]
        for i, f in enumerate(faces):
            self.f.append([o + k for k in f])
            self.mat.append(MATS.index(mat))
            self.smooth.append(smooth[i] if isinstance(smooth, list) else smooth)
            self.lod.append(lod[i] if isinstance(lod, list) else lod)
            self.low.append([self.xf @ Vector(p) for p in low[i]] if low and low[i] else None)

    def quad(self, pts, toward, mat, lod=1, low=None):
        p = [Vector(q) for q in pts]
        low = list(low) if low else None
        if (p[1] - p[0]).cross(p[2] - p[0]).dot(Vector(toward)) < 0:
            p.reverse()
            if low:
                low.reverse()
        self.add(p, [list(range(len(p)))], mat, False, lod, [low])

    def use(self, item, loc=(0, 0, 0), rot=(0, 0, 0), lod=1):
        self.subs.append((item, self.xf @ Matrix.Translation(loc) @ _rot(rot), lod))

    def hands(self, loc, r=.05):
        self.touch.append((tuple(self.xf @ Vector(loc)), r))

    def text(self, s, loc, size, rot=(90, 0, 0), align="CENTER"):
        """Printed text, its baseline centre at loc. Default: readable on a face that looks to -y."""
        self.prints.append((s, self.xf @ Matrix.Translation(loc) @ _rot(rot), size, align))

    # ---- shapes
    def ticks(self, loc, r, n=11, span=270, size=.007):
        """Scale marks around a knob on a face that looks to -y."""
        for k in range(n):
            a = -span / 2 + span * k / (n - 1)
            q = math.radians(a)
            self.text("I", (loc[0] + r * math.sin(q), loc[1], loc[2] + r * math.cos(q)), size * (1.25 if k % 5 == 0 else .8), (90, a, 0))

    def box(self, size, loc, mat, bev=0.0, rot=(0, 0, 0), skip=(), lod=1):
        """A box with chamfered edges. skip: faces to leave out ('+x', '-z', ...), their chamfers stay."""
        hx, hy, hz = (s / 2 for s in size)
        h = (hx, hy, hz)
        m = Matrix.Translation(loc) @ _rot(rot)
        b = min(bev, min(size) * 0.45)
        with _At(self, m):
            if b <= 0:
                for ax in range(3):
                    for s in (-1, 1):
                        if ("+" if s > 0 else "-") + "xyz"[ax] in skip:
                            continue
                        a1, a2 = [k for k in range(3) if k != ax]
                        pts = []
                        for c1, c2 in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                            q = [0, 0, 0]
                            q[ax], q[a1], q[a2] = s * h[ax], c1 * h[a1], c2 * h[a2]
                            pts.append(q)
                        n = [0, 0, 0]
                        n[ax] = s
                        self.quad(pts, n, mat, lod)
                return
            # welded: one point per corner and face
            idx, verts = {}, []
            for sx in (-1, 1):
                for sy in (-1, 1):
                    for sz in (-1, 1):
                        c = (sx, sy, sz)
                        for ax in range(3):
                            idx[c, ax] = len(verts)
                            verts.append(tuple(c[k] * (h[k] if k == ax else h[k] - b) for k in range(3)))
            faces, lods, lows = [], [], []

            def face(ids, n, main=False):
                p = [Vector(verts[i]) for i in ids]
                if (p[1] - p[0]).cross(p[2] - p[0]).dot(Vector(n)) < 0:
                    ids = ids[::-1]
                faces.append(list(ids))
                lods.append(lod if main else 1)
                lows.append([tuple(math.copysign(h[k], verts[i][k]) for k in range(3)) for i in ids] if main else None)

            for ax in range(3):
                a1, a2 = [k for k in range(3) if k != ax]
                for s in (-1, 1):
                    if ("+" if s > 0 else "-") + "xyz"[ax] in skip:
                        continue
                    ids = []
                    for c1, c2 in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                        c = [0, 0, 0]
                        c[ax], c[a1], c[a2] = s, c1, c2
                        ids.append(idx[tuple(c), ax])
                    n = [0, 0, 0]
                    n[ax] = s
                    face(ids, n, True)
                # chamfers along this axis
                for c1 in (-1, 1):
                    for c2 in (-1, 1):
                        lo, hi = [0, 0, 0], [0, 0, 0]
                        lo[ax], hi[ax] = -1, 1
                        for c in (lo, hi):
                            c[a1], c[a2] = c1, c2
                        n = [0, 0, 0]
                        n[a1], n[a2] = c1, c2
                        face([idx[tuple(lo), a1], idx[tuple(hi), a1], idx[tuple(hi), a2], idx[tuple(lo), a2]], n)
            for sx in (-1, 1):
                for sy in (-1, 1):
                    for sz in (-1, 1):
                        face([idx[(sx, sy, sz), k] for k in range(3)], (sx, sy, sz))
            self.add(verts, faces, mat, False, lods, lows)

    def hollow(self, size, rim, depth, loc, mat, inner, bev=0.003, lod=3, skip_inner=()):
        """A box that is open to the front (-y): a rim around the opening, walls going in by depth, a back wall.
        loc: centre of the front's lower edge. inner: the inside's material."""
        w, d, h = size
        with self.at(loc):
            with self.at((0, d / 2, h / 2)):
                self.box(size, (0, 0, 0), mat, bev, skip=("-y",), lod=lod)
            x1, z0, z1 = w / 2 - bev, bev, h - bev
            xi, zi0, zi1 = w / 2 - rim, rim, h - rim
            o = [(-x1, 0, z0), (x1, 0, z0), (x1, 0, z1), (-x1, 0, z1)]
            i = [(-xi, 0, zi0), (xi, 0, zi0), (xi, 0, zi1), (-xi, 0, zi1)]
            b = [(p[0], depth, p[2]) for p in i]
            g = [(-w / 2, 0, 0), (w / 2, 0, 0), (w / 2, 0, h), (-w / 2, 0, h)]
            for k, n in enumerate(((0, 0, 1), (-1, 0, 0), (0, 0, -1), (1, 0, 0))):
                j = (k + 1) % 4
                self.quad([o[k], o[j], i[j], i[k]], (0, -1, 0), mat, lod, [g[k], g[j], i[j], i[k]])
                if k not in skip_inner:
                    self.quad([i[k], i[j], b[j], b[k]], n, inner, lod)
            self.quad(b, (0, -1, 0), inner, lod)

    def cyl(self, r, h, loc, mat, axis="z", n=12, r2=None, caps="+-", lod=1, rot=None):
        """A cylinder or cone (r at the start, r2 at the end), centred on loc, smooth sides. axis '-y' ends at the
        front. caps: '+' at the end, '-' at the start."""
        r2 = r if r2 is None else r2
        rr = rot or {"z": (0, 0, 0), "-z": (180, 0, 0), "y": (-90, 0, 0), "-y": (90, 0, 0), "x": (0, 90, 0),
                     "-x": (0, -90, 0)}[axis]
        with self.at(loc, rr):
            v = [(r * math.cos(2 * math.pi * (k + .5) / n), r * math.sin(2 * math.pi * (k + .5) / n), -h / 2) for k in range(n)]
            v += [(r2 * math.cos(2 * math.pi * (k + .5) / n), r2 * math.sin(2 * math.pi * (k + .5) / n), h / 2) for k in range(n)]
            f = [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)]
            s = [True] * n
            if "+" in caps:
                f.append([n + k for k in range(n)])
                s.append(False)
            if "-" in caps:
                f.append([n - 1 - k for k in range(n)])
                s.append(False)
            self.add(v, f, mat, s, lod)

    def tube(self, pts, r, mat, sides=6, steps=4, lod=1, caps=False):
        """A round tube along a smooth curve through pts."""
        p = [Vector(q) for q in pts]
        if steps > 1:
            e = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
            path = []
            for k in range(1, len(e) - 2):
                a, b, c, d = e[k - 1:k + 3]
                for s in range(steps):
                    t = s / steps
                    path.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
            path.append(p[-1])
        else:
            path = p
        tan = [(path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized() for k in range(len(path))]
        up = Vector((0, 0, 1)) if abs(tan[0].z) < .9 else Vector((1, 0, 0))
        n0 = tan[0].cross(up).normalized()
        v, f, s = [], [], []
        for k, q in enumerate(path):
            n0 = (n0 - tan[k] * n0.dot(tan[k])).normalized()
            b0 = tan[k].cross(n0)
            for j in range(sides):
                a = 2 * math.pi * j / sides
                v.append(q + (n0 * math.cos(a) + b0 * math.sin(a)) * r)
        for k in range(len(path) - 1):
            for j in range(sides):
                i = (j + 1) % sides
                f.append([k * sides + j, k * sides + i, (k + 1) * sides + i, (k + 1) * sides + j])
                s.append(True)
        if caps:
            f += [[sides - 1 - j for j in range(sides)], [(len(path) - 1) * sides + j for j in range(sides)]]
            s += [False, False]
        self.add(v, f, mat, s, lod)

    def loft(self, loops, mat, start=False, end=False, smooth=True, lod=3):
        """Joins loops of points (same count, counter-clockwise seen from where the loops go to)."""
        n = len(loops[0])
        v = [q for lp in loops for q in lp]
        f = [[a * n + k, a * n + (k + 1) % n, (a + 1) * n + (k + 1) % n, (a + 1) * n + k] for a in range(len(loops) - 1) for k in range(n)]
        s = [smooth] * len(f)
        if start:
            f.append(list(range(n))[::-1])
            s.append(False)
        if end:
            f.append([(len(loops) - 1) * n + k for k in range(n)])
            s.append(False)
        self.add(v, f, mat, s, lod)

    def prism(self, pts, z0, z1, mat, lod=1):
        """A convex outline (x, y), extruded from z0 to z1."""
        if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1])) < 0:
            pts = pts[::-1]
        self.loft([[(x, y, z) for x, y in pts] for z in (z0, z1)], mat, True, True, False, lod)


class _At:
    def __init__(self, item, m):
        self.item, self.m = item, m

    def __enter__(self):
        self.old = self.item.xf
        self.item.xf = self.old @ self.m
        return self.item

    def __exit__(self, *a):
        self.item.xf = self.old


def _rot(r):
    return Matrix.Rotation(math.radians(r[2]), 4, "Z") @ Matrix.Rotation(math.radians(r[1]), 4, "Y") @ Matrix.Rotation(math.radians(r[0]), 4, "X")


def place(loc=(0, 0, 0), rot=(0, 0, 0)):
    return Matrix.Translation(loc) @ _rot(rot)


def rrect(w, d, r, z, n=3):
    """A rounded rectangle around the origin at height z, counter-clockwise seen from above."""
    p = []
    for cx, cy, a0 in ((w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90), (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            p.append((cx + r * math.cos(a), cy + r * math.sin(a), z))
    return p


def to_arma(p):
    return (-p[0], p[2], -p[1])
