#!/usr/bin/env bash
#
# build_agents.sh
#
# Build project-specific agent instructions by concatenating:
#   1. master.md (preamble and universal rules),
#   2. the project configuration, asked for interactively, and
#   3. every technology / framework / architecture / deployment guideline
#      file enabled in that configuration.
#
# Every source file is plain Markdown, so the output needs no conversion.
# The result is written to AGENTS.md in the current folder. Asks before
# overwriting an existing AGENTS.md.
#
# Usage:
#   bash /path/to/agents.md/build_agents.sh

set -euo pipefail

GUIDELINES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MASTER_MD="$GUIDELINES_DIR/master.md"
FOLDERS=(technologies frameworks architectures deployment)

if [[ $# -gt 0 ]]; then
    echo "error: unexpected argument: $1 (no options are accepted)" >&2
    exit 1
fi

if [[ ! -f "$MASTER_MD" ]]; then
    echo "error: master.md not found at: $MASTER_MD" >&2
    exit 1
fi

# Read one answer from stdin, trimmed. Empty when input ends.
ask() {
    local answer=""
    read -r -p "$1: " answer || true
    read -r answer <<< "$answer" || true
    printf '%s' "$answer"
}

# Ask for comma-separated guideline names from a folder and print them one
# per line. Unknown names are asked again interactively and fail otherwise.
ask_rules() {
    local folder="$1" available names name ok
    available="$(cd "$GUIDELINES_DIR/$folder" && ls -- *.md | sed 's/\.md$//' | paste -sd, - | sed 's/,/, /g')"

    while true; do
        IFS=, read -ra names <<< "$(ask "${folder^} [$available]")"
        ok=true
        for name in "${names[@]}"; do
            read -r name <<< "$name" || true
            [[ -z "$name" ]] && continue
            if [[ "$name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ && -f "$GUIDELINES_DIR/$folder/$name.md" ]]; then
                printf '%s\n' "$name"
            else
                echo "error: unknown $folder entry: $name" >&2
                ok=false
            fi
        done
        $ok && return
        [[ -t 0 ]] || exit 1
    done
}

# Print the project configuration from the answers collected below.
print_project_config() {
    local field rule
    printf '\n## Project configuration\n\n'
    for field in name technologies frameworks architectures deployment runtime database package_manager; do
        if [[ -n "${PROJECT[$field]}" ]]; then
            printf -- '- **%s:** %s\n' "${LABELS[$field]}" "${PROJECT[$field]}"
        fi
    done
    if [[ ${#OVERRIDES[@]} -gt 0 ]]; then
        printf '\n### Project-specific rules\n\n'
        for rule in "${OVERRIDES[@]}"; do
            printf -- '- %s\n' "$rule"
        done
    fi
}

declare -A LABELS=(
    [name]="Name" [technologies]="Technologies" [frameworks]="Frameworks"
    [architectures]="Architectures" [deployment]="Deployment" [runtime]="Runtime"
    [database]="Database" [package_manager]="Package manager"
)

# Collect the project configuration.
declare -A PROJECT ENABLED
OVERRIDES=()
PROJECT[name]="$(ask "Project name")"
for FOLDER in "${FOLDERS[@]}"; do
    ENABLED[$FOLDER]="$(ask_rules "$FOLDER")"
    PROJECT[$FOLDER]="$(paste -sd, - <<< "${ENABLED[$FOLDER]}" | sed 's/,/, /g')"
done
PROJECT[runtime]="$(ask "Runtime (e.g. node, python 3.12)")"
PROJECT[database]="$(ask "Database")"
PROJECT[package_manager]="$(ask "Package manager")"
while RULE="$(ask "Project-specific rule (empty to finish)")" && [[ -n "$RULE" ]]; do
    OVERRIDES+=("$RULE")
done

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

{
    cat "$MASTER_MD"
    print_project_config
    for FOLDER in "${FOLDERS[@]}"; do
        while IFS= read -r NAME; do
            if [[ -n "$NAME" ]]; then
                printf '\n'
                cat "$GUIDELINES_DIR/$FOLDER/$NAME.md"
            fi
        done <<< "${ENABLED[$FOLDER]}"
    done
} > "$TMP"

if [[ -e AGENTS.md ]]; then
    ANSWER=""
    read -r -p "This will overwrite existing AGENTS.md, continue? y/n " ANSWER || true
    if [[ "$ANSWER" != [yY] ]]; then
        echo "Aborted." >&2
        exit 1
    fi
fi

mv "$TMP" AGENTS.md
chmod 644 AGENTS.md
echo "Created AGENTS.md in $PWD"
