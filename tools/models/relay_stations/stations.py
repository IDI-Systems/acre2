"""
The stations for one radio: the desk station, and the portable station with the item it is carried as. Sizes in metres, axes as
in geo.py (front = -y, viewer's right = +x).

Atlases: desk, case. Each has its own mounts for the radios, so that a station needs only one texture.
"""

import json
import math

from mathutils import Matrix, Vector

import lid_cable
from geo import place, rrect
from parts import HANDHELD, RADIOS, SIZE, data_plate, item, items, mounts_at, new_model, plug, screws, slot_points, small_parts

PLATE = (.37, .135)          # front plate of a radio slot
RECESS = .05                 # depth of the hole behind it


# ---------- mounts for the radios ----------

def plate_with_window(it, win, depth, mat="plate", back="dark", lod=3):
    """The slot's front plate at y = 0 with a hole win = (x0, x1, z0, z1) that goes in by depth."""
    w, h = PLATE
    b = .0012
    o = [(-w / 2 + b, 0, -h / 2 + b), (w / 2 - b, 0, -h / 2 + b), (w / 2 - b, 0, h / 2 - b), (-w / 2 + b, 0, h / 2 - b)]
    e = [(-w / 2, .004, -h / 2), (w / 2, .004, -h / 2), (w / 2, .004, h / 2), (-w / 2, .004, h / 2)]
    i = [(win[0], 0, win[2]), (win[1], 0, win[2]), (win[1], 0, win[3]), (win[0], 0, win[3])]
    r = [(p[0], depth, p[2]) for p in i]
    out = ((0, 0, -1), (1, 0, 0), (0, 0, 1), (-1, 0, 0))
    for k in range(4):
        j = (k + 1) % 4
        it.quad([o[k], o[j], i[j], i[k]], (0, -1, 0), mat, lod)
        it.quad([o[k], o[j], e[j], e[k]], out[k], mat, 1)
        # the hole's walls: painted in front, so there's no black gap around a radio that is a little smaller
        f = [(p[0], min(.014, depth), p[2]) for p in (i[k], i[j])]
        it.quad([i[k], i[j], f[1], f[0]], tuple(-c for c in out[k]), mat, lod)
        it.quad([f[0], f[1], r[j], r[k]], tuple(-c for c in out[k]), back, lod)
    it.quad(r, (0, -1, 0), back, lod)
    screws(it, w, h)


def slot_mounts(atlas):
    """One front plate per radio, all the same size."""
    e = item(f"mount_{atlas}_empty", atlas, 1.5)
    plate_with_window(e, (-.1665, .1665, -.056, .056), RECESS)
    for x in (-.12, .12):
        e.box((.016, RECESS - .004, .008), (x, RECESS / 2, -.052), "galv", .001, skip=("+y", "-z"), lod=2)
    e.box((.09, .02, .03), (0, RECESS - .01, 0), "black", .002, skip=("+y",), lod=2)
    e.cyl(.006, .006, (-.03, RECESS - .023, 0), "galv", "-y", 10, None, "+")
    e.cyl(.006, .006, (.03, RECESS - .023, 0), "galv", "-y", 10, None, "+")
    for k in ("prc77", "prc117f", "sem70"):
        w, h, _ = SIZE[k]
        m = item(f"mount_{atlas}_{k}", atlas, 1.5)
        plate_with_window(m, (-w / 2 - .002, w / 2 + .002, -h / 2 - .002, h / 2 + .002), RECESS)
        if k != "sem70":   # wing nuts that hold the radio
            for x in (-1, 1):
                m.cyl(.007, .012, (x * (w / 2 + .017), -.006, 0), "galv", "-y", 10, .006, "+", lod=2)
                m.box((.004, .009, .024), (x * (w / 2 + .017), -.013, 0), "galv", .001)
        m.box((.05, .018, .022), (w * .2, RECESS - .009, 0), "black", .002, skip=("+y",))
    for k in HANDHELD:
        w, h = SIZE[k][1] + .05, SIZE[k][0] + .014
        cx = -.028
        m = item(f"mount_{atlas}_{k}", atlas, 1.5)
        plate_with_window(m, (cx - w / 2, cx + w / 2, -h / 2, h / 2), .035)
        for s in (-1, 1):   # clips above and below the battery
            m.box((.034, .026, .006), (cx + .07, -.006, s * (SIZE[k][0] / 2 + .0035)), "black", .0015, lod=2)
        # short antenna cable from the radio's top (on the left) into the plate
        x = cx + .018 - SIZE[k][1] / 2
        m.tube([(x - .012, .009, .024), (x - .024, .006, .020), (x - .027, .004, .0), (x - .022, .012, -.018), (x - .020, .034, -.022)], .0032, "cable", 6, 3)
        m.use(items["knob_" + atlas], (.148, 0, .028))
        m.use(items["flange_" + atlas], (.148, 0, -.028))
        m.ticks((.148, 0, .028), .0165)
        m.text("VOLUME", (.148, 0, .051), .0070)
        m.text("DATA", (.148, 0, -.006), .0070)


