"""
The items and models of the relay stations. Sizes in metres, axes as in geo.py (front = -y, viewer's right = +x).

Atlases: cabinet (the utility rack with its trays), radios (stand-ins for its radios), box (the connector box at a radio
tower).
"""

import math

from mathutils import Matrix, Vector

from geo import Item, place, rrect

RADIOS = ["prc77", "prc117f", "sem70", "prc152", "prc148"]
# width, height, depth of the radios as they stand on their own (handhelds upright)
SIZE = {"prc117f": (.27, .085, .31), "prc77": (.292, .10, .30), "sem70": (.333, .114, .323), "prc152": (.075, .23, .05),
        "prc148": (.07, .21, .042)}
HANDHELD = ("prc152", "prc148")

items = {}


def item(name, atlas, density=1.0):
    it = items[name] = Item(name, atlas, density)
    return it


# ---------- small shared parts ----------

def small_parts(atlas):
    """Screws, knobs and sockets, once per atlas (an item can only use its own atlas' texture)."""
    s = item(f"screw_{atlas}", atlas, 1.6)          # pan head with a slot, on a washer
    s.cyl(.0050, .0026, (0, -.0013, 0), "galv", "-y", 8, .0040, "+")
    s.quad([(-.0030, -.00275, -.0026), (-.0021, -.00275, -.0033), (.0030, -.00275, .0026), (.0021, -.00275, .0033)], (0, -1, 0), "dark")
    k = item(f"knob_{atlas}", atlas, 1.3)
    k.cyl(.0130, .0025, (0, -.00125, 0), "black", "-y", 16, .0125, "+")
    k.cyl(.0108, .0135, (0, -.0092, 0), "black", "-y", 16, .0098, "+")
    k.cyl(.0070, .0010, (0, -.0163, 0), "black", "-y", 12, None, "+")
    for a in range(0, 360, 45):                     # grip ribs
        with k.at((0, 0, 0), (0, a, 0)):
            k.box((.0022, .0115, .0016), (0, -.0090, .0106), "black", skip=("+y", "-z"))
    k.box((.0016, .0012, .0060), (0, -.0166, .0072), "white", skip=("+y",))
    c = item(f"socket_{atlas}", atlas, 1.3)
    c.cyl(.013, .004, (0, -.002, 0), "galv", "-y", 12, .0125, "+")
    c.cyl(.0095, .009, (0, -.0085, 0), "galv", "-y", 12, None, "+")
    c.cyl(.0058, .0012, (0, -.0133, 0), "dark", "-y", 8, None, "+")
    t = item(f"toggle_{atlas}", atlas, 1.3)
    t.cyl(.0088, .0030, (0, -.0015, 0), "galv", "-y", 6, None, "+")
    t.cyl(.0060, .0060, (0, -.0045, 0), "galv", "-y", 12, .0055, "+")
    t.cyl(.0020, .016, (0, -.013, .003), "galv", "-y", 8, .0030, "+", rot=(70, 0, 0))
    f = item(f"flange_{atlas}", atlas, 1.5)         # round connector on a square flange
    f.box((.030, .0025, .030), (0, -.00125, 0), "galv", .0008, skip=("+y",), lod=2)
    for x in (-.0112, .0112):
        for z in (-.0112, .0112):
            f.cyl(.0021, .0012, (x, -.0030, z), "dark", "-y", 8, .0018, "+")
    f.cyl(.0112, .013, (0, -.0090, 0), "galv", "-y", 16, None, "+", lod=2)
    f.cyl(.0118, .0025, (0, -.0140, 0), "galv", "-y", 16, None, "+-")
    f.cyl(.0088, .0006, (0, -.0158, 0), "dark", "-y", 14, None, "+")
    for a in range(6):
        q = math.radians(60 * a)
        f.cyl(.0009, .0014, (.0050 * math.cos(q), -.0166, .0050 * math.sin(q)), "galv", "-y", 6, None, "+")
    n = item(f"nsocket_{atlas}", atlas, 1.5)        # antenna socket with its thread
    n.box((.026, .0025, .026), (0, -.00125, 0), "galv", .0008, skip=("+y",), lod=2)
    for x in (-.0095, .0095):
        for z in (-.0095, .0095):
            n.cyl(.0020, .0012, (x, -.0030, z), "dark", "-y", 8, .0017, "+")
    n.cyl(.0080, .0165, (0, -.0107, 0), "galv", "-y", 16, None, "+", lod=2)
    for j in range(4):
        n.cyl(.0086, .0012, (0, -.0085 - j * .0027, 0), "galv", "-y", 16, None, "+-")
    n.cyl(.0060, .0005, (0, -.0192, 0), "dark", "-y", 12, None, "+")
    n.cyl(.0016, .0030, (0, -.0205, 0), "galv", "-y", 8, None, "+")
    w = item(f"fuse_{atlas}", atlas, 1.5)           # fuse holder
    w.cyl(.0090, .0030, (0, -.0015, 0), "black", "-y", 6, None, "+")
    w.cyl(.0070, .0110, (0, -.0085, 0), "black", "-y", 14, .0064, "+")
    w.box((.0090, .0005, .0014), (0, -.0142, 0), "dark", skip=("+y",))
    e = item(f"earth_{atlas}", atlas, 1.5)          # earth stud with a wing nut
    e.cyl(.0100, .0016, (0, -.0008, 0), "galv", "-y", 14, None, "+")
    e.cyl(.0028, .0240, (0, -.0120, 0), "galv", "-y", 8, None, "+")
    e.cyl(.0062, .0070, (0, -.0070, 0), "galv", "-y", 12, .0050, "+")
    for s_ in (-1, 1):
        e.box((.0110, .0022, .0085), (s_ * .0090, -.0095, .0012), "galv", .0008, (0, s_ * -20, 0))


def screws(it, w, h, inset=.009, y=0.0, z=0.0):
    for x in (-1, 1):
        for s in (-1, 1):
            it.use(items["screw_" + it.atlas], (x * (w / 2 - inset), y, z + s * (h / 2 - inset)))


def data_plate(name, atlas, lines, w=.072, h=.036, mat="alu", density=2.2):
    """A riveted plate with text, the first line larger."""
    p = item(name, atlas, density)
    p.box((w, .0012, h), (0, -.0006, 0), mat, .0004, skip=("+y",), lod=2)
    if mat == "alu":
        for x in (-1, 1):
            p.cyl(.0017, .0010, (x * (w / 2 - .0040), -.0017, 0), "galv", "-y", 8, .0012, "+")
    step = (h - .006) / len(lines)
    for k, s in enumerate(lines):
        p.text(s, (0, -.0012, h / 2 - .003 - step * (k + .5)), min(step * .74, .0085 if k == 0 else .0062, (w - .014) / len(s) / .47))
    return p


# ---------- models ----------

def mounts_at(model, slot, m, kinds, prefix="mount_", empty=True):
    """Puts all mounts of one slot into the model, each with its own selection (shown by an animation)."""
    for k in (["empty"] if empty else []) + kinds:
        model["parts"].append((prefix + k, m, [f"mount_{slot}_{k}"]))


