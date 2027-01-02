#!/usr/bin/env python3
"""
Makes everything in addons/sys_station/data: the models, model.cfg, textures and materials.

    python tools/models/relay_stations/relay_stations.py             # all of it (bakes, takes a few minutes)
    python tools/models/relay_stations/relay_stations.py --models    # only the p3d files and model.cfg, without a new bake.
                                                                     # Only valid while no shape has changed, as the texture
                                                                     # layout follows the shapes
    python tools/models/relay_stations/relay_stations.py --textures  # only the textures, from the last bake

--no-paa leaves out the conversion to PAA, --out <folder> writes to another folder.

parts.py and stations.py: the shapes and models. lid_cable.py: the cable in the portable station. geo.py: mesh building. build.py: unwrap, bake and p3d (runs in Blender). textures.py: the
paint. mlod.py: reads and writes p3d files.
Needs Windows, Blender 5.3 (or its path in BLENDER), Arma 3 Tools (or their folder in ARMA3TOOLS) and Python with numpy and
Pillow. Working files go to .hemttout/relay_stations.
"""

import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
WORK = os.path.join(ROOT, ".hemttout", "relay_stations")
BLENDER = os.environ.get("BLENDER", r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe")


def blender(script, *args):
    r = subprocess.run([BLENDER, "-b", "--factory-startup", "--python-exit-code", "1", "--python", os.path.join(HERE, script),
                        "--", *args], capture_output=True, text=True, errors="replace")
    print("\n".join(ln for ln in r.stdout.splitlines() if ln.startswith(("ATLAS", "BAKED", "MODEL", "WARN"))))
    if r.returncode:
        sys.exit(r.stdout[-3000:] + r.stderr[-3000:])


def main():
    args = sys.argv[1:]
    data = os.path.join(ROOT, "addons", "sys_station", "data")
    if "--out" in args:
        data = os.path.abspath(args[args.index("--out") + 1])
    everything = "--models" not in args and "--textures" not in args
    if everything or "--models" in args:
        blender("build.py", data, WORK, *(["--bake"] if everything else []))
    if everything or "--textures" in args:
        import textures
        textures.write(WORK, data, convert="--no-paa" not in args)


if __name__ == "__main__":
    main()
