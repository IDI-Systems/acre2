"""
Builds the models of the relay stations (see relay_stations.py, which runs this in Blender):

    blender -b --factory-startup --python tools/models/relay_stations/build.py -- <data dir> <work dir> [--bake]

Writes <data dir>/<model>.p3d and model.cfg. With --bake also <work dir>/<atlas>_*.npy: what textures.py paints from
(ambient occlusion, edges, noise, material map, print, normals). Bake again after every change of a shape: the texture
layout is made new from the items each time. --bake <atlas> ... bakes only these.
"""

import json
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.geometry import normal as face_normal

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mlod  # noqa: E402
import parts  # noqa: E402
import stations  # noqa: E402
from geo import MATS, to_arma  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1:]
DATA, WORK = (os.path.abspath(p) for p in argv[:2])
BAKE = argv[argv.index("--bake") + 1:] or None if "--bake" in argv else []      # None: all
PREFIX = "idi\\acre\\addons\\sys_station\\data\\"
FONT = r"C:\Windows\Fonts\bahnschrift.ttf"
# texture size, default texture and material of each atlas; the atlas' name is also its selection
ATLAS = {
    "cabinet": (2048, "utility_rack_gray_light_co.paa", "utility_rack_light.rvmat"),
    "radios": (1024, "radios_co.paa", "radios.rvmat"),
    "box": (1024, "box_co.paa", "box.rvmat"),
    "desk": (2048, "desk_station_gray_light_co.paa", "desk_station_light.rvmat"),
    "case": (2048, "portable_station_olive_light_co.paa", "portable_station_light.rvmat"),
}
# not painted: one colour. The wire looks like ACRE2's rope (sys_core/data/wire.p3d)
PLAIN = {
    "lamp": ("#(argb,8,8,3)color(0.45,0.7,0.12,1.0,CO)", PREFIX + "lamp_on.rvmat"),
    "wire": ("#(argb,8,8,3)color(0.009,0.009,0.009,1.0,co)", ""),
}
LODS = ((1, 1.0), (2, 2.0), (3, 4.0))
ANGLE = np.cos(np.radians(42))     # smooth faces that meet at less than this are shaded round
SPACING = 3.0
GAP = 4             # pixels between two islands of the texture


def normals(it):
    return [face_normal([it.v[i] for i in f[:4]]) for f in it.f]


# ---------- unwrap ----------

def share_texture():
    """The cabinet's sizes share their texture: every face of the sizes 1 to 4 takes its place in the texture from size 5
    (it.share: per face None or (item, face, how far along each edge)). A face that size 5 has too, only higher or lower, is
    taken as it is; one that is only longer there takes its lower or upper part. The big painted walls that are seen from
    outside keep a place of their own, so that their dirt and shadows fit."""
    for part in ("body", "door", "bracket", "post"):
        ref = parts.items[f"cabinet_5_{part}"]
        same, longer = {}, {}

        def keys(it, i):
            p = [it.v[k] for k in it.f[i]]
            xy = (it.mat[i], it.smooth[i]) + tuple((round(q.x, 4), round(q.y, 4)) for q in p)
            return p, xy, xy + tuple(round(q.z - p[0].z, 4) for q in p)
        for i in range(len(ref.f)):
            p, xy, full = keys(ref, i)
            same.setdefault(full, []).append((i, p))
            longer.setdefault(xy, []).append((i, p))
        for n in range(1, 5):
            it = parts.items[f"cabinet_{n}_{part}"]
            w, d, h, _ = parts.CABINETS[n]
            top = parts.CABINETS[5][2] - h
            it.share = []
            for i in range(len(it.f)):
                p, xy, full = keys(it, i)
                outer = part == "body" and (all(abs(abs(q.x) - w / 2) < 1e-4 for q in p) or all(abs(q.y - d) < 1e-4 for q in p)) or \
                    part == "door" and all(abs(q.y + .015) < 1e-4 for q in p)
                if outer and max(q.z for q in p) - min(q.z for q in p) > .3:
                    it.share.append(None)
                    continue
                best = None
                if full in same:
                    def off(c):
                        dz = c[1][0].z - p[0].z
                        return min(abs(dz), abs(dz - top))
                    best = (ref, min(same[full], key=off)[0], [None] * len(p))
                for j, r in longer.get(xy, []) if not best else []:
                    up = [b.z - a.z for a, b in zip(p, r)]
                    for fixed, free in ((0, top), (top, 0)):
                        if not all(min(abs(u - fixed), abs(u - free)) < 1e-4 for u in up):
                            continue
                        part_of = []
                        for k, u in enumerate(up):
                            other = [q for q in range(len(r)) if q != k and abs(up[q] - fixed) < 1e-4 and (r[q] - r[k]).xy.length < 1e-4]
                            if abs(u - fixed) < 1e-4:
                                part_of.append(None)
                            elif other:
                                q = other[0]
                                part_of.append((q, (p[k].z - p[q].z) / (r[k].z - r[q].z)))
                        if len(part_of) == len(p) and not best:
                            best = (ref, j, part_of)
                it.share.append(best)