def slot_points(model, slot, m, frames):
    """Memory points for the radio of each kind in this slot: its origin, plus one point ahead and one above it, so a
    script can turn the radio the same way. frames: {kind: matrix relative to m}."""
    for k, f in frames.items():
        t = m @ f
        name = f"slot_{slot}_{k}"
        o = t.translation
        model["points"][name] = o
        model["points"][name + "_dir"] = o + t.to_3x3() @ Vector((0, -.1, 0))
        model["points"][name + "_up"] = o + t.to_3x3() @ Vector((0, 0, .1))


def new_model(name, **kw):
    return dict(name=name, parts=[], points={}, geo=[], shadow=[], mass=10, **kw)


# ---------- utility rack: 1 to 5 radios in one model ----------

RIM, TRAY = .024, .030       # frame around the opening; height of a tray's floor above its shelf
DOOR_OPEN = 112              # degrees
# width, depth, height of the box, heights of the shelves (a slot each, counted from below), by the number of radios:
# the sizes only differ in height, 30 cm per radio, and grow upwards: one model holds them all, the game shows one
CABINETS = {n: (.56, .42, .60 if n == 1 else .52 + .30 * (n - 1), tuple(.170 + .30 * i for i in range(n))) for n in range(1, 6)}
MAST_GAP = .09               # from the box's back to the axis of the mast it hangs on
CABINET_LEG = .10
POST_LIFT = .85              # how much higher the box hangs on its own post than it stands on its feet


def trays():
    """Shock mounts that stand on a shelf, one per radio. Front edge at y = 0, the shelf at z = 0."""
    for k in [None, "prc77", "prc117f", "sem70"]:
        w, h, _ = SIZE[k] if k else (.30, .10, 0)
        t = item("tray_" + (k or "empty"), "cabinet", 1.5)
        for x in (-.11, .11):
            for y in (.05, .27):
                t.cyl(.015, .018, (x, y, .009), "rubber", "z", 10, None, "", lod=2)
        t.box((w + .046, .315, .012), (0, .1675, TRAY - .006), "galv", .002, lod=3)
        for s in (-1, 1):
            t.box((.005, .300, .034), (s * (w / 2 + .0075), .170, TRAY + .015), "galv", .001, skip=("-z",), lod=2)
            x = s * w * .36      # front clamps
            t.box((.020, .012, .026), (x, .001, TRAY + .003), "galv", .002, lod=2)
            t.cyl(.0085, .014, (x, -.012, TRAY + .002), "black", "-y", 10, .0075, "+")
        if not k:
            t.box((.09, .03, .035), (0, .300, TRAY + .0175), "black", .002, skip=("-z",), lod=2)
            for x in (-.026, .026):
                t.cyl(.006, .006, (x, .282, TRAY + .020), "galv", "-y", 10, None, "+")
    for k in HANDHELD:           # amplifier with a cradle beside it
        w, h, d = SIZE[k]
        t = item("tray_" + k, "cabinet", 1.5)
        for x in (-.12, .12):
            for y in (.05, .25):
                t.cyl(.015, .018, (x, y, .009), "rubber", "z", 10, None, "", lod=2)
        t.box((.310, .280, .012), (0, .150, TRAY - .006), "galv", .002, lod=3)
        t.box((.190, .235, .110), (-.055, .155, TRAY + .055), "plate", .004, skip=("-z",), lod=3)
        with t.at((-.055, .0375, TRAY)):
            for j in range(6):
                t.box((.085, .003, .005), (-.040, -.001, .045 + j * .009), "dark", skip=("+y",))
            t.use(items["knob_cabinet"], (.060, 0, .078))
            t.use(items["socket_cabinet"], (.060, 0, .030))
            t.text("VOL", (.060, 0, .095), .012)
            t.text("AMPLIFIER", (-.040, 0, .018), .013)
        cx = .100
        t.box((w + .024, .018, h * .66), (cx, .030 + d + .012, TRAY + h * .33), "black", .003, skip=("-z",), lod=2)
        for s in (-1, 1):
            t.box((.007, .046, .060), (cx + s * (w / 2 + .0055), .030 + d / 2, TRAY + .030), "black", .002, skip=("-z",), lod=2)
        t.box((w + .018, .006, .022), (cx, .0225, TRAY + .011), "black", .002, skip=("-z",), lod=2)
        z = TRAY + h
        t.tube([(cx + .024, .030 + d / 2, z + .010), (cx + .026, .080, z + .012), (cx + .008, .115, z - .010), (cx - .030, .140, z - .060), (cx - .045, .150, TRAY + .105)],
               .0032, "cable", 6, 3)


def tray_frames():
    fr = {k: place((0, .012, TRAY + .001 + SIZE[k][1] / 2)) for k in ("prc77", "prc117f", "sem70")}
    for k in HANDHELD:
        fr[k] = place((.100, .030, TRAY + .001 + SIZE[k][1] / 2))
    return fr


def breakers():
    """Circuit breakers and terminals on a rail at the back wall."""
    r = item("breakers", "cabinet", 1.7)
    r.box((.34, .007, .035), (0, -.0035, 0), "galv", .0010, skip=("+y",), lod=2)
    for k in range(5):
        x = -.125 + k * .0185
        r.box((.0178, .044, .080), (x, -.028, 0), "panel", .0015, skip=("+y",), lod=2)
        r.box((.0178, .022, .045), (x, -.060, 0), "panel", .0015, skip=("+y",), lod=2)
        r.box((.0085, .010, .012), (x, -.074, .004), "keys", .0012, (25, 0, 0))
        for z in (-.030, .030):
            r.cyl(.0036, .0010, (x, -.0503, z), "galv", "-y", 8, None, "+")
        r.text(f"F{k + 1}", (x, -.0712, .0165), .0080)
    for k in range(9):           # terminals with their wires
        x = .005 + k * .0105
        r.box((.0098, .036, .048), (x, -.024, 0), "keys", .0010, skip=("+y",), lod=2)
        r.cyl(.0030, .0008, (x, -.0424, .012), "galv", "-y", 8, None, "+")
        if k % 2 == 0:
            r.tube([(x, -.036, -.022), (x, -.037, -.040), (x + .004, -.028, -.058), (.120, -.016, -.066)], .0018, "cable", 4, 2)
    r.box((.030, .032, .200), (.150, -.016, -.050), "keys", .0015, skip=("+y",), lod=2)      # cable duct
    for j in range(8):
        r.box((.0302, .020, .0030), (.150, -.020, -.130 + j * .020), "dark", skip=("+y",))


