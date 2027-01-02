"""
Paints the textures of the relay stations from the baked maps and writes the materials (see relay_stations.py).

Per atlas: colour map, specular map, normal map, ambient occlusion and one material. All wear comes from seeded noise in the
object's own space, so every colour has the same scratches.
"""

import json
import os
import subprocess

import numpy as np
from PIL import Image

ARMA_TOOLS = os.environ.get("ARMA3TOOLS", r"C:\Program Files (x86)\Steam\steamapps\common\Arma 3 Tools")
PAA_TOOL = os.path.join(ARMA_TOOLS, "ImageToPAA", "ImageToPAA.exe")
PREFIX = "idi\\acre\\addons\\sys_station\\data\\"
MATS = ["paint", "plate", "black", "galv", "dark", "rubber", "white", "lcd", "radio_olive", "radio_dark", "cable",
        "plastic", "panel", "keys", "radio_green", "radio_black", "liner", "alu", "yellow"]

# colour -> paint of the housing, paint of the front plates (linear)
# darker than they look in Blender: the game's daylight washes them out (compared with vanilla objects)
COLOURS = {
    "gray": ((.046, .050, .047), (.058, .061, .057)),
    "olive": ((.032, .034, .018), (.039, .041, .022)),
    "black": ((.0080, .0082, .0085), (.013, .0136, .014)),
    "sand": ((.225, .172, .098), (.200, .156, .094)),
}
WEAR = {
    # chips: share of the painted area that has lost its paint; rub: level from which edges are rubbed down (lower =
    # more); the rest: strength 0..1
    "new": dict(chips=0, rub=.95, edge=.15, scratch=.12, rust=.0, dirt=.22, fade=.25),
    "light": dict(chips=.007, rub=.47, edge=.8, scratch=.45, rust=.25, dirt=.62, fade=.65),
    "weathered": dict(chips=.026, rub=.36, edge=.95, scratch=.8, rust=.85, dirt=1.0, fade=1.0),
}
BASE = {"black": (.0085, .0085, .009), "galv": (.125, .123, .117), "dark": (.010, .010, .010), "rubber": (.014, .014, .014),
        "white": (.62, .62, .58), "lcd": (.150, .180, .095), "radio_olive": (.068, .078, .040), "radio_dark": (.038, .043, .034),
        "cable": (.013, .013, .013), "panel": (.014, .0145, .0145), "keys": (.050, .052, .048),
        "radio_green": (.048, .100, .055), "radio_black": (.018, .018, .019), "liner": (.105, .112, .110),
        "alu": (.165, .163, .152), "yellow": (.420, .270, .022)}
# specular strength, gloss
SHINE = {"paint": (.28, .42), "plate": (.26, .42), "black": (.22, .40), "galv": (.55, .52), "dark": (.03, .1),
         "rubber": (.08, .2), "white": (.2, .4), "lcd": (.6, .8), "radio_olive": (.22, .38), "radio_dark": (.22, .38),
         "cable": (.15, .35), "plastic": (.18, .32), "panel": (.2, .4), "keys": (.15, .3), "radio_green": (.2, .35), "radio_black": (.2, .35), "liner": (.2, .35),
         "alu": (.45, .5), "yellow": (.2, .4)}
PAINTED = ("paint", "plate", "radio_olive", "radio_dark", "radio_green", "radio_black")
MOULDED = ("plastic", "black", "panel", "liner")


def ramp(a, lo, hi):
    t = np.clip((a - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)


def srgb(a):
    a = np.clip(a, 0, 1)
    return np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)


def blur(a, r):
    """Three box blurs, close to a Gaussian."""
    for _ in range(3):
        for ax in (0, 1):
            c = np.cumsum(np.concatenate([np.repeat(a.take([0], ax), r + 1, ax), a, np.repeat(a.take([-1], ax), r, ax)], ax), ax, "f8")
            n = a.shape[ax]
            a = ((c.take(range(2 * r + 1, 2 * r + 1 + n), ax) - c.take(range(n), ax)) / (2 * r + 1)).astype("f")
    return a