def shared_uv(src, face, part_of):
    uv = src.uv[face]
    out = []
    for k, c in enumerate(part_of):
        if c:
            q, t = c
            out.append(tuple(a + (b - a) * t for a, b in zip(uv[q], uv[k])))
        else:
            out.append(uv[k])
    return out


def face_density(it, i):
    """Less texture for what is hardly seen: the cabinets' inside walls and their back."""
    if not it.name.startswith("cabinet_") or not it.name.endswith(("_body", "_door")):
        return it.density
    p = [it.v[k] for k in it.f[i]]
    w, d, h, _ = parts.CABINETS[int(it.name.split("_")[1])]
    if it.name.endswith("_door"):
        return it.density * (.7 if all(q.y > .004 for q in p) else 1)
    inside = all(abs(q.x) < w / 2 - .02 and q.y < d - .011 and .02 < q.z < h - .02 for q in p)
    back = all(abs(q.y - d) < 1e-4 for q in p)
    under = all(q.z < .004 for q in p)
    return it.density * (.7 if inside or back or under else 1)


def islands(me, uv, place):
    """The connected pieces of the UV map, as lists of face numbers."""
    up = list(range(len(me.polygons)))

    def find(a):
        while up[a] != a:
            up[a] = up[up[a]]
            a = up[a]
        return a
    at = {}
    for p in me.polygons:
        if place[p.index]:
            for k in p.loop_indices:
                key = (me.loops[k].vertex_index, round(float(uv[k, 0]), 5), round(float(uv[k, 1]), 5))
                if key in at:
                    up[find(p.index)] = find(at[key])
                else:
                    at[key] = p.index
    out = {}
    for p in me.polygons:
        if place[p.index]:
            out.setdefault(find(p.index), []).append(p.index)
    return list(out.values())


def fit(sizes, side):
    """Places rectangles (width, height) in a square, or returns None: the free rectangles that are left over are kept, and
    each piece goes where the shorter side fits best (largest pieces first)."""
    free, out = [(0, 0, side, side)], [None] * len(sizes)
    for i in sorted(range(len(sizes)), key=lambda k: (-max(sizes[k]), -min(sizes[k]))):
        best = None
        for turned in (False, True):
            w, h = sizes[i][::-1] if turned else sizes[i]
            for x, y, fw, fh in free:
                if w <= fw and h <= fh:
                    k = (min(fw - w, fh - h), max(fw - w, fh - h))
                    if best is None or k < best[0]:
                        best = k, x, y, w, h, turned
        if best is None:
            return None
        _, x, y, w, h, turned = best
        out[i] = x, y, turned
        new, kept = [], []
        for r in free:
            rx, ry, rw, rh = r
            if x >= rx + rw or x + w <= rx or y >= ry + rh or y + h <= ry:
                kept.append(r)
                continue
            if x > rx:
                new.append((rx, ry, x - rx, rh))
            if x + w < rx + rw:
                new.append((x + w, ry, rx + rw - x - w, rh))
            if y > ry:
                new.append((rx, ry, rw, y - ry))
            if y + h < ry + rh:
                new.append((rx, y + h, rw, ry + rh - y - h))

        def inside(a, b):
            return a[0] >= b[0] and a[1] >= b[1] and a[0] + a[2] <= b[0] + b[2] and a[1] + a[3] <= b[1] + b[3]
        new = [r for r in set(new) if r[2] > GAP and r[3] > GAP]
        new = [r for r in new if not any(inside(r, q) for q in kept) and not any(q != r and inside(r, q) for q in new)]
        free = kept + new
    return out


