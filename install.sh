#!/usr/bin/env bash
# Applies this repo's Herdr customizations. Safe to re-run.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_HOME="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
COPILOT_INSTRUCTIONS="${COPILOT_INSTRUCTIONS:-$HOME/.copilot/copilot-instructions.md}"
LAYOUT="my-main"
MOD="tab-changes"

die() { printf 'error: %b\n' "$*" >&2; exit 1; }
step() { echo "==> $*"; }

command -v herdr-app >/dev/null || die "herdr-app not on PATH. Install the Herdr app (https://herdr.dev) and open it once."
command -v python3 >/dev/null || die "python3 is required."
[ -d "$APP_HOME" ] || die "$APP_HOME not found. Open the Herdr app once so it creates its config folder."

app_running() { herdr-app status >/dev/null 2>&1; }

# Replaces the text between `<!-- herdr-config:<tag>:start/end -->` in a file, or appends the block.
upsert_block() {
  python3 - "$1" "$2" "$3" <<'PY'
import os, re, sys
target, source, tag = sys.argv[1:]
start, end = f"<!-- herdr-config:{tag}:start -->", f"<!-- herdr-config:{tag}:end -->"
block = f"{start}\n{open(source).read().strip()}\n{end}"
text = open(target).read() if os.path.exists(target) else ""
pattern = re.compile(re.escape(start) + r".*?" + re.escape(end), re.S)
if pattern.search(text):
    updated = pattern.sub(lambda _: block, text)
else:
    updated = (text.rstrip() + "\n\n" if text.strip() else "") + block + "\n"
if updated != text:
    os.makedirs(os.path.dirname(target) or ".", exist_ok=True)
    open(target, "w").write(updated)
    print(f"    updated {target}")
else:
    print(f"    {target} already up to date")
PY
}

step "Installing mod $MOD"
mkdir -p "$APP_HOME/mods/$MOD"
cp "$REPO/herdr-app/mods/$MOD/"* "$APP_HOME/mods/$MOD/"

step "Preparing layout $LAYOUT"
layout_file="$APP_HOME/layouts/$LAYOUT.json"
if [ ! -f "$layout_file" ]; then
  app_running || die "Open the Herdr app, then re-run: the layout is cloned from its shipped 'main' layout."
  herdr-app "do" layout.clone "{\"name\":\"main\",\"as\":\"$LAYOUT\"}" >/dev/null
  for _ in $(seq 1 50); do [ -f "$layout_file" ] && break; sleep 0.2; done
  [ -f "$layout_file" ] || die "layout.clone did not create $layout_file"
fi
python3 - "$layout_file" "$MOD" <<'PY'
import json, sys
path, mod = sys.argv[1:]
layout = json.load(open(path))
found = []
def walk(node):
    if isinstance(node, dict):
        if node.get("id") == "changes" and isinstance(node.get("content"), dict) and "mod" in node["content"]:
            found.append(node)
        for value in node.values():
            walk(value)
    elif isinstance(node, list):
        for value in node:
            walk(value)
walk(layout)
if not found:
    sys.exit(f"error: no block with id 'changes' in {path}; Herdr's main layout changed, update install.sh")
if all(node["content"]["mod"] == mod for node in found):
    print(f"    {path} already uses {mod}")
else:
    for node in found:
        node["content"]["mod"] = mod
    open(path, "w").write(json.dumps(layout, indent=2) + "\n")
    print(f"    pointed the 'changes' block at {mod}")
PY

step "Adding Copilot instructions"
upsert_block "$COPILOT_INSTRUCTIONS" "$REPO/copilot/herdr-worktrees.md" "worktrees"

step "Adding Herdr setup notes"
upsert_block "$APP_HOME/AGENTS.local.md" "$REPO/herdr-app/AGENTS.local.md" "tab-changes"

step "Checking"
herdr-app check "$APP_HOME/mods/$MOD" 2>&1 | grep -v '^WARN' || die "herdr-app check failed"
if app_running; then
  herdr-app "do" layout.switch "{\"name\":\"$LAYOUT\"}" >/dev/null
  sleep 1
  errors="$(herdr-app status | python3 -c 'import json,sys; print("\n".join(map(str, json.load(sys.stdin).get("errors", []))))')"
  [ -z "$errors" ] || die "Herdr reports errors:\n$errors"
  for f in "$APP_HOME"/layouts/*.error "$APP_HOME"/*.error; do
    if [ -e "$f" ]; then die "$f: $(cat "$f")"; fi
  done
  echo "    Herdr is showing $LAYOUT with no errors"
else
  echo "    Herdr isn't running; pick layout '$LAYOUT' (ctrl-shift-l) next time you open it"
fi

echo "Done. Agents started from now on will label their worktrees; restart running ones to pick up the instruction."