SPACING = 3.0       # between the items while baking, as in build.py


class Maps:
    def __init__(self, work, atlas):
        def get(k):
            return np.load(os.path.join(work, f"{atlas}_{k}.npy")).astype("f")
        self.ao, self.nrm, self.print = get("ao"), get("normal"), get("print")
        a, b, c, d, pos = get("a"), get("b"), get("c"), get("d"), get("pos")
        self.large, self.mid, self.fine = a[..., 0], a[..., 1], a[..., 2]
        self.edge, self.scratch, self.streak = b[..., 0], b[..., 1], b[..., 2]
        self.id = np.rint(c[..., 0] * 32).astype(int)
        self.up, self.z = c[..., 1], c[..., 2]
        self.cavity, self.rim, self.chip = np.clip(d[..., 0], 0, 1), np.clip(d[..., 1], 0, 1), d[..., 2]
        self.grain = blur(np.random.default_rng(7).standard_normal(self.ao.shape).astype("f"), 1)
        self.grain /= self.grain.std()
        # where hands go, and mud from the ground
        with open(os.path.join(work, atlas + "_items.json")) as fh:
            its = json.load(fh)
        own = np.rint(pos[..., 0] / SPACING).astype(int)
        self.touch, self.mud = np.zeros(self.ao.shape, "f"), np.zeros(self.ao.shape, "f")
        for n, it in enumerate(its):
            k = own == n
            p = pos[k] - np.array((n * SPACING, 0, 0), "f")
            for q, r in it["touch"]:
                self.touch[k] = np.maximum(self.touch[k], np.exp(-(((p - np.array(q, "f")) / r) ** 2).sum(-1)))
            if it["splash"]:
                z, h = it["splash"]
                self.mud[k] = np.clip(1 - (p[:, 2] - z) / h, 0, 1)
        self.painted = self.mask(*PAINTED)
        self.care = .15 if atlas in ("radios", "case") else 1

    def mask(self, *names):
        return np.isin(self.id, [MATS.index(n) for n in names]).astype("f")

    def level(self, field, share):
        """The value of the field that this share of the painted area lies above."""
        v = field[self.painted > 0]
        return float(np.quantile(v[::7], 1 - share)) if len(v) else 9.0

    def damage(self, wear):
        """Masks of the paint's damage: chips (0..1, with a soft edge), their bare core, rubbed edges, scratches."""
        w = WEAR[wear]
        f = self.chip * .62 + self.mid * .25 + self.fine * .13 + self.rim * .10 + self.touch * .05 + (self.large - .5) * .22
        f = f - np.clip(blur(np.clip(self.print, 0, 1), 6) * 12, 0, 1) * 2      # the labels stay readable
        # the radios and the case have little painted metal: fewer chips, or they'd all sit on one small panel
        t = self.level(f, w["chips"] * self.care)
        chip = ramp(f, t, t + .010) if w["chips"] else np.zeros_like(f)
        core = ramp(f, t + .012, t + .030) if w["chips"] else np.zeros_like(f)
        n = self.chip * .5 + self.fine * .5
        rub = ramp(np.clip(self.edge, 0, 1) * (.55 + self.touch * .8) + (n - .5) * 1.5 + (self.large - .5) * .6, w["rub"], w["rub"] + .22)
        rub *= ramp(self.edge, .12, .4)
        scr = ramp(self.scratch, .685, .72) * ramp(self.large + self.touch * .12, .44, .58) * w["scratch"]
        return chip * self.painted, core * self.painted, rub, scr

    def normal(self):
        """The baked normals plus the surface itself: uneven sheet metal, the paint's grain, chips and scratches."""
        chip, core, rub, scr = self.damage("light")
        metal, plastic = self.painted + self.mask("galv", "alu"), self.mask(*MOULDED)
        h = self.grain * (.010 * self.painted + .030 * plastic + .006 * (self.mask("galv") + self.mask("rubber", "cable")))
        h = h + blur(self.mid, 2) * .25 * metal + self.large * .9 * metal
        h = h - blur(chip, 1) * .16 - scr * .05 * (metal + plastic)
        gy, gx = np.gradient(h.astype("f"))
        n = self.nrm * 2 - 1
        # not across the borders of the islands
        gx, gy = (np.where(np.abs(g) > .25, 0, g) for g in (gx, gy))
        n[..., 0] -= gx * 1.3
        n[..., 1] -= gy * 1.3
        n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-4)
        return n * .5 + .5