def pack(me, uv, place, side):
    """Puts the islands into the texture as large as they fit. Blender's own packing leaves half of it empty here."""
    isl = [np.concatenate([np.arange(me.polygons[i].loop_start, me.polygons[i].loop_start + me.polygons[i].loop_total) for i in x])
           for x in islands(me, uv, place)]
    lo = [uv[k].min(0) for k in isl]
    ext = [uv[k].max(0) - a for k, a in zip(isl, lo)]
    good, small, large = None, 0, None
    scale = side * (.8 / sum(float(e.prod()) for e in ext)) ** .5
    for _ in range(12):
        got = fit([tuple(int(np.ceil(c * scale)) + GAP for c in e) for e in ext], side)
        if got:
            good, small = (got, scale), scale
        else:
            large = scale
        scale = (small + large) / 2 if small and large else scale * (1.1 if got else .9)
        if small and large and large / small < 1.004:
            break
    got, scale = good
    uv = uv.copy()
    for k, a, e, (x, y, turned) in zip(isl, lo, ext, got):
        q = (uv[k] - a) * scale
        if turned:
            q = np.stack([e[1] * scale - q[:, 1], q[:, 0]], -1)
        uv[k] = (q + (x + GAP / 2, y + GAP / 2)) / side
    return uv


def atlas_object(name, its):
    """All items of one atlas as one object, next to each other, with a UV map; the UVs go back into the items."""
    verts, faces, mats, smooth, owner, place, dens = [], [], [], [], [], [], []
    for n, it in enumerate(its):
        o, shift = len(verts), Vector((n * SPACING, 0, 0))
        verts += [p + shift for p in it.v]
        faces += [[o + k for k in f] for f in it.f]
        mats += it.mat
        smooth += it.smooth
        owner += [n] * len(it.f)
        place += [s is None for s in getattr(it, "share", None) or [None] * len(it.f)]
        dens += [face_density(it, i) for i in range(len(it.f))]
    place = np.array(place)
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    for m in MATS:
        me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
    me.polygons.foreach_set("material_index", mats)
    me.polygons.foreach_set("use_smooth", smooth)
    me.update()
    me.set_sharp_from_angle(angle=np.radians(42))
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    me.uv_layers.new(name="uv")

    def edit():      # with only the faces selected that get a place of their own
        me.vertices.foreach_set("select", np.zeros(len(me.vertices), bool))
        me.edges.foreach_set("select", np.zeros(len(me.edges), bool))
        me.polygons.foreach_set("select", place)
        bpy.context.scene.tool_settings.mesh_select_mode = (False, False, True)
        bpy.ops.object.mode_set(mode="EDIT")
    edit()
    bpy.ops.uv.smart_project(angle_limit=np.radians(60), island_margin=0.0, area_weight=0.0)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode="OBJECT")
    uv = np.empty(len(me.loops) * 2, "f")
    me.uv_layers[0].data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 2)
    for p in me.polygons:
        uv[p.loop_start:p.loop_start + p.loop_total] *= dens[p.index]
    me.uv_layers[0].data.foreach_set("uv", uv.ravel())
    uv = pack(me, uv, place, ATLAS[name][0])
    for it in its:
        it.uv = []
    area3 = area2 = 0
    for p in me.polygons:
        q = uv[p.loop_start:p.loop_start + p.loop_total]
        its[owner[p.index]].uv.append([tuple(map(float, c)) for c in q])
        if not place[p.index]:
            continue
        area3 += p.area * (dens[p.index] / its[owner[p.index]].density) ** 2
        area2 += abs(np.dot(q[:, 0], np.roll(q[:, 1], 1)) - np.dot(q[:, 1], np.roll(q[:, 0], 1))) / 2
    for it in its:
        for i, s in enumerate(getattr(it, "share", None) or ()):
            if s:
                it.uv[i] = shared_uv(*s)
    # what has no place of its own still throws its shadow in the bake, but must not be painted: outside of the picture
    for p in me.polygons:
        if not place[p.index]:
            uv[p.loop_start:p.loop_start + p.loop_total] = -5
    me.uv_layers[0].data.foreach_set("uv", uv.ravel())
    uv = uv[np.repeat(place, [p.loop_total for p in me.polygons])]
    print(f"ATLAS {name}: {len(its)} items, {len(faces)} faces, {area3:.2f} m2, {area2 * 100:.0f}% used, "
          f"{ATLAS[name][0] * (area2 / area3) ** .5:.0f} px/m, uv {uv.min():.3f}..{uv.max():.3f}")
    return ob


