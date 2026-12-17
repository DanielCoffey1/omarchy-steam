import json
import re
import subprocess
from pathlib import Path


def fields(path):
    try:
        data = path.read_text(errors="replace")
    except OSError:
        return []
    return [(k.lower(), re.sub(r'\\(["\\])', r'\1', v))
            for k, v in re.findall(r'^\s*"([^"]+)"\s+"((?:\\.|[^"\\])*)"', data, re.M)]


def game_icon(home, roots, key):
    for size in (64, 48, 32, 96, 128, 256, 16):
        icon = home / f".local/share/icons/hicolor/{size}x{size}/apps/steam_icon_{key}.png"
        if icon.is_file():
            return icon.as_uri()
    for root in roots:
        cache = root / "appcache/librarycache" / key
        for icon in cache.glob("*.jpg"):
            if re.fullmatch("[a-fA-F0-9]{40}", icon.stem):
                return icon.as_uri()
    return ""


def games(home):
    roots = [home / p for p in (".local/share/Steam", ".steam/steam",
                                ".var/app/com.valvesoftware.Steam/.local/share/Steam")]
    libraries = {root.resolve() for root in roots}
    for root in list(libraries):
        libraries.update(Path(v) for k, v in fields(root / "steamapps/libraryfolders.vdf")
                         if k == "path" and v.startswith("/"))
    found = {}
    for library in libraries:
        for file in (library / "steamapps").glob("appmanifest_*.acf"):
            app = dict(fields(file))
            key = app.get("appid", "")
            name = app.get("name", "").strip()
            if not re.fullmatch("[0-9]{1,10}", key) or not name:
                continue
            if re.match(r"^(Proton( |$)|Steam Linux Runtime|Steamworks Common Redistributables|Steamworks SDK|SteamVR$)", name, re.I):
                continue
            try:
                ready = bool(int(app["stateflags"]) & 4)
                total = int(app.get("bytestodownload", 0))
                done = int(app.get("bytesdownloaded", 0))
            except (KeyError, ValueError):
                continue
            if ready or (total and not found.get(key, {}).get("ready")):
                # Steam can leave its manifest unchanged until a pause or commit.
                # Compare unpacked files with the staging total, not network bytes.
                percent = min(100, done * 100 // max(total, 1))
                estimated = False
                target = file.parent / "downloading" / key
                stage = app.get("bytestostage", "")
                if not ready and stage.isdecimal() and int(stage) and target.is_dir():
                    try:
                        size = subprocess.check_output(
                            ["du", "-sb", "--", str(target)], timeout=2)
                        progress = min(99, int(size.split()[0]) * 100 // int(stage))
                        if progress > percent:
                            percent, estimated = progress, True
                    except (OSError, subprocess.SubprocessError, ValueError):
                        pass
                found[key] = dict(appid=key, name=name, ready=ready,
                                  icon=game_icon(home, roots, key),
                                  percent=percent, estimated=estimated)
    return sorted(found.values(), key=lambda game: (not game["ready"], game["name"].casefold()))


if __name__ == "__main__":
    print(json.dumps(games(Path.home())))