def paint(m, colour, wear):
    """colour (linear), specular strength, gloss."""
    w = WEAR[wear]
    h, wd = m.id.shape
    col = np.zeros((h, wd, 3), "f")
    spec, gloss = np.zeros((h, wd), "f"), np.zeros((h, wd), "f")
    base = dict(BASE, paint=COLOURS[colour][0], plate=COLOURS[colour][1], plastic=COLOURS[colour][0])
    for i, n in enumerate(MATS):
        k = m.id == i
        col[k] = base[n]
        spec[k], gloss[k] = SHINE[n]
    painted, moulded, galv = m.painted, m.mask(*MOULDED), m.mask("galv")
    dull = m.mask("lcd", "white", "dark", "yellow")
    chip, core, rub, scr = m.damage(wear)

    # uneven, a little bleached paint; zinc has its own spots
    col *= (1 + (m.large - .5) * .34 * w["fade"] + (m.mid - .5) * .15 * (.4 + w["fade"]) + (m.fine - .5) * .13 + m.grain * .012)[..., None]
    col *= (1 + galv * ((m.chip - .5) * .45 + (m.mid - .5) * .30))[..., None]
    gloss += (m.mid - .5) * .10 + (m.fine - .5) * .14 + (m.large - .5) * .14
    lum = col.mean(-1, keepdims=True)
    f = (painted + moulded) * w["fade"] * (.13 * ramp(m.large, .38, .72) + .12 * ramp(m.up, .5, .95))
    col = col + (lum * 1.22 + .004 - col) * f[..., None]

    # printed marks: white on dark paint, black on light paint; they wear off with the paint
    dark = (col.mean(-1) < .13)[..., None]
    ink = np.where(dark, .42, .010).astype("f") * np.ones(3, "f")
    p = np.clip(m.print * 1.15, 0, 1) * (1 - .5 * w["fade"] * ramp(m.chip, .56, .66)) * (1 - chip)
    col = col + (ink - col) * (p * .92)[..., None]

    # paint off: primer at the rim of a chip, dull dark steel inside; bright metal only where it is rubbed
    primer = np.array((.060, .034, .022), "f") * (.8 + m.fine[..., None] * .4)
    steel = np.array((.060, .057, .052), "f") * (.6 + m.fine[..., None] * .9)
    bright = np.array((.150, .147, .138), "f") * (.6 + m.chip[..., None] * .8)
    col = col + (primer - col) * (chip * .80)[..., None]
    col = col + (steel - col) * (core * .85)[..., None]
    r = rub * painted * w["edge"]
    col = col + (bright - col) * (r * .75)[..., None]
    col = col + (bright * .8 - col) * (scr * painted * .42)[..., None]
    spec += core * .12 + r * .30 + scr * painted * .15
    gloss += r * .12 - chip * .12
    # plastic: light scuffs, no bare metal
    s = np.clip(scr * .7 + rub * w["edge"] * .55, 0, 1) * np.clip(moulded + m.mask("rubber", "cable"), 0, 1)
    col = col + (col * 1.35 + .007 - col) * s[..., None]
    gloss -= s * .08

    # rust in the chips, with a stain that fades out around them and runs down
    halo = np.clip(blur(core, 5) * 1.6, 0, 1) * (.35 + 1.3 * ramp(m.streak, .45, .65))
    rust = np.clip(core * ramp(m.fine, .40, .60) * .9 + halo * .40 + r * ramp(m.mid, .52, .66) * .5, 0, 1) * painted * w["rust"]
    rust = np.clip(rust + (galv * ramp(m.mid * .6 + m.streak * .4, .56, .68) * .5 + galv * ramp(m.cavity, .3, .8) * .35) * w["rust"], 0, 1)
    rc = np.array((.072, .030, .013), "f") * (.55 + m.chip[..., None] * .95)
    col = col + (rc - col) * (rust * .82)[..., None]
    spec *= 1 - .75 * rust
    gloss -= rust * .2

    # dirt: dark grime around fittings and in seams, dust on top, runs down the sides, mud near the ground
    n = .45 + 1.1 * ramp(m.mid * .6 + m.chip * .4, .38, .64)
    grime = np.clip((ramp(m.cavity, .10, .75) * .95 + ramp(1 - m.ao, .30, .9) * .40) * n, 0, 1) * w["dirt"] * (1 - dull * .7)
    col = col + (np.array((.020, .017, .012), "f") - col) * (grime * .70)[..., None]
    run = ramp(m.streak, .53, .70) * (1 - np.abs(m.up)) * ramp(m.large, .40, .62)
    col *= (1 - run * .28 * w["dirt"] * (1 - dull))[..., None]
    dust = (ramp(m.up, .5, .95) * ramp(m.mid * .35 + m.large * .65, .36, .70) * .34 + ramp(m.large, .52, .70) * .12) * (1 - dull * .6)
    dust = np.clip(dust + ramp(m.mud + (m.mid - .5) * .9 + (m.chip - .5) * .5, .45, 1.15) * .85, 0, 1) * w["dirt"]
    earth = np.array((.092, .076, .054), "f") * (.75 + m.fine[..., None] * .5)
    col = col + (earth - col) * (dust * .38 * (1 - m.touch * .7))[..., None]
    d = np.clip(grime * .8 + dust, 0, 1)
    spec *= 1 - d * .65
    gloss -= d * .16

    # hands: darker, a little greasy and polished
    t = m.touch * (painted + moulded + galv) * min(1, w["dirt"] + .1) * ramp(m.mid, .36, .60)
    col *= (1 - t * .22)[..., None]
    gloss += t * .16

    col *= (.48 + .52 * np.clip(m.ao, 0, 1) ** 1.1)[..., None]       # the rest of the shadow is in the _as map
    return col, np.clip(spec, 0, 1), np.clip(gloss, .03, 1)