def plate_frames():
    """Where a radio sits relative to its front plate."""
    fr = {k: place((0, -.004, 0)) for k in ("prc77", "prc117f", "sem70")}
    for k in HANDHELD:
        fr[k] = place((-.010, -.014, 0), (0, -90, 0))
    return fr


# ---------- desk station ----------

DESK = (.40, .36, .304)   # without the feet
DESK_FEET = .012


def desk_items():
    W, D, H = DESK
    data_plate("desk_plate", "desk", ["RADIO SET, DESK STATION", "SUPPLY  24 V DC  6 A", "WEIGHT  25 KG", "SERIAL NO.  0417"], .080, .042)
    data_plate("desk_warning", "desk", ["CAUTION", "DISCONNECT POWER BEFORE OPENING"], .120, .024, "yellow")
    b = item("desk_body", "desk", 1.0)
    b.hollow((W, D, H), .0140, .014, (0, 0, 0), "paint", "dark", .003)
    for s, r in ((1, (0, 0, 0)), (-1, (0, 0, 180))):
        with b.at((0, 0, 0), (0, 0, 0)):
            x = s * W / 2
            b.box((.0025, .176, .036), (x + s * .00125, .180, .205), "paint", .0010, lod=2)       # grip on its plate
            b.tube([(x, .115, .205), (x + s * .022, .121, .205), (x + s * .028, .135, .205), (x + s * .028, .225, .205),
                    (x + s * .022, .239, .205), (x, .245, .205)], .0058, "black", 8, 3, lod=2)
            b.hands((x + s * .02, .180, .205), .06)
            for y in (.115, .245):
                b.box((.008, .020, .024), (x + s * .0060, y, .205), "galv", .0015, lod=2)
            for y in (.100, .260):
                b.use(items["screw_desk"], (x + s * .0025, y, .205), (0, 0, s * 90))
            b.box((.0006, .122, .102), (x + s * .0002, .18, .096), "dark", lod=1)
            for j in range(9):   # cooling slots
                b.box((.0052, .13, .0070), (x + s * .0013, .18, .050 + j * .0115), "paint", .0014, (0, s * 32, 0), lod=2)
            for y in (.030, D / 2, D - .030):       # the cover's screws, and the fold where it sits on the frame
                b.use(items["screw_desk"], (x, y, H - .018), (0, 0, s * 90))
                b.use(items["screw_desk"], (x, y, .014), (0, 0, s * 90))
            b.box((.0008, D - .008, .0016), (x + s * .0002, D / 2, .0270), "dark")
            if s > 0:
                b.use(items["desk_plate"], (x, .070, .105), (0, 0, 90), lod=2)
                b.use(items["earth_desk"], (x, .310, .050), (0, 0, 90))
                b.text("GND", (x + .0002, .310, .070), .0080, (90, 0, 90))
    # back: power, antenna, fuse, a plate
    y = D
    b.box((.30, .004, .084), (0, y + .002, .062), "plate", .001, skip=("-y",), lod=2)
    with b.at((0, y + .004, .062), (0, 0, 180)):
        b.use(items["nsocket_desk"], (-.112, 0, -.006), lod=2)
        b.use(items["flange_desk"], (-.056, 0, -.006), lod=2)
        b.use(items["flange_desk"], (.002, 0, -.006), lod=2)
        for x in (.048, .076):
            b.use(items["fuse_desk"], (x, 0, -.006))
        b.use(items["toggle_desk"], (.112, 0, -.006))
        screws(b, .30, .084, .007)
        for x, t in ((-.112, "ANTENNA"), (-.056, "DC 24 V"), (.002, "REMOTE"), (.062, "FUSE 6A"), (.112, "POWER")):
            b.text(t, (x, 0, .022), .0080)
    b.box((.26, .006, .118), (0, y + .003, .200), "black", .0015, skip=("-y",), lod=2)          # heat sink
    for j in range(13):
        b.box((.0034, .022, .112), (-.120 + j * .020, y + .016, .200), "black", .0007, skip=("-y",), lod=2)
    with b.at((0, y, 0), (0, 0, 180)):
        b.use(items["desk_warning"], (0, 0, .122), lod=2)
    # rails behind the front plates, with their row of holes
    for s in (-1, 1):
        b.box((.016, .0025, H - .03), (s * (W / 2 - .0215), .0105, H / 2), "galv", .0006, skip=("+y",), lod=2)

    f = item("foot", "desk", .7)
    f.cyl(.0150, .012, (0, 0, .006), "rubber", "-z", 14, .0125, "", lod=2)

    # fixed unit below: speaker on the left, two knobs and the lamp, the handset's cradle on the right
    c = item("desk_comm", "desk", 1.5)
    w, h = PLATE
    c.box((w, .004, h), (0, .002, 0), "plate", .0012, skip=("+y",), lod=3)
    screws(c, w, h)
    sx = -.118
    c.cyl(.0560, .0035, (sx, -.00175, 0), "plate", "-y", 28, .0545, "", lod=2)
    for a in (45, 135, 225, 315):
        q = math.radians(a)
        c.use(items["screw_desk"], (sx + .0605 * math.cos(q), 0, .0605 * math.sin(q)))
    c.cyl(.049, .001, (sx, -.0008, 0), "dark", "-y", 24, None, "+", lod=3)
    for i in range(7):
        z = -.036 + i * .012
        c.box((2 * (.051 ** 2 - z * z) ** .5, .0035, .0046), (sx, -.003, z), "plate", .0008, skip=("+y",), lod=2)
    c.use(items["knob_desk"], (-.040, 0, .026))
    c.ticks((-.040, 0, .026), .0165)
    c.use(items["toggle_desk"], (-.040, 0, -.014))
    c.text("VOLUME", (-.040, 0, .050), .0078)
    c.text("SPEAKER", (-.040, 0, .0005), .0068)
    c.text("OFF", (-.040, 0, -.0285), .0064)
    c.cyl(.0070, .004, (-.040, -.0020, -.045), "galv", "-y", 14, .0060, "", lod=1)
    c.text("ON", (-.0565, 0, -.045), .0064)
    c.hands((-.040, 0, .015), .030)
    c.hands((.078, -.02, .022), .060)
    # cradle: a flat base with raised cheeks at both ends, open in the middle for the fingers
    with c.at((.078, 0, .022)):
        c.box((.191, .010, .053), (0, -.005, 0), "black", .0018, skip=("+y",), lod=3)
        for q in (-1, 1):
            for z in (-1, 1):
                c.prism([(q * .032, -.009), (q * .050, -.0235), (q * .0955, -.0235), (q * .0955, -.009)],
                        *sorted((z * .0235, z * .0265)), "black", lod=2)
            c.box((.003, .012, .047), (q * .094, -.0145, 0), "black", skip=("+y",), lod=2)
    c.use(items["flange_desk"], (-.006, 0, -.046))

    hs = item("handset", "desk", 1.2)
    hs.hands((.078, -.045, .022), .060)
    with hs.at((.078, 0, .022)):
        # a flat slab with bevelled edges: the back slopes down to both ends, the ends reach into the cradle.
        # stations along it: x, how far the back and the inside stand off the plate, half width
        st = [(.0915, .0285, .0150, .0205), (.0895, .0315, .0115, .0225), (.0480, .0450, .0115, .0225), (.0400, .0450, .0280, .0225)]
        loops = []
        for x, f, b, hw in [(-x, f, b, hw) for x, f, b, hw in st] + st[::-1]:
            loops.append([(x, -b, -hw + .002), (x, -b - .002, -hw), (x, -f + .0095, -hw), (x, -f, -hw + .0085),
                          (x, -f, hw - .0085), (x, -f + .0095, hw), (x, -b - .002, hw), (x, -b, hw - .002)][::-1])
        hs.loft(loops, "black", True, True, False, 3)
        hs.cyl(.0052, .012, (.0965, -.0215, 0), "rubber", "x", 8, .0040, "+")                        # cord relief
    # coiled cord from the handset's end down and back to the socket
    hs.cyl(.0105, .010, (-.006, -.0205, -.046), "galv", "-y", 14, .0098, "+")
    hs.cyl(.0062, .010, (-.006, -.0285, -.046), "rubber", "-y", 10, .0045, "+")
    n, turns, x0, x1 = 6, 13, .016, .146
    coil = [(x0 + (x1 - x0) * q / (n * turns), -.0235 + .0068 * math.sin(2 * math.pi * q / n), -.0505 - .0068 * math.cos(2 * math.pi * q / n))
            for q in range(n * turns + 1)]
    hs.tube([(-.006, -.031, -.046), (-.004, -.037, -.0475), (.004, -.036, -.054), (.011, -.029, -.057), coil[0]], .0025, "cable", 5, 3)
    hs.tube(coil, .0027, "cable", 5, 1)
    hs.tube([coil[-1], (.155, -.0235, -.0565), (.168, -.0225, -.048), (.1795, -.022, -.022), (.1825, -.0215, .006), (.1800, -.0215, .020), (.1745, -.0215, .022)],
            .0025, "cable", 5, 3)


