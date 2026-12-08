#!/usr/bin/env bash
# Convert logbook.md to logbook.pdf with VHDL syntax highlighting and images.
# Requires: pandoc-cli texlive-xetex texlive-latexextra texlive-fontsrecommended
# Usage: scripts/logbook2pdf.sh [input.md] [output.pdf] [highlight-style]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IN="${1:-logbook.md}"
OUT="${2:-logbook.pdf}"
STYLE="${3:-tango}"   # tango, kate, pygments, espresso, breezedark, ...

for cmd in pandoc xelatex; do
  command -v "$cmd" >/dev/null || {
    echo "error: '$cmd' not found. Install with:" >&2
    echo "  Arch:  sudo pacman -S pandoc-cli texlive-xetex texlive-latexextra texlive-fontsrecommended" >&2
    echo "  macOS: brew install pandoc && brew install --cask mactex-no-gui" >&2
    exit 1
  }
done

TMPDIR_PDF="$(mktemp -d "${TMPDIR:-/tmp}/logbook2pdf.XXXXXX")"
HEADER="$TMPDIR_PDF/header.tex"
trap 'rm -rf "$TMPDIR_PDF"' EXIT
cat >"$HEADER" <<'EOF'
\usepackage{fvextra}
\DefineVerbatimEnvironment{Highlighting}{Verbatim}{breaklines,commandchars=\\\{\},fontsize=\small}
\usepackage{float}
\floatplacement{figure}{H}
EOF

# Run from repo root so relative image paths (images/...) resolve
cd "$ROOT"
pandoc "$IN" -o "$OUT" \
  --pdf-engine=xelatex \
  --syntax-highlighting="$STYLE" \
  -H "$HEADER" \
  -V geometry:margin=2cm \
  -V colorlinks=true \
  --toc

echo "Wrote $ROOT/$OUT"