def power_unit():
    u = item("power_unit", "cabinet", 2.6)
    u.box((.25, .20, .095), (0, .10, .0475), "plate", .003, skip=("-z",), lod=3)
    u.use(items["cab_warning"], (.066, .0, .076), lod=1)
    with u.at((0, 0, .050)):
        u.use(items["toggle_cabinet"], (-.095, 0, .006))
        u.cyl(.0062, .003, (-.060, -.0015, .006), "black", "-y", 10, .0055, "")
        u.use(items["flange_cabinet"], (-.014, 0, -.006))
        u.use(items["flange_cabinet"], (.028, 0, -.006))
        for x in (.075, .102):
            u.use(items["fuse_cabinet"], (x, 0, -.006))
        for x, s in ((-.095, "POWER"), (.007, "DC 24 V"), (.0885, "FUSE 10A")):
            u.text(s, (x, 0, -.033), .0098)
        screws(u, .25, .095, .007, 0, -.0025)


PANEL = (.30, .085, .13)     # antenna connectors on the right side wall: length along the wall, how far it stands out, height
PANEL_SKIRT = .034           # the walls go down this far below the floor with the sockets: they stay dry
PANEL_STEP = .050
PANEL_GAP = .125             # from the lowest cooling slat to the panel's roof: rain that splashes up there stays out
PANEL_TILT = math.tan(math.radians(22))
SLAT_STEP = .019
ROOF_TILT = math.tan(math.radians(13))     # down to the back, so no water drips in front of the door or on the panel
ROOF_FRONT, ROOF_BACK = .070, .032         # how far it hangs over; at the back it has to stay clear of a mast


def roof_z(size, y):
    """The underside of the rain roof at this depth."""
    return size[2] + .010 + (size[1] - y) * ROOF_TILT


def slats(h):
    """Cooling slats on each side wall. The smallest size has fewer, so that its panel stays clear of the ground."""
    return 4 if h < .7 else 7


def panel_z(h):
    """The panel's lower edge, at the same distance below the slats on every size."""
    return h - .081 - (slats(h) - 1) * SLAT_STEP - PANEL_GAP - .008 - PANEL[1] * PANEL_TILT - PANEL[2]


def panel_x(i):
    """Place i, from 0, along the wall: the first one on the left of who looks at it."""
    return (i - 2) * PANEL_STEP


def connector_panel():
    """Its own item, as it is the same on all sizes. Origin: on the wall, in the middle of its lower edge."""
    W, D, H = PANEL
    t, s = .004, PANEL_SKIRT
    p = item("cab_panel", "cabinet", 1.3)
    p.box((W, D, H - s), (0, -D / 2, s + (H - s) / 2), "paint", .003, skip=("+y",), lod=3)
    p.box((W, t, s), (0, -D + t / 2, s / 2), "paint", .001, lod=3)
    for x in (-1, 1):
        p.box((t, D - t, s), (x * (W / 2 - t / 2), -(D - t) / 2, s / 2), "paint", .001, skip=("+y",), lod=3)
    p.box((W - 2 * t, D - t, .004), (0, -(D - t) / 2, s - .002), "plate", .001, skip=("+y", "+z"), lod=2)
    # its own roof, down from the wall to in front of the sockets, and the sheet that closes the space under it
    x, y, z = W / 2 - .003, -D + .003, H + .005
    p.loft([[(-x, y, H - .004), (x, y, H - .004), (x, 0, H - .004), (-x, 0, H - .004)],
            [(-x, y, z), (x, y, z), (x, 0, z + D * PANEL_TILT), (-x, 0, z + D * PANEL_TILT)]], "paint", smooth=False, lod=3)
    deep = D + .020
    long = math.hypot(deep, deep * PANEL_TILT)
    with p.at((0, .002 - deep / 2, H + .005 + (D - deep / 2) * PANEL_TILT), (math.degrees(math.atan(PANEL_TILT)), 0, 0)):
        p.box((W + .030, long, .004), (0, 0, 0), "paint", .0012, lod=3)
        p.box((W + .030, .004, .010), (0, -long / 2 + .002, -.005), "paint", .001, lod=2)
    for x in (-1, 1):
        for z in (s + .018, H - .018):
            p.use(items["screw_cabinet"], (x * (W / 2 - .014), -D, z))
    p.text("ANTENNA", (0, -D - .0002, s + .040), .022)
    for i in range(5):
        p.text(str(i + 1), (panel_x(i), -D - .0002, .012), .017)
    c = item("cab_cover", "cabinet", 1.0)        # for a place without a radio
    c.box((.034, .034, .003), (0, 0, -.0015), "plate", .0008, skip=("+z",), lod=2)
    for x in (-.011, .011):
        for y in (-.011, .011):
            c.use(items["screw_cabinet"], (x, y, -.003), (90, 0, 0))


# the plug on a socket: its sleeve ends below the walls around the sockets, then comes a straight piece of cable. The game lets the
# cable start in the ring at its end (acre_sys_station_fnc_createCable)
PLUG_SLEEVE = .064
PLUG_END = PLUG_SLEEVE + .055
PLUG_SHORT_END = .060        # desk and case: one sleeve down to the thickness of the cable, which starts in its end


def plug_items():
    """Origin: the middle of the socket, where it meets the floor of its box."""
    for atlas in ("cabinet", "box", "desk", "case"):
        k = item(f"plug_{atlas}", atlas, 1.5)
        k.cyl(.0105, .019, (0, 0, -.0155), "galv", "z", 14, None, "+-", lod=2)
        for j in range(5):
            k.cyl(.0110, .0016, (0, 0, -.0085 - j * .0034), "galv", "z", 14, None, "+-")
        if atlas in ("cabinet", "box"):
            long = PLUG_SLEEVE - .024
            k.cyl(.0072, long, (0, 0, -.024 - long / 2), "black", "z", 12, .0092, "-", lod=3)
            k.cyl(.0084, .012, (0, 0, -PLUG_END), "black", "z", 12, None, "+-", lod=2)
        else:
            k.cyl(.0094, .010, (0, 0, -.029), "black", "z", 12, None, "+-", lod=2)
            long = PLUG_SHORT_END - .033
            k.cyl(.0066, long, (0, 0, -.033 - long / 2), "black", "z", 12, .0088, "-", lod=3)
    w = item("plug_wire", "wire")
    w.cyl(.0063, PLUG_END - PLUG_SLEEVE + .004, (0, 0, -(PLUG_END + PLUG_SLEEVE - .004) / 2), "cable", "z", 10, None, "-", lod=3)


def plug(m, atlas, name, at):
    """Puts a plug on a socket: selection <name>, hidden by the source of the same name."""
    short = atlas in ("desk", "case")
    m["parts"] += [("plug_" + atlas, at, [name])] + ([] if short else [("plug_wire", at, [name])])
    m.setdefault("hide", {})[name] = name
    pt = m["points"]
    pt["bone_" + name] = at @ Vector((0, 0, 0))
    m.setdefault("psel", {})["bone_" + name] = [name]
    pt[name + "_end"] = at @ Vector((0, 0, .002 - PLUG_SHORT_END if short else -PLUG_END))