def desk_model():
    W, D, H = DESK
    m = new_model("desk_station")
    base = place((0, -D / 2, DESK_FEET))
    p = m["parts"]
    p.append(("desk_body", base, []))
    for x in (-.16, .16):
        for y in (.04, D - .04):
            p.append(("foot", base @ place((x, y, -DESK_FEET)), []))
    comm = base @ place((0, .003, .0140 + .0010 + PLATE[1] / 2))
    slot = base @ place((0, .003, H - .0140 - .0010 - PLATE[1] / 2))
    p.append(("desk_comm", comm, []))
    p.append(("handset", comm, []))
    p.append(("lamp", comm @ place((-.040, -.004, -.045)), ["lamp"]))
    mounts_at(m, 1, slot, RADIOS, "mount_desk_")
    slot_points(m, 1, slot, plate_frames())
    pt = m["points"]
    pt["speaker"] = comm @ Vector((-.118, -.02, 0))
    plug(m, "desk", "plug_1", base @ place((.112, D + .004, .056), (90, 0, 0)))
    pt["action"] = base @ Vector((0, 0, H / 2))
    m["geo"] = [((W, D, H + DESK_FEET), (0, 0, (H + DESK_FEET) / 2), "")]
    m["shadow"] = [((W - .02, D - .02, H - .02), (0, 0, H / 2 + DESK_FEET), "")]
    m["mass"] = 25
    return m