# ---------- bake ----------

def nodes_of(mat):
    nt = mat.node_tree
    nt.nodes.clear()
    return nt, nt.nodes.new("ShaderNodeOutputMaterial")


def bake(ob, name, size, what, samples, dtype="f2"):
    """what(nodetree, material index) builds the emission colour's socket; None bakes AO or normals."""
    img = bpy.data.images.new(name, size, size, alpha=False, float_buffer=True)
    img.colorspace_settings.name = "Non-Color"
    for i, m in enumerate(ob.data.materials):
        m.use_nodes = True
        nt, out = nodes_of(m)
        if what in ("AO", "NORMAL"):
            s = nt.nodes.new("ShaderNodeBsdfDiffuse")
            if what == "NORMAL":
                b = nt.nodes.new("ShaderNodeBevel")
                b.samples = 8
                b.inputs["Radius"].default_value = 0.0022
                nt.links.new(b.outputs[0], s.inputs["Normal"])
        else:
            s = nt.nodes.new("ShaderNodeEmission")
            nt.links.new(what(nt, i), s.inputs["Color"])
        nt.links.new(s.outputs[0], out.inputs[0])
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = img
        nt.nodes.active = t
    sc = bpy.context.scene
    sc.cycles.samples = samples
    b = sc.render.bake
    b.margin, b.margin_type = 8, "EXTEND"
    b.use_selected_to_active = False
    b.normal_space, b.normal_r, b.normal_g, b.normal_b = "TANGENT", "POS_X", "NEG_Y", "POS_Z"
    bpy.ops.object.bake(type=what if isinstance(what, str) else "EMIT")
    return pixels(img, dtype)


def pixels(img, dtype="f2"):
    a = np.empty(img.size[0] * img.size[1] * 4, "f")
    img.pixels.foreach_get(a)
    return a.reshape(img.size[1], img.size[0], 4)[::-1, :, :3].astype(dtype)    # first row = top, like PIL


def fields_a(nt, i):
    """r: large noise, g: medium, b: fine (all in the object's space, so no seams)."""
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    c = nt.nodes.new("ShaderNodeCombineColor")
    for k, (scale, detail) in enumerate(((9, 5), (38, 5), (170, 3))):
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value, n.inputs["Detail"].default_value = scale, detail
        nt.links.new(geo.outputs["Position"], n.inputs["Vector"])
        nt.links.new(n.outputs[0], c.inputs[k])
    return c.outputs[0]


def fields_b(nt, i):
    """r: how close to an outer edge, g: scratches, b: streaks that run down."""
    c = nt.nodes.new("ShaderNodeCombineColor")
    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.inside, ao.only_local, ao.samples = True, True, 8
    ao.inputs["Distance"].default_value = 0.0035
    inv = nt.nodes.new("ShaderNodeMath")
    inv.operation = "SUBTRACT"
    inv.inputs[0].default_value = 1
    nt.links.new(ao.outputs["AO"], inv.inputs[1])
    nt.links.new(inv.outputs[0], c.inputs[0])
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    last = None
    for k, (rot, sc) in enumerate((((.3, .5, .2), (1, 1, 22)), ((.1, .9, .7), (20, 1, 1)), ((.8, .2, .4), (1, 18, 1)))):
        mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Rotation"].default_value, mp.inputs["Scale"].default_value = rot, sc
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value, n.inputs["Detail"].default_value = 17 + 5 * k, 1.5
        nt.links.new(geo.outputs["Position"], mp.inputs["Vector"])
        nt.links.new(mp.outputs[0], n.inputs["Vector"])
        if last:
            m = nt.nodes.new("ShaderNodeMath")
            m.operation = "MAXIMUM"
            nt.links.new(last, m.inputs[0])
            nt.links.new(n.outputs[0], m.inputs[1])
            last = m.outputs[0]
        else:
            last = n.outputs[0]
    nt.links.new(last, c.inputs[1])
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1, 1, .12)
    n = nt.nodes.new("ShaderNodeTexNoise")
    n.inputs["Scale"].default_value, n.inputs["Detail"].default_value = 34, 5
    nt.links.new(geo.outputs["Position"], mp.inputs["Vector"])
    nt.links.new(mp.outputs[0], n.inputs["Vector"])
    nt.links.new(n.outputs[0], c.inputs[2])
    return c.outputs[0]