def save(a, path):
    Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype("u1")).save(path)


def paa(png, data):
    out = os.path.join(data, os.path.splitext(os.path.basename(png))[0] + ".paa")
    if os.path.exists(out):
        os.remove(out)
    subprocess.run([PAA_TOOL, png, out], check=True, capture_output=True)
    if not os.path.exists(out):
        raise RuntimeError("ImageToPAA wrote no " + out)


RVMAT = """// generated by tools/models/relay_stations/relay_stations.py
ambient[] = {{{a:g},{a:g},{a:g},1}};
diffuse[] = {{{a:g},{a:g},{a:g},1}};
forcedDiffuse[] = {{0,0,0,0}};
emmisive[] = {{{e}}};
specular[] = {{{s:g},{s:g},{s:g},1}};
specularPower = {power:g};
PixelShaderID = "Super";
VertexShaderID = "Super";
class StageTI {{
    texture = "a3\\data_f\\default_ti_ca.paa";
}};
"""
STAGE = """class Stage{n} {{
    texture = "{tex}";
    uvSource = "tex";
    class uvTransform {{
        aside[] = {{1,0,0}};
        up[] = {{0,1,0}};
        dir[] = {{0,0,0}};
        pos[] = {{0,0,0}};
    }};
}};
"""


def rvmat(path, nohq=None, smdi=None, ambient=None, specular=.35, power=60, emissive="0,0,0,1", fresnel=(1.4, .5)):
    tex = [PREFIX + nohq if nohq else "#(argb,8,8,3)color(0.5,0.5,1,1,NOHQ)", "#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)",
           "#(argb,8,8,3)color(0,0,0,0,MC)", PREFIX + ambient if ambient else "#(argb,8,8,3)color(1,1,1,1,AS)",
           PREFIX + smdi if smdi else "#(argb,8,8,3)color(1,0.3,0.4,1,SMDI)", "#(ai,64,64,1)fresnel({:g},{:g})".format(*fresnel),
           "a3\\data_f\\env_land_co.paa"]
    with open(path, "w", newline="\r\n") as fh:
        fh.write(RVMAT.format(a=1, e=emissive, s=specular, power=power) + "".join(STAGE.format(n=i + 1, tex=t) for i, t in enumerate(tex)))


