"""Stage both web targets in a fresh folder. No rebuild, deploy or live saves."""
import argparse
import hashlib
import json
import re
import shutil
import struct
import tempfile
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PHONE = Path("mobile/play")
PC = Path("pc")


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"V2 changed. Check the integration point {old!r}")
    return text.replace(old, new)


def rules(pack):
    with pack.open("rb") as f:
        if f.read(4) != b"CAC1":
            raise ValueError(f"Invalid pack {pack}")
        return json.loads(f.read(struct.unpack("<I", f.read(4))[0]))["rules"]


def stamp(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()[:12]


def build(out):
    version = rules(ROOT / "V2" / PHONE / "game.bin")
    if rules(ROOT / "V2" / PC / "game.bin") != version:
        raise ValueError("PC and phone rules differ. Build both V2 targets first.")
    out.mkdir(parents=True, exist_ok=False)
    shutil.copytree(ROOT / "site", out / "site")
    for target in (PHONE, PC):
        folder = out / target
        folder.mkdir(parents=True)
        for source in (ROOT / "V2" / target).iterdir():
            if source.suffix in (".html", ".bin", ".js", ".png", ".webmanifest"):
                shutil.copyfile(source, folder / source.name)
        for script in folder.glob("*.js"):
            data = script.read_text(encoding="utf-8")
            for key in ("cac", "mobile", "pc"):
                data = data.replace(f"'{key}:", f"'v3-{key}:")
            if re.search(r"""['"`](?:cac|mobile|pc):""", data):
                raise ValueError(f"Check save namespace in {script.name}")
            if script.name == "main.js":
                # The final frame has installed the ActionScript methods by this point.
                data = replace_once(data, "P.flush();P.prepareSounds(",
                                    "P.flush();P.installSkirmish(P.root);P.prepareSounds(")
                if target == PC:
                    # Skip importing V1 scores into the preview.
                    data = replace_once(data, "try{take();", "try{")
            script.write_text(data, encoding="utf-8")

    phone = out / PHONE
    shutil.copyfile(HERE / "skirmish.js", phone / "skirmish.js")
    for target in (PHONE, PC):
        page = out / target / "index.html"
        src = page.read_text(encoding="utf-8")
        src = replace_once(src, '<script src="main.js',
                           '<script src="' + ('../mobile/play/' if target == PC else '') +
                           'skirmish.js"></script>\n<script src="main.js')
        if target == PC:
            src = re.sub(r'<script src="([^"?]+)(?:\?[^"]*)?"',
                         lambda m: f'<script src="{m[1]}?v={stamp(page.parent / m[1])}"', src)
        page.write_text(src.replace("<title>CrystAlien Conflict</title>",
                                    "<title>CrystAlien Conflict V3 Preview</title>"), encoding="utf-8")
    manifest = phone / "manifest.webmanifest"
    data = json.loads(manifest.read_bytes())
    data.update(name="CrystAlien Conflict V3 Preview", short_name="CrystAlien V3")
    manifest.write_text(json.dumps(data), encoding="utf-8")
    sw = phone / "sw.js"
    src = replace_once(sw.read_text(encoding="utf-8"), "'main.js'", "'skirmish.js','main.js'")
    fingerprint = hashlib.sha256()
    for p in sorted(phone.iterdir()):
        fingerprint.update(p.read_bytes())
    src = re.sub(r"const V='mobile-\w+'", f"const V='v3mobile-{fingerprint.hexdigest()[:12]}'", src)
    if "const V='v3mobile-" not in src:
        raise ValueError("Check mobile service worker namespace")
    sw.write_text(replace_once(src, "startsWith('mobile-')", "startsWith('v3mobile-')"), encoding="utf-8")
    print(f"V3 ready in {out} (rules {version})")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", type=Path, help="write a new static preview directory and exit")
    parser.add_argument("--port", type=int, default=8064)
    args = parser.parse_args()
    if args.build:
        build(args.build)
    else:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / "web"
            build(root)
            handler = partial(SimpleHTTPRequestHandler, directory=str(root))
            with ThreadingHTTPServer(("127.0.0.1", args.port), handler) as server:
                for name in (PC, PHONE):
                    print(f"http://127.0.0.1:{server.server_port}/{name.as_posix()}/", flush=True)
                try:
                    server.serve_forever()
                except KeyboardInterrupt:
                    pass