def position(nt, i):
    return nt.nodes.new("ShaderNodeNewGeometry").outputs["Position"]


def fields_d(nt, i):
    """r: in a corner or next to a fitting, g: near an outer edge (wider than fields_b), b: noise for paint chips."""
    c = nt.nodes.new("ShaderNodeCombineColor")
    for k, (inside, dist) in enumerate(((False, .011), (True, .016))):
        ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
        ao.inside, ao.only_local, ao.samples = inside, inside, 8
        ao.inputs["Distance"].default_value = dist
        inv = nt.nodes.new("ShaderNodeMath")
        inv.operation = "SUBTRACT"
        inv.inputs[0].default_value = 1
        nt.links.new(ao.outputs["AO"], inv.inputs[1])
        nt.links.new(inv.outputs[0], c.inputs[k])
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    n = nt.nodes.new("ShaderNodeTexNoise")
    n.inputs["Scale"].default_value, n.inputs["Detail"].default_value, n.inputs["Roughness"].default_value = 75, 6, .62
    nt.links.new(geo.outputs["Position"], n.inputs["Vector"])
    nt.links.new(n.outputs[0], c.inputs[2])
    return c.outputs[0]


def fields_c(nt, i):
    """r: material index / 32, g: how much the face looks up (0..1), b: height above the item's origin (m)."""
    c = nt.nodes.new("ShaderNodeCombineColor")
    c.inputs[0].default_value = i / 32
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    for src, k in (("True Normal", 1), ("Position", 2)):
        s = nt.nodes.new("ShaderNodeSeparateXYZ")
        nt.links.new(geo.outputs[src], s.inputs[0])
        nt.links.new(s.outputs[2], c.inputs[k])
    return c.outputs[0]


def bake_print(ob, its, size):
    """The printed texts, baked from text objects that float just above the faces."""
    font = bpy.data.fonts.load(FONT)
    obs = []
    for n, it in enumerate(its):
        for s, m, h, align in it.prints:
            cu = bpy.data.curves.new("text", "FONT")
            cu.body, cu.size, cu.align_x, cu.align_y, cu.font = s, h * 1.35, align, "CENTER", font
            o = bpy.data.objects.new("text", cu)
            o.matrix_world = Matrix.Translation((n * SPACING, 0, 0)) @ m @ Matrix.Translation((0, 0, .0006))
            bpy.context.scene.collection.objects.link(o)
            obs.append(o)
    if not obs:
        return np.zeros((size, size), "f2")
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.convert(target="MESH")
    if len(obs) > 1:
        bpy.ops.object.join()
    tx = bpy.context.view_layer.objects.active
    tx.name = ob.name + "_print"
    m = bpy.data.materials.new("print")
    m.use_nodes = True
    nt, out = nodes_of(m)
    e = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(e.outputs[0], out.inputs[0])
    tx.data.materials.clear()
    tx.data.materials.append(m)
    img = bpy.data.images.new("print", size * 2, size * 2, alpha=False, float_buffer=True)
    img.colorspace_settings.name = "Non-Color"
    for mt in ob.data.materials:
        nt, out = nodes_of(mt)
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = img
        nt.nodes.active = t
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    sc = bpy.context.scene
    sc.cycles.samples = 4
    b = sc.render.bake
    b.use_selected_to_active, b.cage_extrusion, b.max_ray_distance, b.margin = True, .0012, .0014, 0
    bpy.ops.object.bake(type="EMIT")
    tx.hide_render = True
    a = pixels(img)[:, :, 0].astype("f")
    return a.reshape(size, 2, size, 2).mean(axis=(1, 3)).astype("f2")


def bake_atlas(ob, its):
    n, size = ob.name, ATLAS[ob.name][0]
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.scene.objects:
        o.hide_render = o is not ob
    bpy.context.scene.world.light_settings.distance = .10
    np.save(os.path.join(WORK, n + "_ao.npy"), bake(ob, "ao", size, "AO", 64)[:, :, 0])
    np.save(os.path.join(WORK, n + "_normal.npy"), bake(ob, "normal", size, "NORMAL", 8))
    with open(os.path.join(WORK, n + "_items.json"), "w") as fh:
        json.dump([dict(name=i.name, touch=i.touch, splash=i.splash) for i in its], fh)
    np.save(os.path.join(WORK, n + "_pos.npy"), bake(ob, "pos", size, position, 1, "f4"))
    for k, f, s in (("a", fields_a, 1), ("b", fields_b, 6), ("c", fields_c, 1), ("d", fields_d, 8)):
        np.save(os.path.join(WORK, f"{n}_{k}.npy"), bake(ob, k, size, f, s))
    np.save(os.path.join(WORK, n + "_print.npy"), bake_print(ob, its, size))
    print("BAKED", n)


