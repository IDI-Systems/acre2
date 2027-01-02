#!/usr/bin/env python3
"""
Works out how the cable between the portable station and its lid hangs while the lid moves, and writes lid_cable.json:

    python tools/models/relay_stations/lid_cable.py

A model can't bend a cable, so portable_station.p3d holds STEPS shapes and shows the one that fits the lid's position. Each is a
chain of the same length that keeps out of the case's back wall, the panel, the radio and the lid. Run it again when one of
the sizes here changes (they follow CASE in stations.py), then bake: the shapes are part of the texture layout.
Axes as in geo.py, z = 0 on the case's rim.
"""

import json
import math
import os

import numpy as np

FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "lid_cable.json")
DEPTH, WALL, OPEN, STEPS = .215, .012, 108, 9
PANEL, LINER = -.0345, .042               # height of the panel, and of the lid's inside when it is closed
RADIUS, LENGTH, LINKS = .0036, .205, 34
ON_PANEL, ON_LID = (.118, .0815, PANEL), (-.030, .060, LINER)      # where it comes out; the lid's place: when closed
GLAND = .016                              # it is straight for this long
RADIO = (.100, .050, .009)                # the radio with its knobs and handles: how far right, back and up it goes
HINGE = DEPTH / 2 + .016
BACK = (DEPTH / 2 - WALL, DEPTH / 2 + .012)


def turn(p, a, back=False):
    """Points that move with the lid, opened by a degrees."""
    a = math.radians(-a if back else a)
    p = np.atleast_2d(p).astype(float).copy()
    y, z = p[:, 1] - HINGE, p[:, 2].copy()
    p[:, 1], p[:, 2] = HINGE + y * math.cos(a) + z * math.sin(a), -y * math.sin(a) + z * math.cos(a)
    return p


def push(p, inside, up, side, top, front):
    """Moves the points in a solid out of it the shorter way: to the height top, or forwards to front."""
    p[inside & (up < side), 2] = top
    p[inside & (up >= side), 1] = front


def keep_out(q, angle):
    m = RADIUS + .0012
    q[:, 2] = np.maximum(q[:, 2], np.where(q[:, 1] < BACK[0], PANEL + m, -9))
    x, y, z = RADIO
    k = (q[:, 1] < y + m) & (q[:, 0] < x + m) & (q[:, 2] < z + m)
    push(q, k, z + m - q[:, 2], y + m - q[:, 1], z + m, y + m)
    k = (q[:, 1] > BACK[0] - m) & (q[:, 1] < BACK[1] + m) & (q[:, 2] < m)
    push(q, k, m - q[:, 2], q[:, 1] - BACK[0] + m, m, BACK[0] - m)
    p = turn(q, angle, True)              # the lid, in its own axes
    p[:, 2] = np.minimum(p[:, 2], LINER - m)
    k = (p[:, 1] > BACK[0] - m) & (p[:, 1] < BACK[1] + m) & (p[:, 2] > -m)
    push(p, k, p[:, 2] + m, p[:, 1] - BACK[0] + m, -m, BACK[0] - m)
    return turn(p, angle)


def shapes():
    link = LENGTH / LINKS
    out, q = [], None
    for i in range((STEPS - 1) * 20, -1, -1):
        angle = OPEN * i / 20 / (STEPS - 1)
        a = np.array(ON_PANEL) + [0, 0, GLAND]
        b = np.array(ON_LID) - [0, 0, GLAND]
        start = np.array([a, a + np.array([-.35, .1, 1]) / 1.07 * link])
        end = turn([b - np.array([-.5, 0, .9]) / 1.03 * link, b], angle)
        if q is None:
            t = np.linspace(0, 1, LINKS + 1)[:, None]
            q = start[0] * (1 - t) + end[1] * t + np.array([0, 0, .05]) * np.sin(math.pi * t)
        for _ in range(500 if out else 4000):
            q[2:-2] += .25 * ((-q[:-4] + 4 * q[1:-3] + 4 * q[3:-1] - q[4:]) / 6 - q[2:-2])      # it is stiff
            q[2:-2, 2] -= 2e-6                                                                 # and has a little weight
            for _ in range(6):
                q[:2], q[-2:] = start, end
                for s in (0, 1):          # every link keeps its length
                    k = np.arange(s, LINKS, 2)
                    d = q[k + 1] - q[k]
                    c = d * (1 - link / np.linalg.norm(d, axis=1, keepdims=True)) / 2
                    q[k] += c
                    q[k + 1] -= c
                q = keep_out(q, angle)
            q[:2], q[-2:] = start, end
        if i % 20 == 0:
            d = np.diff(q, axis=0)
            n = np.linalg.norm(d, axis=1)
            u = d / n[:, None]
            bend = np.arccos(np.clip((u[1:] * u[:-1]).sum(1), -1, 1)).max()
            print(f"lid {angle:5.1f} degrees: {n.sum() * 1000:.0f} mm, tightest bend {link / bend * 1000:.0f} mm")
            out.insert(0, q.round(5).tolist())
    return out


if __name__ == "__main__":
    with open(FILE, "w", newline="\n") as fh:
        fh.write("[\n" + ",\n".join(json.dumps(s) for s in shapes()) + "\n]\n")