# ---------- portable station ----------

CASE = (.49, .215, .405)     # body without feet and lid
CASE_FEET, CASE_LID, CASE_WALL, CASE_R = .012, .058, .012, .032
CASE_PANEL = .030            # the panel with the slot lies this far below the rim: high enough to read the radio standing
CASE_OPEN = lid_cable.OPEN   # degrees
CASE_LINER = CASE_LID - .016  # the lid's inside, above the rim
TALK, TALK_X, TALK_SINK = .88, .100, .012    # the handset in the lid: size against the desk station's, place, how deep it is
#                              sunk into the lid: less, and the handles of the AN/PRC-117F hit it
SPEAKER_X, CARD_X = -.140, -.034


def case_items():
    W, D, H = CASE
    data_plate("case_plate", "case", ["RADIO STATION", "SUPPLY  24 V DC  10 A", "WEIGHT  12 KG", "SERIAL NO.  0082"], .078, .044)
    T, R = CASE_WALL, CASE_R

    def loop(extra, z, inner=False):
        return rrect(W + extra, D + extra, (R - T if inner else R) + (0 if inner else extra / 2), z, 4)

    b = item("case_body", "case", 1.0)
    # from the floor up the outside, over the rim and down the inside
    b.loft([loop(-.040, 0), loop(-.016, .012), loop(0, H - .056), loop(.012, H - .053), loop(.012, H - .029), loop(.024, H - .026),
            loop(.024, H - .003), loop(.018, H), loop(-2 * T, H, True), loop(-2 * T, H - .080, True)], "plastic", True, False)
    for s in (-1, 1):
        for x in (-.2, -.115, .115, .2):
            b.box((.016, .016, H - .075), (x, s * (D / 2 - .004), (H - .075) / 2 + .012), "plastic", .004, skip=("-y" if s > 0 else "+y",), lod=2)
        for x in (-.17, .17):
            b.box((.05, .03, .014), (x, s * .068, -.005), "rubber", .003, skip=("+z",), lod=2)
    # front: fan grille, carry handle, lower half of the latches, power socket
    with b.at((0, -D / 2 + .003, H * .46)):
        b.box((.105, .014, .105), (0, -.003, 0), "black", .004, skip=("+y",), lod=3)
        b.cyl(.044, .001, (0, -.0102, 0), "dark", "-y", 20, None, "+", lod=2)
        for q in (.016, .029, .042):
            n = 20 if q > .02 else 12
            b.tube([(q * math.cos(2 * math.pi * k / n), -.0125, q * math.sin(2 * math.pi * k / n)) for k in range(n + 1)], .0017, "black", 4, 1)
        for a in (0, 45, 90, 135):
            b.box((.088, .003, .003), (0, -.0125, 0), "black", rot=(0, a, 0), lod=2)
        b.cyl(.012, .005, (0, -.0125, 0), "black", "-y", 12, .011, "+", lod=2)
        screws(b, .105, .105, .008, -.010)
    y, z = -D / 2, H - .088
    b.tube([(-.066, y, z), (-.064, y - .020, z - .002), (-.050, y - .027, z - .004), (.050, y - .027, z - .004), (.064, y - .020, z - .002), (.066, y, z)],
           .0075, "black", 8, 3, lod=2)
    for x in (-.066, .066):
        b.box((.026, .010, .030), (x, y - .003, z), "black", .003, skip=("+y",), lod=2)
    for x in (-.155, .155):
        b.box((.042, .014, .052), (x, y - .016, H - .030), "black", .003, lod=2)
        b.box((.034, .008, .020), (x, y - .025, H - .045), "black", .002)
    b.use(items["flange_case"], (.160, y + .003, H * .30), lod=2)
    b.text("DC 24 V", (.160, y + .0030, H * .30 + .026), .0095)
    b.cyl(.0115, .006, (.160, y, H * .56), "black", "-y", 12, .0105, "+", lod=2)       # pressure valve
    b.cyl(.0070, .003, (.160, y - .0045, H * .56), "galv", "-y", 6, None, "+")
    b.use(items["case_plate"], (-.160, y + .0015, H * .42), lod=2)
    b.hands((0, y - .02, z), .07)
    b.splash = (0, .16)
    for x in (-.155, .155):
        b.hands((x, y - .02, H - .04), .035)
    for x in (-.045, .045):      # eyes for padlocks
        b.box((.020, .020, .006), (x, y - .016, H - .012), "plastic", .0015, skip=("+y",), lod=2)
        b.cyl(.0038, .0005, (x, y - .019, H - .0152), "dark", "-z", 8, None, "+")
    # left side: two antenna sockets, two spare ones under caps
    with b.at((-W / 2 + .003, 0, 0), (0, 0, -90)):
        b.box((.130, .006, .150), (0, -.003, .215), "black", .003, skip=("+y",), lod=2)
        for x, z in ((-.032, .250), (.032, .250)):
            b.use(items["nsocket_case"], (x, -.006, z), lod=2)
        for x, z in ((-.032, .175), (.032, .175)):
            b.box((.036, .018, .036), (x, -.014, z), "rubber", .005, skip=("+y",), lod=2)
        screws(b, .130, .150, .008, -.006, .215)
        for x, t in ((-.032, "ANT 1"), (.032, "ANT 2")):
            b.text(t, (x, -.006, .274), .0100)
        b.text("SPARE", (0, -.006, .200), .0085)
    # back: hinge
    for x in (-.13, .13):
        b.box((.070, .012, .030), (x, D / 2 + .010, H - .018), "black", .002, lod=2)
        b.cyl(.0075, .070, (x, D / 2 + .016, H), "black", "x", 10)

    # the panel around the slot, with the service strip on the right
    q = item("case_panel", "case", 1.3)
    iw, idp = W - 2 * T, D - 2 * T
    mx, (mw, mh) = -iw / 2 + PLATE[0] / 2 + .008, PLATE
    x0, x1 = mx - mw / 2 + .002, mx + mw / 2 - .002
    with q.at((0, 0, H - CASE_PANEL), (-90, 0, 0)):
        for a0, a1, c0, c1 in ((-iw / 2, x0, -idp / 2, idp / 2), (x1, iw / 2, -idp / 2, idp / 2), (x0, x1, -idp / 2, -mh / 2 + .002), (x0, x1, mh / 2 - .002, idp / 2)):
            q.quad([(a0, .0045, c0), (a1, .0045, c0), (a1, .0045, c1), (a0, .0045, c1)], (0, -1, 0), "plate", 3)
        sx = (x1 + iw / 2) / 2 + .001
        with q.at((sx, 0, 0)):
            q.box((.076, .004, .175), (0, .002, 0), "plate", .001, skip=("+y",), lod=2)
            screws(q, .076, .175, .007)
            # labels in front of or next to the controls: seen from above, a control hides what is behind it
            q.use(items["knob_case"], (0, 0, .0600))
            q.ticks((0, 0, .0600), .0165)
            q.text("VOLUME", (0, 0, .0340), .0085)
            q.use(items["toggle_case"], (-.022, 0, .0080))
            q.text("SPEAKER", (.012, 0, .0050), .0085)
            q.use(items["toggle_case"], (-.022, 0, -.0240))
            q.text("POWER", (.006, 0, -.0270), .0085)
            q.cyl(.0062, .003, (.030, -.0015, -.0240), "black", "-y", 10, .0055, "")
            for x, t in ((-.017, "F1"), (.017, "F2")):
                q.use(items["fuse_case"], (x, 0, -.0580))
                q.text(t, (x, 0, -.0755), .0085)
    items["case_panel"].slot, items["case_panel"].strip = mx, sx

    # lid, made closed, its z = 0 on the rim
    h = CASE_LID
    d = item("case_lid", "case", 1.0)
    d.loft([loop(-2 * T, h - .012, True), loop(-2 * T, 0, True), loop(.018, 0), loop(.024, .003), loop(.024, .018), loop(0, .021), loop(-.012, h - .012),
            loop(-.036, h)], "plastic", True, True)
    d.splash = None
    for x in (-.155, .155):
        d.hands((x, -D / 2 - .02, .01), .035)
    # rubber seal in the lid's rim
    for s in (-1, 1):
        d.box((W - .070, .006, .003), (0, s * (D / 2 - .0005), -.0008), "rubber", .0010, skip=("+z",))
        d.box((.006, D - .070, .003), (s * (W / 2 - .0005), 0, -.0008), "rubber", .0010, skip=("+z",))
    for x in (-.2, -.115, .115, .2):
        d.box((.016, D - .05, .006), (x, 0, h + .001), "plastic", .002, skip=("-z",), lod=2)
    for x in (-.155, .155):
        d.box((.042, .014, .024), (x, -D / 2 - .016, .016), "black", .003, lod=2)
        d.box((.036, .004, .050), (x, -D / 2 - .0255, -.004), "black", .0015, lod=2)
    for x in (-.13, .13):
        d.box((.060, .012, .022), (x, D / 2 + .010, .014), "black", .002, lod=2)
    z = h - .012
    d.box((W - .07, D - .07, .004), (0, 0, z - .002), "liner", .001, skip=("+z",), lod=2)
    for x in (-.19, .19):
        for yy in (-.055, .055):
            d.cyl(.005, .003, (x, yy, z - .0055), "galv", "-z", 8, .0045, "+")