def cabinet_items(name, size):
    w, d, h, shelves = size
    b = item(name + "_body", "cabinet", 1.0)
    b.hollow((w, d, h), RIM, d - .012, (0, 0, 0), "paint", "paint", .003)
    # rain roof: a sheet that hangs over on all sides, down to the back, and what closes the space under it
    x, y0, y1 = w / 2 - .004, .004, d - .004
    b.loft([[(-x, y0, h - .004), (x, y0, h - .004), (x, y1, h - .004), (-x, y1, h - .004)],
            [(u, v, roof_z(size, v) + .002) for u, v in ((-x, y0), (x, y0), (x, y1), (-x, y1))]], "paint", smooth=False, lod=3)
    deep = d + ROOF_FRONT + ROOF_BACK
    long, middle = math.hypot(deep, deep * ROOF_TILT), (d + ROOF_BACK - ROOF_FRONT) / 2
    roof = (0, middle, roof_z(size, middle) + .004), (-math.degrees(math.atan(ROOF_TILT)), 0, 0)
    with b.at(*roof):
        b.box((w + .10, long, .008), (0, 0, 0), "paint", .002, lod=3)
        b.box((w + .10, .006, .016), (0, -long / 2 + .003, -.006), "paint", .002, lod=2)
        b.box((w + .10, .006, .014), (0, long / 2 - .003, -.007), "paint", .002, lod=2)
        for s in (-1, 1):            # higher than the sheet, so that no water runs off to the sides
            b.box((.006, long, .028), (s * (w / 2 + .047), 0, -.001), "paint", .002, lod=2)
    b.splash = (0, .22)
    b.use(items["breakers"], (-.02, d - .012, h - .115), lod=2)
    b.use(items["earth_cabinet"], (w / 2, d * .80, .050), (0, 0, 90))
    b.text("GND", (w / 2 + .0002, d * .80, .072), .011, (90, 0, 90))
    for s in (-1, 1):            # screws along the edges, and the fold of the side walls
        for y in (.030, d / 2, d - .030):
            for z in (.016, h - .030):
                b.use(items["screw_cabinet"], (s * w / 2, y, z), (0, 0, s * 90))
        b.box((.0008, .0016, h - .006), (s * (w / 2 + .0002), d - .014, h / 2), "dark")
        b.box((.0006, d * .48, slats(h) * SLAT_STEP - .001), (s * (w / 2 + .0002), d / 2, h - .066 - slats(h) * SLAT_STEP / 2), "dark")
    with b.at(*roof):
        for x in (-w / 2 + .05, 0, w / 2 - .05):
            for y in (-d / 2 + .03, d / 2 - .03):
                b.use(items["screw_cabinet"], (x, y, .004), (-90, 0, 0))
    for s in (-1, 1):
        for i in range(slats(h)):
            b.box((.006, d * .5, .011), (s * (w / 2 + .0015), d / 2, h - .075 - i * SLAT_STEP), "paint", .0015, (0, s * 30, 0), lod=2)
    for z in shelves:
        b.box((w - 2 * RIM, d - .030, .006), (0, .012 + (d - .030) / 2, z - .003), "galv", .001, skip=("+x", "-x"), lod=3)
        b.box((w - 2 * RIM, .004, .018), (0, .012, z - .009), "galv", .001, skip=("+x", "-x"), lod=2)
    for z in ((.09, h - .09) if h < 1 else (.10, h / 2, h - .10)):
        b.cyl(.007, .070, (-w / 2 - .004, -.008, z), "galv", "z", 10)
        b.box((.004, .016, .060), (-w / 2 - .001, .004, z), "galv", .001, lod=1)
    # rubber seal around the opening, latch plate
    for s in (-1, 1):
        b.box((.006, .004, h - 2 * RIM + .012), (s * (w / 2 - RIM + .003), -.001, h / 2), "rubber", .001, skip=("+y",), lod=1)
    for z in (RIM - .003, h - RIM + .003):
        b.box((w - 2 * RIM, .004, .006), (0, -.001, z), "rubber", .001, skip=("+y",), lod=1)
    # connector panel on the right wall: a socket per radio, covers on the other places
    pz = panel_z(h)
    with b.at((w / 2, d / 2, pz), (0, 0, 90)):
        b.use(items["cab_panel"], lod=3)
        for i in range(5):
            at = (panel_x(i), -PANEL[1] / 2, PANEL_SKIRT - .004)
            if i < len(shelves):
                b.use(items["nsocket_cabinet"], at, (90, 0, 0), lod=2)       # what looks to the front now looks down
            else:
                b.use(items["cab_cover"], at, lod=2)
    # cables along the right wall, from the power unit past every shelf and into the panel
    x, y = w / 2 - RIM - .012, d - .030
    b.tube([(.10, .20, .075), (.16, .22, .060), (x - .02, y - .05, .070), (x, y, .11), (x, y, .17), (x, y, pz), (x, y - .03, pz + .060), (x + .002, y - .08, pz + .080), (x + .014, y - .11, pz + .080)],
           .006, "cable", 6, 3, lod=2)
    b.cyl(.013, .006, (w / 2 - RIM - .003, y - .11, pz + .080), "black", "-x", 12, .011, "+")

    # the door, hinged on the left: x from 0 to w, its outside at y = -.014
    q = item(name + "_door", "cabinet", 1.1)
    q.box((w - .002, .012, h - .002), (w / 2, -.009, h / 2), "paint", .003, lod=3)
    q.box((w - .075, .010, h - .075), (w / 2, .002, h / 2), "paint", .002, skip=("-y",), lod=2)
    q.box((w * .48, .0006, .150), (w / 2, -.0151, .152), "dark", skip=("+y",))
    # hasp for a padlock, stiffeners and the lock's rod inside
    q.box((.040, .004, .030), (w - .026, -.017, h * .52 - .100), "galv", .0010, skip=("+y",), lod=2)
    q.box((.012, .014, .018), (w - .022, -.024, h * .52 - .100), "galv", .0015, skip=("+y",), lod=2)
    q.hands((w - .040, -.03, h * .51), .085)
    for z in (.10, h - .10):
        q.box((w - .16, .012, .022), (w / 2, .012, z), "paint", .0020, skip=("-y",), lod=2)
    q.cyl(.0045, h - .16, (w - .060, .013, h / 2), "galv", "z", 8, None, "+-", lod=2)
    q.box((.030, .012, .050), (w - .055, .013, h * .52), "galv", .0015, skip=("-y",), lod=2)
    for z in (h * .25, h * .78):
        q.box((.016, .014, .012), (w - .060, .013, z), "black", .0010, skip=("-y",))
    q.splash = (0, .20)
    q.use(items["cab_plate"], (.085, -.015, h * .52), lod=2)
    for i in range(8):
        q.box((w * .5, .006, .011), (w / 2, -.0165, .085 + i * .019), "paint", .0015, (30, 0, 0), lod=2)
    with q.at((w - .040, -.015, h * .52)):
        q.box((.030, .008, .130), (0, -.004, 0), "black", .002, skip=("+y",), lod=2)
        q.cyl(.010, .014, (0, -.014, .030), "black", "-y", 10, None, "", lod=2)
        q.box((.022, .010, .110), (0, -.024, -.012), "black", .003, lod=2)
        q.cyl(.007, .003, (0, -.0095, -.050), "galv", "-y", 10, None, "+")
    q.use(items["door_sign"], (w / 2, -.015, h - .105), lod=2)
    q.use(items["door_log"], (w / 2, .007, h * .60), lod=2)