# ---------- p3d ----------

class Lod:
    def __init__(self):
        self.points, self.psel, self.normals, self.faces = [], [], [], []
        self.nidx = {}

    def point(self, p, sels):
        self.points.append(to_arma(p))
        self.psel.append(set(sels))
        return len(self.points) - 1

    def normal(self, n):
        """Object Builder stores normals that point inwards."""
        a = to_arma(n)
        k = tuple(round(-c, 5) for c in a)
        if k not in self.nidx:
            self.nidx[k] = len(self.normals)
            self.normals.append(list(k))
        return self.nidx[k]

    def face(self, pis, ns, uvs, tex, mat, sels):
        for i in range(1, len(pis) - 1) if len(pis) > 4 else [0]:
            ix = [0, i, i + 1] if len(pis) > 4 else range(len(pis))
            self.faces.append(dict(verts=[[pis[k], ns[k], uvs[k][0], 1 - uvs[k][1]] for k in ix],
                                   spare=[[0, 0, 0.0, 0.0]] * (4 - len(ix)), flags=0, tex=tex, mat=mat,
                                   sel={s: 1 for s in sels}, uv2=None))

    def add_item(self, it, m, level, sels):
        for sub, sm, last in it.subs:
            if level <= last:
                self.add_item(sub, m @ sm, level, sels)
        keep = [i for i in range(len(it.f)) if it.lod[i] >= level]
        if not keep:
            return
        ns = normals(it)
        rot = m.to_3x3()
        sels = set(sels) | {it.atlas}
        if it.atlas in PLAIN:
            tex, mat = PLAIN[it.atlas]
        else:
            tex, mat = PREFIX + ATLAS[it.atlas][1], PREFIX + ATLAS[it.atlas][2]
        # smooth faces share their points with the smooth neighbours they meet at a small angle
        around = {}
        for i in keep:
            if it.smooth[i]:
                for v in it.f[i]:
                    around.setdefault(v, []).append(i)
        shared = {}
        for v, fs in around.items():
            groups = []
            for i in fs:
                hit = [g for g in groups if any(ns[i].dot(ns[j]) > ANGLE for j in g)]
                groups = [g for g in groups if g not in hit] + [sum(hit, []) + [i]]
            for g in groups:
                n = sum((ns[j] for j in g), Vector()).normalized()
                pi, ni = self.point(m @ it.v[v], sels), self.normal(rot @ n)
                for j in g:
                    shared[j, v] = (pi, ni)
        for i in keep:
            f, uv = it.f[i], it.uv[i] if it.uv else [(0, 0)] * len(it.f[i])
            if it.smooth[i]:
                pn = [shared[i, v] for v in f]
                self.face([p for p, _ in pn], [n for _, n in pn], uv, tex, mat, sels)
                continue
            pts = [it.v[v] for v in f]
            if level > 1 and it.low[i]:
                pts = it.low[i]     # with the chamfered face's texture, slightly stretched
            n = self.normal(rot @ ns[i])
            self.face([self.point(m @ p, sels) for p in pts], [n] * len(f), uv, tex, mat, sels)

    def box(self, size, loc, sels, axis=0, low=0, high=0):
        """low, high: how much the underside and the top rise along this axis (height per length)."""
        h = Vector(size) / 2
        idx = {}
        for x in (0, 1):
            for y in (0, 1):
                for z in (0, 1):
                    q = Vector(((2 * x - 1) * h.x, (2 * y - 1) * h.y, (2 * z - 1) * h.z))
                    q.z += q[axis] * (high if z else low)
                    idx[x, y, z] = self.point(Vector(loc) + q, sels)
        for ax in range(3):
            a1, a2 = [k for k in range(3) if k != ax]
            for s in (0, 1):
                q = []
                for c1, c2 in ((0, 0), (1, 0), (1, 1), (0, 1)):
                    c = [0, 0, 0]
                    c[ax], c[a1], c[a2] = s, c1, c2
                    q.append(tuple(c))
                n = Vector((0, 0, 0))
                n[ax] = 2 * s - 1
                p = [Vector(c) for c in q]
                if (p[1] - p[0]).cross(p[2] - p[0]).dot(n) < 0:
                    q.reverse()
                ni = self.normal(n)
                for t in ((0, 1, 2), (0, 2, 3)):
                    self.face([idx[q[k]] for k in t], [ni] * 3, [(0, 0)] * 3, "", self.geo_mat, sels)

    geo_mat = ""

    def out(self, res, props=(), mass=None, sharp=False, uvset=True):
        names = sorted({n for s in self.psel for n in s} | {n for f in self.faces for n in f["sel"]})
        pts = [dict(pos=list(map(float, p)), flag=0, sel={n: 1 for n in s}, mass=mass / len(self.points) if mass else None)
               for p, s in zip(self.points, self.psel)]
        tags = []
        if sharp:
            e = {tuple(sorted((f["verts"][k][0], f["verts"][(k + 1) % len(f["verts"])][0]))) for f in self.faces for k in range(len(f["verts"]))}
            tags.append((1, "#SharpEdges#", "edges", np.array(sorted(e), "<i4").tobytes()))
        tags += [(1, n, "sel", b"") for n in names]
        tags += [(1, "#Property#", "raw", k.encode().ljust(64, b"\0") + v.encode().ljust(64, b"\0")) for k, v in props]
        if mass:
            tags.append((1, "#Mass#", "mass", b""))
        if uvset:
            tags.append((1, "#UVSet#", "uvset", b"\0\0\0\0"))
        tags.append((1, "#EndOfFile#", "eof", b""))
        return dict(res=float(res), version=(28, 256), flags=0, points=pts, normals=self.normals or [[0.0, 1.0, 0.0]],
                    faces=self.faces, tags=tags)


