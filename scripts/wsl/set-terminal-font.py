"""Set the font of one Windows Terminal profile. Run by setup.sh.

Usage: set-terminal-font.py <settings.json> <profile-name> <font-face>
"""

import json
import shutil
import sys
import time

path, profile_name, face = sys.argv[1:]

with open(path, encoding="utf-8-sig") as file:
    try:
        settings = json.load(file)
    except ValueError as error:
        # The file may contain comments, which rewriting would lose.
        sys.exit(f"Cannot parse {path}: {error}")

profiles = settings.get("profiles", {})
profile_list = profiles if isinstance(profiles, list) else profiles.get("list", [])
matches = [
    p for p in profile_list if p.get("name") == profile_name and not p.get("hidden")
]
if not matches:
    sys.exit(f'No Windows Terminal profile named "{profile_name}" in {path}')

changed = False
for profile in matches:
    font = profile.setdefault("font", {})
    if font.get("face") != face:
        font["face"] = face
        changed = True
    # Older settings files used fontFace, which font.face replaces.
    changed = profile.pop("fontFace", None) is not None or changed

if not changed:
    print(f"Already set: Windows Terminal font for {profile_name}")
    sys.exit()

backup = f"{path}.backup.{time.strftime('%Y%m%d%H%M%S')}"
shutil.copyfile(path, backup)
print(f"Backed up Windows Terminal settings: {backup}")
text = json.dumps(settings, indent=4, ensure_ascii=False) + "\n"
with open(path, "w", encoding="utf-8") as file:
    file.write(text)
print(f"Set Windows Terminal font for {profile_name}: {face}")