def bracket_item(name, size):
    """What holds a cabinet of this size to a mast: two rails over the back wall and two clamps. Placed like its body."""
    w, d, h, shelves = size
    k = item(name + "_bracket", "cabinet", 1.0)
    low = .12 if h < .7 else .20
    with k.at((0, d, 0)):
        for z in (low, h - low):
            k.box((w - .06, .014, .060), (0, .007, z), "galv", .002, skip=("-y",), lod=3)
            for s in (-1, 1):
                k.cyl(.010, .008, (s * (w / 2 - .065), .018, z), "galv", "y", 6, None, "+")
            k.box((.24, MAST_GAP - .044, .045), (0, (MAST_GAP - .044) / 2, z), "galv", .003, skip=("-y",), lod=3)
            k.box((.24, .022, .045), (0, MAST_GAP + .060, z), "galv", .003, lod=3)
            for s in (-1, 1):
                k.cyl(.006, .140, (s * .10, MAST_GAP + .015, z), "galv", "y", 8, None, "+", lod=2)
                k.cyl(.011, .009, (s * .10, MAST_GAP + .0755, z), "galv", "y", 6, None, "+")


def feet_item():
    w, d, h, shelves = CABINETS[1]
    g = item("cabinet_feet", "cabinet", 1.0)
    for x in (-w / 2 + .035, w / 2 - .035):
        for y in (.035, d - .035):
            g.box((.04, .04, CABINET_LEG), (x, y, -CABINET_LEG / 2), "galv", .002, skip=("+z",), lod=3)
            g.box((.07, .07, .006), (x, y, -CABINET_LEG + .003), "galv", .001, lod=1)


def post_item(name, size):
    """The cabinet's own post. Origin: its axis on the ground."""
    top = CABINET_LEG + POST_LIFT + size[2] + .20
    p = item(name + "_post", "cabinet", .45)
    p.splash = (0, .30)
    p.cyl(.050, top, (0, 0, top / 2), "galv", "z", 16, None, "", lod=3)
    p.cyl(.053, .012, (0, 0, top + .004), "black", "z", 16, .046, "+", lod=3)
    p.box((.24, .24, .012), (0, 0, .006), "galv", .002, skip=("-z",), lod=3)
    for a in (45, 135, 225, 315):
        with p.at((0, 0, 0), (0, 0, a)):
            p.box((.055, .006, .060), (.075, 0, .042), "galv", .001, (0, 0, 0), skip=("-z",), lod=2)
            p.cyl(.011, .010, (.128, 0, .017), "galv", "z", 6, None, "+")


def door_papers():
    """The sign outside and the log sheet inside, with more texture than the doors, so they can be read."""
    data_plate("cab_plate", "cabinet", ["RADIO CABINET, OUTDOOR", "SUPPLY  24 V DC  10 A", "SERIAL NO.  0236"], .090, .038, "alu", 4.5)
    q = item("door_sign", "cabinet", 4.0)
    q.box((.170, .0015, .060), (0, -.0007, 0), "white", .0005, skip=("+y",), lod=2)
    q.text("RADIO RELAY", (0, -.0016, .001), .020)
    q.text("KEEP DOOR CLOSED", (0, -.0016, -.020), .012)
    q = item("door_log", "cabinet", 3.0)
    q.box((.170, .0012, .220), (0, .0006, 0), "white", skip=("-y",), lod=2)
    for s, x, z, size in (("STATION LOG", 0, .083, .015), ("DATE", .055, .060, .010), ("CHANNEL", .005, .060, .010), ("NAME", -.050, .060, .010)):
        q.text(s, (x, .0014, z), size, (90, 0, 180))
    for j in range(8):
        q.box((.150, .0004, .0012), (0, .0014, .045 - j * .018), "dark", skip=("-y",))