def build_model(m):
    auto = (("autocenter", "0"),)
    lods, info = [], []
    for level, res in LODS:
        L = Lod()
        for name, mat, sels in m["parts"]:
            L.add_item(parts.items[name], mat, level, sels)
        if not L.faces:
            continue
        lods.append(L.out(res, auto if level == 1 else ()))
        shown = [f for f in L.faces if not any(s.startswith("mount_") and not s.endswith("_prc117f") for s in f["sel"])]
        info.append(f"{sum(len(f['verts']) - 2 for f in shown)}/{sum(len(f['verts']) - 2 for f in L.faces)}")

    def boxes(spec, mat="", component=True):
        L = Lod()
        L.geo_mat = mat
        for k, (size, loc, sel, *slope) in enumerate(spec, 1):
            L.box(size, loc, ([f"Component{k:02d}"] if component else []) + ([sel] if sel else []), *slope)
        return L

    lods.append(boxes(m["shadow"], component=False).out(1e4, sharp=True))
    lods.append(boxes(m["geo"]).out(1e13, auto + (("class", "house"), ("map", "hide")), m["mass"], True))
    L = Lod()
    for k, p in m["points"].items():
        L.point(p, [k] + m.get("psel", {}).get(k, []))
    if m["points"]:
        lods.append(L.out(1e15, uvset=False))
    lods.append(boxes(m["geo"]).out(6e15, sharp=True))
    lods.append(boxes(m["geo"], PREFIX + m.get("fire", "fire_metal") + ".rvmat").out(7e15, sharp=True))
    path = os.path.join(DATA, m["name"] + ".p3d")
    mlod.save(dict(version=257, lods=lods), path)
    mlod.load(path)
    print(f"MODEL {m['name']}: triangles shown/all per LOD {', '.join(info)}; {len(m['points'])} memory points")


