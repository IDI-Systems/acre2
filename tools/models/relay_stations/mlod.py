"""
Reads and writes unbinarized Arma models (MLOD .p3d, as saved by Object Builder).

load() keeps everything in the file, so save() writes it back byte for byte. Points and faces carry their own selection
weights, so adding or removing them keeps every named selection, #SharpEdges# and #UVSet# in step.
"""

import struct


def _asciiz(d, o):
    e = d.index(b"\0", o)
    return d[o:e].decode("latin1"), e + 1


# ---------- full model ----------

def load(path):
    """Returns dict(version, lods). Each LOD: dict(res, version, flags, points, normals,
    faces, tags).
    points: [dict(pos=[x, y, z], flag, sel={name: weight byte}, mass)]
    faces:  [dict(verts=[[point, normal, u, v] * n], flags, tex, mat, sel={name: byte}, uv2)]
    tags:   [(active, name, kind, raw)] in file order; kind says how save() rebuilds it."""
    d = open(path, "rb").read()
    if d[:4] != b"MLOD":
        raise ValueError(f"{path}: not an MLOD model ({d[:4]!r}), binarized models are not supported")
    version, nlods = struct.unpack_from("<2i", d, 4)
    o = 12
    lods = []
    for _ in range(nlods):
        assert d[o:o + 4] == b"P3DM", (path, o, d[o:o + 4])
        major, minor, npts, nnrm, nfac, flags = struct.unpack_from("<6i", d, o + 4)
        o += 28
        points = []
        for i in range(npts):
            x, y, z, f = struct.unpack_from("<3fI", d, o + i * 16)
            points.append(dict(pos=[x, y, z], flag=f, sel={}, mass=None))
        o += npts * 16
        normals = [list(struct.unpack_from("<3f", d, o + i * 12)) for i in range(nnrm)]
        o += nnrm * 12
        faces = []
        for _ in range(nfac):
            n = struct.unpack_from("<i", d, o)[0]
            verts = [list(struct.unpack_from("<iiff", d, o + 4 + k * 16)) for k in range(4)]
            fflags = struct.unpack_from("<i", d, o + 68)[0]
            o += 72
            tex, o = _asciiz(d, o)
            mat, o = _asciiz(d, o)
            # the unused 4th vertex of a triangle is kept so the file round-trips
            faces.append(dict(verts=verts[:n], spare=verts[n:], flags=fflags, tex=tex, mat=mat, sel={}, uv2=None))
        assert d[o:o + 4] == b"TAGG", (path, o)
        o += 4
        tags = []
        while True:
            active = d[o]
            o += 1
            name, o = _asciiz(d, o)
            size = struct.unpack_from("<i", d, o)[0]
            o += 4
            raw = d[o:o + size]
            o += size
            if name == "#EndOfFile#":
                kind = "eof"
            elif name == "#UVSet#":
                kind = "uvset"
                p = 4
                for f in faces:
                    f["uv2"] = [list(struct.unpack_from("<2f", raw, p + k * 8)) for k in range(len(f["verts"]))]
                    p += 8 * len(f["verts"])
                if p != size:
                    kind = "raw"
            elif name == "#SharpEdges#":
                kind = "edges"
            elif name == "#Mass#" and size == 4 * npts:
                kind = "mass"
                for i, pt in enumerate(points):
                    pt["mass"] = struct.unpack_from("<f", raw, i * 4)[0]
            elif size == npts + nfac and name not in ("#Property#",):
                kind = "sel"
                for i, pt in enumerate(points):
                    pt["sel"][name] = raw[i]
                for i, f in enumerate(faces):
                    f["sel"][name] = raw[npts + i]
            else:
                kind = "raw"
            tags.append((active, name, kind, raw))
            if kind == "eof":
                break
        res = struct.unpack_from("<f", d, o)[0]
        o += 4
        lods.append(dict(res=res, version=(major, minor), flags=flags, points=points, normals=normals, faces=faces, tags=tags))
    assert o == len(d), f"{path}: {len(d) - o} trailing bytes"
    return dict(version=version, lods=lods)


def save(model, path):
    out = [b"MLOD", struct.pack("<2i", model["version"], len(model["lods"]))]
    for lod in model["lods"]:
        pts, faces = lod["points"], lod["faces"]
        out.append(b"P3DM" + struct.pack("<6i", *lod["version"], len(pts), len(lod["normals"]), len(faces), lod["flags"]))
        out += [struct.pack("<3fI", *p["pos"], p["flag"]) for p in pts]
        out += [struct.pack("<3f", *n) for n in lod["normals"]]
        for f in faces:
            verts = f["verts"] + f.get("spare", [[0, 0, 0.0, 0.0]] * (4 - len(f["verts"])))
            out.append(struct.pack("<i", len(f["verts"])) + b"".join(struct.pack("<iiff", *v) for v in verts))
            out.append(struct.pack("<i", f["flags"]) + f["tex"].encode("latin1") + b"\0" + f["mat"].encode("latin1") + b"\0")
        out.append(b"TAGG")
        for active, name, kind, raw in lod["tags"]:
            if kind == "sel":
                raw = bytes(p["sel"].get(name, 0) for p in pts) + bytes(f["sel"].get(name, 0) for f in faces)
            elif kind == "mass":
                raw = b"".join(struct.pack("<f", p["mass"] or 0.0) for p in pts)
            elif kind == "uvset":
                raw = raw[:4] + b"".join(struct.pack("<2f", *uv) for f in faces for uv in (f["uv2"] or [v[2:] for v in f["verts"]]))
            out.append(bytes([active]) + name.encode("latin1") + b"\0" + struct.pack("<i", len(raw)) + raw)
        out.append(struct.pack("<f", lod["res"]))
    with open(path, "wb") as fh:
        fh.write(b"".join(out))


def set_sharp_edges(lod, edges):
    lod["tags"] = [(a, n, k, b"".join(struct.pack("<2i", *e) for e in edges) if k == "edges" else r) for a, n, k, r in lod["tags"]]
