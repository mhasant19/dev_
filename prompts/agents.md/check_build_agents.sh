#!/usr/bin/env bash
#
# Smoke check for build_agents.sh: builds AGENTS.md in a temporary folder,
# verifies it is plain Markdown with the chosen rule sets, and checks input
# validation and the overwrite prompt.
#
# Usage: bash check_build_agents.sh

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Answers: name, technologies, frameworks, architectures, deployment, runtime,
# database, package manager, project rules (blank line or end of input ends).
ANSWERS="$(printf '%s\n' 'Demo App' 'python,' 'fastapi' 'onion, modular' 'docker-compose' 'python 3.12' 'postgresql' 'uv' 'Use A & B, always.')"

OUT="$(mktemp -d -p "$WORK")"
(cd "$OUT" && bash "$DIR/build_agents.sh" <<< "$ANSWERS" > /dev/null)
[[ "$(ls -A "$OUT")" == AGENTS.md ]]
F="$OUT/AGENTS.md"
grep -qx '# Repository Instructions' "$F"
grep -qx -- '- \*\*Name:\*\* Demo App' "$F"
grep -qx -- '- Use A & B, always.' "$F"
grep -qx '## Architecture: Modular' "$F"
grep -qx '## Deployment: Docker Compose' "$F"
grep -qx '## Technology: Python' "$F"
grep -qx '## Technology: TypeScript' "$F" && exit 1

# No XML tags leak into the output.
grep -qE '</?[a-z_]+>' "$F" && exit 1

# Makefile recipes keep their tabs.
grep -qP '^\tcd size_api && uv run pytest$' "$F"

# Options are not accepted.
bash "$DIR/build_agents.sh" --inline < /dev/null > /dev/null 2>&1 && exit 1

cd "$WORK"

# Unknown or path-like rule names are rejected.
printf '%s\n' x 'python, nope' | bash "$DIR/build_agents.sh" > /dev/null 2>&1 && exit 1
printf '%s\n' x '../master' | bash "$DIR/build_agents.sh" > /dev/null 2>&1 && exit 1

# Existing files: "n" keeps them, "y" overwrites them.
echo keep > AGENTS.md
printf '%s\n\nn\n' "$ANSWERS" | bash "$DIR/build_agents.sh" > /dev/null 2>&1 && exit 1
[[ "$(cat AGENTS.md)" == keep ]]
printf '%s\n\ny\n' "$ANSWERS" | bash "$DIR/build_agents.sh" > /dev/null 2>&1
grep -q 'Repository Instructions' AGENTS.md

echo "ok"