def case_lid_items():
    """What is in the lid: speaker, card and handset, and the cable from the case. y = away from the lid, z = up when the lid
    is open; only the cable is in the lid's own axes. Not part of case_lid, as the carried case is always closed."""
    s = item("case_speaker", "case", 1.2)        # flat: it lies above the radio's left handle
    s.cyl(.0600, .0035, (0, -.00175, 0), "black", "-y", 36, .0585, "", lod=3)
    s.cyl(.0585, .0005, (0, -.0034, 0), "black", "-y", 36, None, "+", lod=3)
    s.cyl(.0490, .0005, (0, -.0040, 0), "dark", "-y", 28, None, "+", lod=2)
    for i in range(7):
        z = -.0366 + i * .0122
        s.box((2 * (.0505 ** 2 - z * z) ** .5, .0030, .0046), (0, -.0050, z), "black", .0008, skip=("+y",), lod=2)
    for a in (45, 135, 225, 315):
        q = math.radians(a)
        s.use(items["screw_case"], (.0538 * math.cos(q), -.0036, .0538 * math.sin(q)))

    k = item("case_card", "case", 3.0)           # more texture than the rest, so it can be read
    k.box((.072, .001, .092), (0, -.0005, 0), "white", skip=("+y",), lod=2)
    for i, (t, size) in enumerate((("RADIO STATION", .0082), ("1 CONNECT ANTENNA", .0056), ("2 FIT RADIO", .0056), ("3 SET CHANNEL", .0056), ("4 SWITCH ON", .0056))):
        k.text(t, (0 if i == 0 else -.031, -.001, .032 - i * .0155 - (.002 if i else 0)), size, (90, 0, 0), "CENTER" if i == 0 else "LEFT")

    f = -TALK_SINK / TALK                        # the lid's inside in the handset's measures
    c = item("case_cradle", "case", 1.3)
    c.xf = Matrix.Scale(TALK, 4)
    c.box((.200, .003, .064), (0, f - .0005, 0), "black", .0012, skip=("+y",), lod=2)
    c.box((.191, .010, .053), (0, -.005, 0), "black", .0018, skip=("+y",), lod=3)
    for q in (-1, 1):
        for z in (-1, 1):
            c.prism([(q * .032, -.009), (q * .050, -.0235), (q * .0955, -.0235), (q * .0955, -.009)], *sorted((z * .0235, z * .0265)), "black", lod=2)
        c.box((.003, .012, .047), (q * .094, -.0145, 0), "black", skip=("+y",), lod=2)
    c.cyl(.0130, .006, (-.088, f - .003, -.0480), "galv", "-y", 14, .0125, "+")

    h = item("case_handset", "case", 1.2)        # the desk station's shape (desk_items), with a strap
    h.hands((0, -.045 * TALK, 0), .060)
    h.xf = Matrix.Scale(TALK, 4)
    st = [(.0915, .0285, .0150, .0205), (.0895, .0315, .0115, .0225), (.0480, .0450, .0115, .0225), (.0400, .0450, .0280, .0225)]
    loops = []
    for x, o, b, hw in [(-x, o, b, hw) for x, o, b, hw in st] + st[::-1]:
        loops.append([(x, -b, -hw + .002), (x, -b - .002, -hw), (x, -o + .0095, -hw), (x, -o, -hw + .0085),
                      (x, -o, hw - .0085), (x, -o + .0095, hw), (x, -b - .002, hw), (x, -b, hw - .002)][::-1])
    h.loft(loops, "black", True, True, False, 3)
    h.cyl(.0052, .012, (.0965, -.0215, 0), "rubber", "x", 8, .0040, "+")
    for z in (-1, 1):
        h.box((.020, .0320, .0014), (0, -.0300, z * .0240), "rubber", lod=2)
    h.box((.020, .0012, .0490), (0, -.0458, 0), "rubber", .0004, lod=2)
    h.box((.024, .0110, .0030), (0, f - .012, .0252), "galv", .0008, lod=2)
    h.cyl(.0105, .010, (-.088, f - .011, -.0480), "galv", "-y", 14, .0098, "+")
    h.cyl(.0062, .008, (-.088, f - .019, -.0480), "rubber", "-y", 10, .0045, "+")
    n, turns, x0, x1 = 6, 13, -.062, .072
    coil = [(x0 + (x1 - x0) * q / (n * turns), f - .0105 + .0068 * math.sin(2 * math.pi * q / n), -.0480 - .0068 * math.cos(2 * math.pi * q / n))
            for q in range(n * turns + 1)]
    h.tube([(-.088, f - .0215, -.048), (-.086, f - .0250, -.0485), (-.078, f - .0240, -.053), (-.069, f - .016, -.0555), coil[0]], .0025, "cable", 5, 3)
    h.tube(coil, .0027, "cable", 5, 1)
    h.tube([coil[-1], (.082, f - .0095, -.0535), (.095, f - .009, -.046), (.1050, f - .008, -.024), (.1075, -.0215, -.008), (.1060, -.0215, 0), (.1000, -.0215, 0)],
           .0025, "cable", 5, 3)

    g = item("case_gland", "case", 1.3)          # z = out of the surface
    g.cyl(.0105, .004, (0, 0, .002), "galv", "z", 6, None, "+", lod=2)
    g.cyl(.0085, .009, (0, 0, .0085), "black", "z", 14, .0070, "+", lod=2)
    g.cyl(.0052, .010, (0, 0, .0180), "rubber", "z", 10, .0042, "+")
    with open(lid_cable.FILE) as fh:
        shapes = json.load(fh)
    for i, pts in enumerate(shapes):             # the shapes of the moving lid are only seen for a moment
        rest = i in (0, len(shapes) - 1)
        item(f"case_cable_{i}", "case", 1.0).tube(pts if rest else pts[::2], lid_cable.RADIUS, "cable", 6, 1, lod=2 if rest else 1)