def cabinet_model():
    """All sizes in one model. Selections: size_<radios> (the box), door_<radios>, bracket_<radios>, post_<radios>, ground (the
    feet) and the trays of every slot; which of them show is up to the game (acre_sys_station_fnc_updateLook). Everything but the
    feet and the posts hangs on the bone lift, which raises the cabinet when it is on its post. The slots' memory points stay
    down."""
    w, d, _, shelves = CABINETS[5]
    m = new_model("utility_rack")
    base = place((0, -d / 2, CABINET_LEG))
    p, pt = m["parts"], m["points"]
    unit = base @ place((-w / 2 + RIM + .145, .060, RIM))
    p.append(("power_unit", unit, ["lift"]))
    p.append(("lamp", unit @ place((-.060, -.003, .056)), ["lamp", "lift"]))
    for i, z in enumerate(shelves, 1):
        t = base @ place((0, .030, z))
        mounts_at(m, i, t, RADIOS, "tray_")
        slot_points(m, i, t, tray_frames())
        pt["antenna" + (f"_{i}" if i > 1 else "")] = base @ Vector((w / 2 + PANEL[1] / 2, d / 2 + panel_x(0), panel_z(CABINETS[i][2]) + PANEL_SKIRT - .026))
    p.append(("cabinet_feet", base, ["ground"]))
    pt["mast"] = base @ Vector((0, d + MAST_GAP, CABINETS[1][2] / 2))     # on the axis of the mast in the bracket
    hinge = base @ Vector((-w / 2 - .004, -.008, CABINETS[1][2] / 2))
    pt["door_axis"], pt["door_axis_end"] = hinge + Vector((0, 0, .2)), hinge - Vector((0, 0, .2))
    pt["switch"] = unit @ Vector((-.095, -.02, .056))
    pt["lamp_point"] = unit @ Vector((-.060, -.006, .056))
    pt["action"] = base @ Vector((0, 0, CABINETS[1][2] / 2))
    m["turn"], m["hide"] = {}, {}
    m["psel"] = {k: ["lift"] for k in pt if not k.startswith(("slot_", "door_axis"))}
    pt["lift_axis"], pt["lift_axis_end"] = Vector((0, 0, 0)), Vector((0, 0, POST_LIFT))
    m["parent"] = ("lift", ("ground", "post_"))      # the bone everything hangs on, and what doesn't
    T = .03

    def at(size, loc, sel="", *slope):
        return size, tuple(base @ Vector(loc)), sel, *slope
    for n, (w, d, h, shelves) in CABINETS.items():
        size, name = f"size_{n}", f"door_{n}"
        p.append((f"cabinet_{n}_body", base, [size]))
        door = base @ place((-w / 2, 0, 0))
        p.append((f"cabinet_{n}_door", door, [name]))
        p.append((f"cabinet_{n}_bracket", base, [f"bracket_{n}"]))
        pt[f"door_grip_{n}"] = door @ Vector((w - .040, -.045, h * .50))
        m["psel"][f"door_grip_{n}"] = [name]
        m["turn"][name] = ("door", DOOR_OPEN)
        m["hide"][name] = size
        plug(m, "cabinet", f"plug_{n}", base @ place((w / 2 + PANEL[1] / 2, d / 2 + panel_x(0), panel_z(h) + PANEL_SKIRT - .004)))
        axis = place((0, d / 2 + MAST_GAP, 0))
        p.append((f"cabinet_{n}_post", axis, [f"post_{n}"]))
        high = CABINET_LEG + POST_LIFT + h + .20
        m["geo"].append(((.10, .10, high), (0, d / 2 + MAST_GAP, high / 2), f"post_{n}"))
        m["shadow"].append(((.07, .07, high - .02), (0, d / 2 + MAST_GAP, high / 2 - .01), f"post_{n}"))
        deep, middle = d + ROOF_FRONT + ROOF_BACK, (d + ROOF_BACK - ROOF_FRONT) / 2
        # an open box, so the inside can be reached: back, sides, bottom, top, shelves, door
        m["geo"] += [at((w, T, h), (0, d - T / 2, h / 2), size), at((T, d - T, h), (-w / 2 + T / 2, (d - T) / 2, h / 2), size),
                     at((T, d - T, h), (w / 2 - T / 2, (d - T) / 2, h / 2), size),
                     at((w - 2 * T, d - T, T), (0, (d - T) / 2, T / 2), size),
                     at((w, d, .030 + d / 2 * ROOF_TILT), (0, d / 2, h - .005 + d / 4 * ROOF_TILT), size, 1, 0, -ROOF_TILT),
                     at((w + .10, deep, .012), (0, middle, roof_z(CABINETS[n], middle) + .006), size, 1, -ROOF_TILT, -ROOF_TILT)]
        m["geo"] += [at((w - 2 * T, d - .05, .02), (0, d / 2, z - .01), size) for z in shelves]
        m["geo"].append(at((w, .025, h), (0, -.014, h / 2), name))
        W, D, H = PANEL
        m["geo"].append(at((D, W, H - .015 + D / 2 * PANEL_TILT), (w / 2 + D / 2, d / 2, panel_z(h) + (H + .025 + D / 2 * PANEL_TILT) / 2), size, 0, 0, -PANEL_TILT))
        m["shadow"].append(at((D - .008, W - .01, H - .007 + D / 2 * PANEL_TILT), (w / 2 + D / 2 - .008, d / 2, panel_z(h) + (H + .003 + D / 2 * PANEL_TILT) / 2), size, 0, 0, -PANEL_TILT))
        m["shadow"] += [at((w - .01, d - .02, h - .01), (0, d / 2 + .005, h / 2), size),

                        at((w - .02, d - .02, .016 + d / 2 * ROOF_TILT), (0, d / 2, h - .004 + d / 4 * ROOF_TILT), size, 1, 0, -ROOF_TILT),
                        at((w + .08, deep - .02, .006), (0, middle, roof_z(CABINETS[n], middle) + .004), size, 1, -ROOF_TILT, -ROOF_TILT), at((w - .02, .008, h - .02), (0, -.009, h / 2), name)]
    for k in ("geo", "shadow"):      # the power unit, also so that these LODs have the bone lift
        m[k].append(((.24, .19, .09), tuple(unit @ Vector((0, .10, .0475))), "lift"))
    for x in (-w / 2 + .035, w / 2 - .035):
        for y in (.035, d - .035):
            m["geo"].append(at((.04, .04, CABINET_LEG), (x, y, -CABINET_LEG / 2), "ground"))
            # in the shadow too: both LODs have to hold the same bones, or the game warns about their numbers
            m["shadow"].append(at((.03, .03, CABINET_LEG - .01), (x, y, -CABINET_LEG / 2), "ground"))
    # the memory LOD has to hold these bones too, against the same warning: a point for each that has none yet
    has = {b for sels in m["psel"].values() for b in sels}
    for b in sorted({sel for _, _, sel, *_ in m["geo"]} - has):
        pt["bone_" + b] = Vector((0, 0, 0))
        m["psel"]["bone_" + b] = [b]
    m["mass"] = 90
    return m


# ---------- radios: simple stand-ins, own work, real proportions ----------

def radio_items():
    for k in RADIOS:
        w, h, d = SIZE[k]
        it = item("radio_" + k, "radios", 1.0)
        c = {"prc117f": "radio_dark", "prc152": "radio_green", "prc148": "radio_black"}.get(k, "radio_olive")
        knob, sock, screw = (items[n + "_radios"] for n in ("knob", "socket", "screw"))
        if k not in HANDHELD:
            it.box((w, d, h), (0, d / 2, 0), c, .004, lod=3)
        if k == "prc117f":
            it.box((.108, .012, h * .95), (-.036, -.006, 0), "panel", .002, skip=("+y",), lod=3)
            it.box((.082, .002, .026), (-.036, -.0128, .022), "lcd", .0005, skip=("+y",), lod=3)
            for i in range(5):
                for j in range(3):
                    it.box((.0125, .003, .008), (-.068 + i * .016, -.0132, -.006 - j * .0115), "keys", .001, skip=("+y",))
            for x, z in ((-.114, .022), (-.114, -.020), (.085, -.020)):
                it.use(sock, (x, 0, z))
            it.use(knob, (.046, 0, -.012))
            it.use(knob, (.116, 0, .020))
            it.use(sock, (.085, 0, .021))
            for s in (-1, 1):
                x = s * (w / 2 - .0045)
                it.tube([(x, .002, .032), (x, -.026, .032), (x, -.031, .026), (x, -.031, -.026), (x, -.026, -.032), (x, .002, -.032)], .003, "black", 6, 1, lod=2)
        if k == "prc77":
            for x in (-.058, .028):
                it.cyl(.027, .012, (x, -.006, -.010), c, "-y", 16, .026, "+", lod=2)
                it.cyl(.021, .010, (x, -.017, -.010), c, "-y", 12, .019, "+", lod=2)
                it.box((.034, .009, .008), (x, -.026, -.010), c, .002, skip=("+y",))
            it.box((.034, .005, .018), (-.015, -.0025, .032), "galv", .001, skip=("+y",), lod=2)
            it.box((.026, .001, .010), (-.015, -.0055, .032), "white", skip=("+y",))
            for x in (.085, .122):
                it.use(sock, (x, 0, .024))
            it.use(knob, (.085, 0, -.024))
            it.use(knob, (.122, 0, -.024))
            it.cyl(.014, .022, (-.122, -.011, .022), "galv", "-y", 12, .013, "+", lod=2)
            it.use(knob, (-.118, 0, -.026))
            for x, s in ((-.058, "MC"), (.028, "KC")):
                it.text(s, (x, 0, .0235), .009)
        if k == "sem70":
            it.box((.15, .004, .040), (-.063, -.002, .029), "radio_dark", .001, skip=("+y",), lod=3)
            it.box((.052, .0015, .015), (-.090, -.0045, .031), "lcd", .0004, skip=("+y",), lod=3)
            for i in range(4):
                it.use(knob, (-.126 + i * .038, 0, -.022))
            it.use(knob, (.052, 0, -.022))
            for x in (.052, .093, .134):
                it.use(sock, (x, 0, .029))
            it.use(sock, (.098, 0, -.026))
            it.cyl(.0105, .016, (.139, -.008, -.027), "galv", "-y", 12, .0095, "+", lod=2)
            for z in (.0535, -.0535):
                it.box((w * .97, .010, .0045), (0, -.005, z), c, .001, skip=("+y",), lod=2)
            it.text("SEM 70", (-.026, -.004, .0265), .013)
        if k in HANDHELD:
            s = w / .075
            it.box((w, d, h * .62), (0, d / 2, h * .19), c, .005, lod=3)
            it.box((w * .99, d * .98, h * .365), (0, d / 2, -h * .315), c, .005, lod=3)    # battery
            it.box((w * .90, .004, h * .56), (0, -.002, h * .185), c, .002, skip=("+y",), lod=2)
            it.box((.051 * s, .0015, .017), (0, -.0047, h * .155), "lcd", .0004, skip=("+y",), lod=3)
            for i in range(4):
                for j in range(4):
                    it.box((.0098 * s, .0025, .0078), ((-.0195 + i * .013) * s, -.005, h * .085 - j * .0112), "keys", .0008, skip=("+y",))
            for j in range(6):
                it.box((.040 * s, .0012, .0028), (0, -.0045, h * .26 + j * .0068), "dark", skip=("+y",))
            top = h / 2
            it.cyl(.0095, .020, (-.021 * s, d * .5, top + .010), "black", "z", 10, .0088, "+", lod=2)
            it.cyl(.0085, .015, (.003 * s, d * .5, top + .0075), "black", "z", 10, .0078, "+", lod=2)
            it.cyl(.0068, .013, (.024 * s, d * .5, top + .0065), "galv", "z", 10, None, "+", lod=2)


