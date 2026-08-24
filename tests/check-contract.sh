#!/usr/bin/env bash
# Loader-contract checks. Does not prove agent behavior.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL="$ROOT/SKILL.md"

fail() { echo "FAIL: $*" >&2; exit 1; }

[[ -f "$SKILL" ]] || fail "missing SKILL.md"
[[ -f "$ROOT/README.md" ]] || fail "missing README.md"
[[ -f "$ROOT/LICENSE" ]] || fail "missing LICENSE"
head -1 "$ROOT/LICENSE" | grep -qx -- 'MIT License' || fail "LICENSE must start with MIT License"
head -1 "$SKILL" | grep -qx -- '---' || fail "SKILL.md must start with ---"

metrics="$(python3 - "$ROOT" <<'PY'
import json
import os
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
text = (root / "SKILL.md").read_text(encoding="utf-8")

def fail(message):
    print(f"FAIL: {message}", file=sys.stderr)
    raise SystemExit(1)

lines = text.splitlines()
try:
    end = lines.index("---", 1)
except ValueError:
    fail("SKILL.md frontmatter is not closed")

desc_lines = [ln for ln in lines[1:end] if re.match(r"^description\s*:", ln)]
if len(desc_lines) != 1:
    fail("need exactly one description field")
raw = desc_lines[0].split(":", 1)[1].strip()
try:
    description = json.loads(raw) if raw.startswith('"') else raw
except (json.JSONDecodeError, TypeError):
    fail("could not parse description")
if not isinstance(description, str) or not description:
    fail("description must be non-empty text")
if len(description) > 60:
    fail(f"description is {len(description)} chars (max 60)")
if "ast-grep" not in description.casefold():
    fail("trigger 'ast-grep' missing from description")
if "ast-grep" not in description[:57].casefold():
    fail("trigger not inside first 57 chars")

step_numbers = []
in_proc = False
for line in lines:
    if line.strip() == "## Procedure":
        in_proc = True
        continue
    if in_proc and line.startswith("## "):
        break
    if in_proc:
        m = re.match(r"^(\d+)\.\s+", line)
        if m:
            step_numbers.append(int(m.group(1)))
if not 3 <= len(step_numbers) <= 5:
    fail(f"procedure has {len(step_numbers)} numbered steps (need 3 to 5)")
if step_numbers != list(range(1, len(step_numbers) + 1)):
    fail("procedure steps must be numbered consecutively from 1")

contract = (root / "tests/check-contract.sh").resolve()
for path in root.rglob("*"):
    if ".git" in path.parts or path.resolve() == contract:
        continue
    if path.is_symlink() and b"/Users/" in os.fsencode(os.readlink(path)):
        fail(f"machine-local /Users/ path in {path.relative_to(root)}")
    if path.is_file() and b"/Users/" in path.read_bytes():
        fail(f"machine-local /Users/ path in {path.relative_to(root)}")

print(len(description), len(lines), len(step_numbers))
PY
)" || fail "contract validation failed"
read -r n lines steps <<< "$metrics"
echo "ok: description=$n chars, SKILL.md=$lines lines, steps=$steps"