def case_model():
    """Selections: lid, mount_1_<radio>, and lid_cable_<n>: the cable's shape for that position of the lid, 0 = closed. The ones
    that don't fit it are moved down into the closed part of the case."""
    W, D, H = CASE
    m = new_model("portable_station")
    base = place((0, 0, CASE_FEET))
    p = m["parts"]
    p.append(("case_body", base, []))
    p.append(("case_panel", base, []))
    panel = base @ place((0, 0, H - CASE_PANEL), (-90, 0, 0))
    strip = panel @ place((items["case_panel"].strip, 0, 0))
    p.append(("lamp", strip @ place((.030, -.003, -.024)), ["lamp"]))
    slot = panel @ place((items["case_panel"].slot, 0, 0))
    mounts_at(m, 1, slot, RADIOS, "mount_case_")
    slot_points(m, 1, slot, plate_frames())
    lid = base @ place((0, 0, H))
    p.append(("case_lid", lid, ["lid"]))
    pt = m["points"]
    hinge = lid @ Vector((0, D / 2 + .016, 0))
    pt["lid_axis"], pt["lid_axis_end"] = hinge + Vector((.2, 0, 0)), hinge - Vector((.2, 0, 0))
    pt["lid_grip"] = lid @ Vector((0, -D / 2, .02))

    def inside(x, y=0, up=0.0):      # a place on the lid's inside, turned as case_lid_items has it
        return lid @ place((x, y, CASE_LINER + up), (90, 0, 0))
    p.append(("case_speaker", inside(SPEAKER_X), ["lid"]))
    p.append(("case_card", inside(CARD_X, -.008), ["lid"]))
    talk = inside(TALK_X, -.016, TALK_SINK)
    p.append(("case_cradle", talk, ["lid"]))
    p.append(("case_handset", talk, ["lid"]))
    p.append(("case_gland", lid @ place(lid_cable.ON_LID, (180, 0, 0)), ["lid"]))
    p.append(("case_gland", lid @ place(lid_cable.ON_PANEL), []))
    last = lid_cable.STEPS - 1
    m["shown"] = {}
    for i in range(lid_cable.STEPS):
        p.append((f"case_cable_{i}", lid, [f"lid_cable_{i}"]))
        m["shown"][f"lid_cable_{i}"] = ("lid", (i - .5) / last if i else None, (i + .5) / last if i < last else None)
    pt["lid_cable_axis"] = Vector((0, 0, 0))
    pt["lid_cable_axis_end"] = Vector((0, -.08, -.28))     # into the case, below the panel
    pt["speaker"] = inside(SPEAKER_X) @ Vector((0, -.02, 0))
    m["psel"] = {"lid_grip": ["lid"], "speaker": ["lid"]}
    m["turn"] = {"lid": CASE_OPEN}
    # on ANT 1, it points to the left
    plug(m, "case", "plug_1", base @ place((-W / 2 - .003, .032, .250), (0, 90, 0)))
    pt["action"] = base @ Vector((0, 0, H * .6))
    body = ((W + .02, D + .02, H + CASE_FEET), (0, 0, (H + CASE_FEET) / 2), "")
    top = ((W + .02, D + .02, CASE_LID), (0, 0, CASE_FEET + H + CASE_LID / 2), "lid")
    m["geo"] = [body, top]
    # inside the visible shape, else the case shades itself
    m["shadow"] = [((W - .02, D - .02, H - .01), (0, 0, CASE_FEET + H / 2), ""), ((W - .02, D - .02, CASE_LID - .012), (0, 0, CASE_FEET + H + CASE_LID / 2 - .003), "lid")]
    m["mass"], m["fire"] = 12, "fire_plastic"
    return m


def case_item_model():
    """The closed case as an item in the inventory or on the ground: nothing inside, nothing that moves. An item has no
    animation sources, the game would write a line into its log for every animation of the model."""
    W, D, H = CASE
    m = new_model("portable_station_item")
    base = place((0, 0, CASE_FEET))
    m["parts"] += [("case_body", base, []), ("case_lid", base @ place((0, 0, H)), [])]
    height = H + CASE_LID
    m["geo"] = [((W + .02, D + .02, height + CASE_FEET), (0, 0, (height + CASE_FEET) / 2), "")]
    m["shadow"] = [((W - .02, D - .02, height - .012), (0, 0, CASE_FEET + height / 2 - .003), "")]
    m["mass"], m["fire"] = 12, "fire_plastic"
    return m


def build_all():
    """After parts.build_all(), which makes the shared parts."""
    small_parts("desk")
    small_parts("case")
    for k in ("socket_desk", "socket_case", "earth_case"):        # not on these, they would only take up texture
        del items[k]
    slot_mounts("desk")
    slot_mounts("case")
    desk_items()
    case_items()
    case_lid_items()
    return [desk_model(), case_model(), case_item_model()]