def model_cfg(models):
    out = ["// generated by tools/models/relay_stations/relay_stations.py", "class CfgSkeletons {", "    class Default {", "        isDiscrete = 1;",
           '        skeletonInherit = "";', "        skeletonBones[] = {};", "    };"]
    for m in models:
        # bones of the box LODs (geometry, shadow) first: such a LOD holds only these, and the game complains about a bone
        # whose number is higher than their count ("Subskeleton index out of range")
        # first: bones of a distant LOD that doesn't have all of them, for the same reason
        # The plugs come next: they are in the memory LOD and in all visual ones
        # With a parent, the game counts its children right after it, so the loose bones have to come first
        parent, loose = m.get("parent", ("", ()))
        shown = m.get("shown", {})
        shadow, geo = ({s for _, _, s, *_ in m[k] if s} for k in ("shadow", "geo"))
        bones = sorted({s for _, _, sels in m["parts"] for s in sels if s != "lamp"},
                       key=lambda b: (b not in m.get("first", ()), b not in geo, bool(parent) and not b.startswith(loose), b != parent, not b.startswith("plug_"), b not in shadow,
                                      # last the shapes of the lid's cable, first those that the second LOD has too
                                      b in shown, None not in shown.get(b, (None,)), b))
        m["bones"] = bones
        out += [f"    class acre_sys_station_{m['name']}_skeleton: Default {{", "        skeletonBones[] = {" +
                ", ".join(f'"{b}", "{parent if b != parent and not b.startswith(loose or ("-",)) else ""}"' for b in bones) + "};", "    };"]
    out += ["};", "", "class CfgModels {", "    class Default {", '        sectionsInherit = "";', "        sections[] = {};",
            '        skeletonName = "";', "    };"]
    for m in models:
        ats = sorted({parts.items[n].atlas for n, _, _ in m["parts"]})
        out += [f"    class {m['name']}: Default {{", f"        skeletonName = \"acre_sys_station_{m['name']}_skeleton\";",
                "        sections[] = {" + ", ".join(f'"{a}"' for a in ats) + "};", "        class Animations {"]
        for b in m["bones"]:
            if b == m.get("parent", ("",))[0]:     # moves from <bone>_axis to <bone>_axis_end
                out += [f"            class {b} {{", '                type = "translation";', f'                source = "{b}";',
                        f'                selection = "{b}";', f'                begin = "{b}_axis";',
                        f'                end = "{b}_axis_end";', "                memory = 1;",
                        "                minValue = 0;", "                maxValue = 1;",
                        "                offset0 = 0;", "                offset1 = 1;", "            };"]
                continue
            if b in m.get("shown", {}):     # (source, from, to): only in its place between these, else at <name>_axis_end
                source, start, end = m["shown"][b]
                name, e = b.rsplit("_", 1)[0], .002
                for part, at, o0, o1 in (("in", start, 1, 0), ("out", end, 0, 1)):
                    if at is not None:
                        out += [f"            class {b}_{part} {{", '                type = "translation";', f'                source = "{source}";',
                                f'                selection = "{b}";', f'                begin = "{name}_axis";',
                                f'                end = "{name}_axis_end";', "                memory = 1;",
                                f"                minValue = {at - e:.4f};", f"                maxValue = {at:.4f};",
                                f"                offset0 = {o0};", f"                offset1 = {o1};", "            };"]
                continue
            t = m.get("turn", {}).get(b)        # degrees, or (source, degrees): the axis goes by the source's name
            hider = m.get("hide", {}).get(b)    # the source that hides a turning part
            if t:
                source, t = t if isinstance(t, tuple) else (b, t)
                out += [f"            class {b} {{", '                type = "rotation";', f'                source = "{source}";',
                        f'                selection = "{b}";', f'                begin = "{source}_axis";',
                        f'                end = "{source}_axis_end";', "                memory = 1;",
                        "                minValue = 0;", "                maxValue = 1;", "                angle0 = 0;",
                        # negative: the game turns the other way round than Blender
                        f"                angle1 = {-np.radians(t):.5f};", "            };"]
            if not t or hider:   # source 0 = shown, 1 = hidden
                out += [f"            class {b}{'_hide' if t else ''} {{", '                type = "hide";', f'                source = "{hider or b}";',
                        f'                selection = "{b}";', "                minValue = 0;", "                maxValue = 1;",
                        "                hideValue = 0.5;", "            };"]
        out += ["        };", "    };"]
    out += ["};", ""]
    with open(os.path.join(DATA, "model.cfg"), "w", newline="\r\n") as fh:
        fh.write("\n".join(out))


def main():
    os.makedirs(DATA, exist_ok=True)
    os.makedirs(WORK, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.render.threads_mode, sc.render.threads = "FIXED", 10
    sc.world = bpy.data.worlds.new("world")
    models = parts.build_all() + stations.build_all()
    share_texture()
    for a in ATLAS:
        its = [i for i in parts.items.values() if i.atlas == a and i.f]
        if its:
            ob = atlas_object(a, its)
            if BAKE is None or a in BAKE:
                bake_atlas(ob, its)
    for m in models:
        build_model(m)
    model_cfg(models)


main()