def radio_models():
    out = []
    for k in RADIOS:
        w, h, d = SIZE[k]
        m = new_model("radio_" + k)
        m["parts"].append(("radio_" + k, Matrix(), []))
        m["geo"] = [((w, d, h), (0, d / 2, 0), "")]
        m["shadow"] = [((w - .01, d - .01, h - .01), (0, d / 2, 0), "")]
        m["mass"] = {"prc152": 1.2, "prc148": 1}.get(k, 6)
        out.append(m)
    return out


# ---------- connector box ----------

BOX = (.36, .15, .34)        # at the foot of a radio tower: racks are connected to the tower's antenna here
BOX_Z = .72                  # its lower edge above the ground
BOX_PLACES, BOX_STEP = 6, .050
BOX_SKIRT = .042             # the walls go down this far below the floor with the sockets: they stay dry
BOX_POST_GAP = .045          # from its back to the axis of its own post
BOX_SOCKET_Y = .004


def box_x(i):
    """Place i, from 0: the sockets hang in a row, the first one on the viewer's left."""
    return (i - (BOX_PLACES - 1) / 2) * BOX_STEP


def box_items():
    W, D, H = BOX
    f, t = -D / 2, .004
    small_parts("box")
    for k in ("knob", "socket", "toggle", "flange", "fuse"):      # not on this one, they would only take up texture
        del items[f"{k}_box"]
    data_plate("box_plate", "box", ["ANTENNA CONNECTOR BOX", "TOWER LINE  50 OHM", "SERIAL NO.  0311"], .120, .044, "alu", 2.6)
    data_plate("box_warning", "box", ["CAUTION", "DO NOT TOUCH ANTENNA WHILE SENDING"], .230, .032, "yellow", 2.2)
    b = item("box_body", "box", 1.0)
    b.box((W, D, H - BOX_SKIRT), (0, 0, BOX_SKIRT + (H - BOX_SKIRT) / 2), "paint", .004, lod=3)
    for s in (-1, 1):                # the edge around the sockets
        b.box((W, t, BOX_SKIRT + .010), (0, s * (D / 2 - t / 2), BOX_SKIRT / 2), "paint", .001, lod=3)
        b.box((t, D - 2 * t, BOX_SKIRT + .010), (s * (W / 2 - t / 2), 0, BOX_SKIRT / 2), "paint", .001, lod=3)
    b.box((W - 2 * t, D - 2 * t, .004), (0, 0, BOX_SKIRT - .002), "plate", .001, skip=("+z",), lod=2)
    # door
    b.box((W - .030, .006, H - BOX_SKIRT - .034), (0, f - .003, BOX_SKIRT + (H - BOX_SKIRT) / 2 + .006), "paint", .002, skip=("+y",), lod=2)
    for z in (BOX_SKIRT + .055, H - .050):
        b.cyl(.006, .040, (-W / 2 + .012, f - .007, z), "galv", "z", 10)
    b.cyl(.013, .008, (W / 2 - .040, f - .009, H * .60), "galv", "-y", 14, None, "+")
    b.box((.003, .002, .014), (W / 2 - .040, f - .0135, H * .60), "dark")
    b.hands((W / 2 - .040, f - .01, H * .60), .06)
    b.use(items["box_plate"], (0, f - .006, H - .065), lod=2)
    b.text("RADIO TOWER", (0, f - .0060, H - .135), .026)
    b.use(items["box_warning"], (0, f - .006, H - .190), lod=2)
    # roof
    with b.at((0, -.006, H + .012), (6, 0, 0)):
        b.box((W + .05, D + .05, .006), (0, 0, 0), "paint", .0015, lod=3)
        b.box((W + .05, .005, .014), (0, -D / 2 - .0225, -.005), "paint", .0015, lod=2)
    b.box((W - .05, D - .03, .012), (0, 0, H + .002), "paint", lod=2)
    # sides: earth stud, cooling slots, screws
    b.use(items["earth_box"], (W / 2, .010, .075), (0, 0, 90))
    b.text("GND", (W / 2 + .0002, .010, .100), .011, (90, 0, 90))
    for s in (-1, 1):
        b.box((.0006, .074, .066), (s * (W / 2 + .0002), 0, H - .084), "dark", lod=1)
        for j in range(4):
            b.box((.005, .07, .008), (s * (W / 2 + .001), 0, H - .060 - j * .016), "paint", .001, (0, s * 30, 0), lod=2)
        for y in (-D / 2 + .015, D / 2 - .015):
            for z in (BOX_SKIRT + .015, H - .018):
                b.use(items["screw_box"], (s * W / 2, y, z), (0, 0, s * 90))
    # two rails on the back: every mounting is screwed to them
    for z in (.09, H - .07):
        b.box((.16, .012, .035), (0, D / 2 + .006, z), "galv", .002, skip=("-y",), lod=2)
    # where the line to the antenna comes in
    b.box((.050, .030, .050), (.095, D / 2 + .014, .170), "black", .003, lod=2)

    # one place: a socket with its number on the edge in front of it, or a cover. Origin: its middle, on the floor
    for i in range(BOX_PLACES):
        s = item(f"box_socket_{i + 1}", "box", 1.4)
        with s.at((0, 0, 0), (90, 0, 0)):                 # what looks to the front now looks down
            s.use(items["nsocket_box"], (0, 0, 0), lod=2)
        s.box((.020, .0008, .020), (0, f - BOX_SOCKET_Y - .0004, .022 - BOX_SKIRT), "plate", skip=("+y",))
        s.text(str(i + 1), (0, f - BOX_SOCKET_Y - .0008, .022 - BOX_SKIRT), .016)
    c = item("box_cover", "box", 1.0)
    with c.at((0, 0, 0), (90, 0, 0)):
        c.box((.034, .003, .034), (0, -.0015, 0), "plate", .0008, skip=("+y",), lod=2)
        for x in (-.011, .011):
            for z in (-.011, .011):
                c.use(items["screw_box"], (x, -.003, z))

    # mountings, placed like the body. Its own post, with the line going down along it
    py, z0 = D / 2 + BOX_POST_GAP, BOX_Z
    q = item("box_post", "box", .8)
    q.splash = (-z0, .25)
    top = z0 + H - .02
    q.cyl(.030, top, (0, py, top / 2 - z0), "galv", "z", 18, None, "+", lod=3)
    q.cyl(.085, .05, (0, py, .012 - z0), "plate", "z", 20, .075, "+", lod=2)
    for z in (.09, H - .07):
        for s in (-1, 1):
            q.cyl(.004, .090, (s * .052, py, z), "galv", "y", 8, lod=2)
            q.cyl(.009, .007, (s * .052, D / 2 + .092, z), "galv", "y", 6, None, "+")
        q.box((.13, .010, .030), (0, D / 2 + .083, z), "galv", .002, lod=3)
    q.tube([(.095, D / 2 + .020, .150), (.092, D / 2 + .026, 0), (.070, py, .45 - z0), (.060, py, .20 - z0), (.065, py, -.03 - z0)], .013, "cable", 10, 5, lod=3)
    # clamps for a mast that is already there, as on the cabinet; the line goes up along the mast
    k = item("box_clamps", "box", 1.0)
    for z in (.09, H - .07):
        k.box((.15, MAST_GAP - .044, .035), (0, D / 2 + (MAST_GAP - .044) / 2, z), "galv", .003, skip=("-y",), lod=3)
        k.box((.16, .018, .035), (0, D / 2 + MAST_GAP + .058, z), "galv", .003, lod=3)
        for s in (-1, 1):
            k.cyl(.005, .130, (s * .066, D / 2 + MAST_GAP + .012, z), "galv", "y", 8, None, "+", lod=2)
            k.cyl(.010, .008, (s * .066, D / 2 + MAST_GAP + .071, z), "galv", "y", 6, None, "+")
    my = D / 2 + MAST_GAP
    k.tube([(.095, D / 2 + .020, .190), (.098, D / 2 + .030, .30), (.080, my, H + .10), (.060, my, H + .30), (.060, my, H + .95)], .013, "cable", 10, 5, lod=3)
    for z in (H + .30, H + .60, H + .90):                  # cable ties around mast and line
        k.cyl(.060, .010, (.014, my, z), "black", "z", 16, None, "", lod=2)
    # a plate with four ears for a wall, the line goes into it
    a = item("box_wall", "box", .9)
    a.box((W + .07, .012, .20), (0, D / 2 + .018, H / 2 + .010), "galv", .002, lod=3)
    for x in (-1, 1):
        for z in (.095, .265):
            a.cyl(.009, .008, (x * (W / 2 + .020), D / 2 + .009, z), "galv", "-y", 6, None, "+")
    a.tube([(.095, D / 2 + .010, .150), (.095, D / 2 + .012, .06), (.095, D / 2 + .020, .02), (.095, D / 2 + .060, .0)], .013, "cable", 10, 4, lod=2)