def fire_rvmat(path, surface):
    """What bullets hit (Fire Geometry). An own file, as HEMTT can't read the game's material when it binarizes."""
    with open(path, "w", newline="\r\n") as fh:
        fh.write(f"""// generated by tools/models/relay_stations/relay_stations.py
ambient[] = {{1,1,1,1}};
diffuse[] = {{1,1,1,1}};
forcedDiffuse[] = {{0,0,0,0}};
emmisive[] = {{0,0,0,1}};
specular[] = {{0,0,0,1}};
specularPower = 0;
PixelShaderID = "Normal";
VertexShaderID = "Basic";
surfaceInfo = "a3\\data_f\\penetration\\{surface}.bisurf";
""")


def atlas_textures(work, data, atlas, name, look="", wear="", convert=True):
    """look and wear go into the file names, for an atlas that gets more of them later."""
    m = Maps(work, atlas)
    todo = []

    def put(a, file, small=1):
        p = os.path.join(work, file + ".png")
        if small > 1:
            a = a.reshape(a.shape[0] // small, small, a.shape[1] // small, small, 3).mean(axis=(1, 3))
        save(a, p)
        todo.append(p)

    col, spec, gloss = paint(m, look or "olive", wear or "light")
    w = name + ("_" + wear if wear else "")
    put(srgb(col), name + ("_" + look if look else "") + ("_" + wear if wear else "") + "_co")
    put(np.stack([np.ones_like(spec), spec * .5, gloss], -1), w + "_smdi", 2)
    put(m.normal(), name + "_nohq")
    put(np.stack([np.ones_like(m.ao), np.clip(m.ao, 0, 1), np.ones_like(m.ao)], -1), name + "_as", 2)
    rvmat(os.path.join(data, w + ".rvmat"), name + "_nohq.paa", w + "_smdi.paa", name + "_as.paa")
    if convert:
        for p in todo:
            paa(p, data)
    print("TEXTURES", name, len(todo))


def write(work, data, convert=True):
    atlas_textures(work, data, "cabinet", "utility_rack", "gray", "light", convert)
    atlas_textures(work, data, "radios", "radios", convert=convert)
    atlas_textures(work, data, "box", "box", convert=convert)
    atlas_textures(work, data, "desk", "desk_station", "gray", "light", convert)
    atlas_textures(work, data, "case", "portable_station", "olive", "light", convert)
    fire_rvmat(os.path.join(data, "fire_metal.rvmat"), "metal_plate")
    fire_rvmat(os.path.join(data, "fire_plastic.rvmat"), "plastic_plate")
    rvmat(os.path.join(data, "lamp_on.rvmat"), emissive="18,28,5,1", specular=.3, power=80)
    rvmat(os.path.join(data, "lamp_off.rvmat"), specular=.6, power=80)
