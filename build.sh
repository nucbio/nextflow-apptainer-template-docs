#!/usr/bin/env bash
# Build the documentation website (Quarto) into docs/ (served by GitHub Pages).
#
# Usage: ./build.sh [--preview | --publish -m "message"] [--no-sync]
#   (none)       sync the version, render all *.qmd -> docs/
#   --preview    sync the version, start `quarto preview` (live reload in the browser)
#   --publish    sync, render, then commit everything and push (needs -m "message")
#   --no-sync    keep _variables.yml as it is
#
# Version sync: reads manifest.version and params.container from the template's
# nextflow.config and writes them to _variables.yml (footer, image name).
# Template location: $TEMPLATE_DIR, default ../nextflow-apptainer-template
set -euo pipefail
cd "$(dirname "$0")"

MODE=render MSG="" SYNC=1
while (($#)); do
    case "$1" in
        --preview) MODE=preview; shift ;;
        --publish) MODE=publish; shift ;;
        -m)        MSG=${2:-}; shift 2 || { echo "-m needs a message" >&2; exit 1; } ;;
        --no-sync) SYNC=0; shift ;;
        -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)         echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done
[[ $MODE != publish || -n "$MSG" ]] || { echo "--publish needs -m \"message\"" >&2; exit 1; }
command -v quarto >/dev/null || { echo "quarto not found in PATH (https://quarto.org)" >&2; exit 1; }

# --- version sync from the template -----------------------------------------
TEMPLATE_DIR=${TEMPLATE_DIR:-../nextflow-apptainer-template}
CONFIG="$TEMPLATE_DIR/nextflow.config"
if ((SYNC)); then
    if [[ -f "$CONFIG" ]]; then
        version=$(sed -n "s/^ *version *= *'\([0-9]*\.[0-9]*\.[0-9]*\)'.*/\1/p" "$CONFIG" | head -1)
        image=$(grep -o 'containers/[A-Za-z0-9_]*_v[0-9.]*\.sif' "$CONFIG" | head -1 | xargs -r basename)
        [[ -n "$version" ]] && sed -i "s/^version: .*/version: \"$version\"/" _variables.yml
        [[ -n "$image"   ]] && sed -i "s/^image: .*/image: \"$image\"/"       _variables.yml
        echo "Template $TEMPLATE_DIR: version ${version:-?}, image ${image:-?}"
    else
        echo "Template not found at $TEMPLATE_DIR: version not synced (set TEMPLATE_DIR or use --no-sync)" >&2
    fi
fi

# --- render / preview --------------------------------------------------------
if [[ $MODE == preview ]]; then
    exec quarto preview
fi

quarto render
echo "Rendered: $(pwd)/docs/index.html"

# --- publish -----------------------------------------------------------------
if [[ $MODE == publish ]]; then
    git add -A
    if git diff --cached --quiet; then
        echo "Nothing changed: nothing to commit"
    else
        git commit -q -m "$MSG"
        echo "Committed: $MSG"
    fi
    if git remote get-url origin >/dev/null 2>&1; then
        git push -u origin "$(git rev-parse --abbrev-ref HEAD)"
    else
        echo "No git remote 'origin': committed locally only" >&2
    fi
fi