def box_model():
    """Selections, shown or hidden in the game (acre_sys_station_fnc_updateBox): socket_<n> or cover_<n> for each place, and one of
    post, clamps, wall."""
    W, D, H = BOX
    m = new_model("connector_box")
    base = place((0, 0, BOX_Z))
    p, pt = m["parts"], m["points"]
    p.append(("box_body", base, []))
    for i in range(BOX_PLACES):
        at = base @ place((box_x(i), BOX_SOCKET_Y, BOX_SKIRT - .004))
        p.append((f"box_socket_{i + 1}", at, [f"socket_{i + 1}"]))
        p.append(("box_cover", at, [f"cover_{i + 1}"]))
        pt[f"connector_{i + 1}"] = at @ Vector((0, 0, -.022))
        plug(m, "box", f"plug_{i + 1}", at)
    for k in ("post", "clamps", "wall"):
        p.append(("box_" + k, base, [k]))
    pt["mast"] = base @ Vector((0, D / 2 + MAST_GAP, H / 2))       # on the axis of the mast in the clamps
    pt["wall_point"] = base @ Vector((0, D / 2 + .024, H / 2))     # on the wall behind the plate
    pt["action"] = base @ Vector((0, 0, H / 2))
    axis = D / 2 + BOX_POST_GAP
    m["geo"] = [((W, D, H), (0, 0, BOX_Z + H / 2), ""), ((.06, .06, BOX_Z + H - .02), (0, axis, (BOX_Z + H - .02) / 2), "post")]
    m["shadow"] = [((W - .02, D - .02, H - .02), (0, 0, BOX_Z + H / 2), ""), ((W + .03, D + .03, .004), (0, -.006, BOX_Z + H + .010), ""),
                   ((.044, .044, BOX_Z + H - .04), (0, axis, (BOX_Z + H - .04) / 2), "post")]
    # every LOD has to hold the bones of the geometry, as in the cabinet
    for b in ("post", "clamps", "wall"):
        pt["bone_" + b] = Vector((0, 0, 0))
        m.setdefault("psel", {})["bone_" + b] = [b]
    m["first"] = ("post", "clamps", "wall")      # all that the last visual LOD has
    m["mass"] = 20
    return m


# ---------- everything ----------

def build_all():
    for a in ("cabinet", "radios"):
        small_parts(a)
    lamp = item("lamp", "lamp", 1.0)
    lamp.cyl(.005, .003, (0, -.0015, 0), "lcd", "-y", 10, .0035, "+")
    data_plate("cab_warning", "cabinet", ["CAUTION", "DISCONNECT POWER FIRST"], .084, .020, "yellow", 4.0)
    trays()
    breakers()
    power_unit()
    connector_panel()
    plug_items()
    door_papers()
    for n, size in CABINETS.items():
        cabinet_items(f"cabinet_{n}", size)
        bracket_item(f"cabinet_{n}", size)
        post_item(f"cabinet_{n}", size)
    feet_item()
    radio_items()
    box_items()
    return [cabinet_model()] + radio_models() + [box_model()]
