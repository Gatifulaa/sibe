#!/bin/sh
# Regenerate compiler/src/support/embedded_std.sib from std/*/*.sib.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
STD_ROOT="$REPO_ROOT/std"
OUT_FILE="$REPO_ROOT/compiler/src/support/embedded_std.sib"

if command -v python3 >/dev/null 2>&1; then
    PY=python3
elif command -v python >/dev/null 2>&1; then
    PY=python
else
    echo "error: python3 or python is required to run sync_embedded_std.sh" >&2
    exit 1
fi

"$PY" - "$STD_ROOT" "$OUT_FILE" << 'PYEOF'
import os
import sys

std_root, out_file = sys.argv[1], sys.argv[2]
modules = []
for name in sorted(os.listdir(std_root)):
    mod_dir = os.path.join(std_root, name)
    src_path = os.path.join(mod_dir, f"{name}.sib")
    if os.path.isdir(mod_dir) and os.path.isfile(src_path):
        modules.append((f"std/{name}", src_path))

if not modules:
    raise SystemExit(f"No std modules found under {std_root}")

lines = [
    "// Auto-generated embedded standard library modules (run tools/sync_embedded_std.ps1 or .sh)",
    "pub {",
    "    func moduleNamesCsv() string {",
    f'        "{",".join(m[0] for m in modules)}"',
    "    }",
    "",
    "    func lookup(path: string) ?string {",
]

for mod_name, src_path in modules:
    with open(src_path, "rb") as f:
        text = f.read().decode("utf-8")
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    esc = (
        text.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\n", "\\n")
        .replace("\t", "\\t")
        .replace("\0", "\\0")
    )
    lines.append(f'        if path == "{mod_name}" {{ return "{esc}" }}')

lines.extend([
    "        null",
    "    }",
    "}",
    "",
])

with open(out_file, "wb") as f:
    f.write("\n".join(lines).encode("utf-8"))

print(f"Generated {out_file} with {len(modules)} module(s).")
PYEOF
