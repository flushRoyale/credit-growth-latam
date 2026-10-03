#!/usr/bin/env bash
# Render Markdown documents to styled, standalone HTML.
#
#   ./build_html.sh              # converts plan.md
#   ./build_html.sh results.md   # or any other Markdown file(s)
#
# Requires pandoc (https://pandoc.org). Styling comes from
# assets/pandoc-header.html; MathJax is pinned so the output does not change
# under you when the CDN publishes a new release.

set -euo pipefail
cd "$(dirname "$0")"

# MathJax 4 is used rather than pandoc's default 3.x because only 4.x can
# line-break a display equation wider than the text column. Under 3.x the
# regression model in plan.md was clipped at the right edge.
MATHJAX="https://cdn.jsdelivr.net/npm/mathjax@4.1.3/tex-chtml.js"

for src in "${@:-plan.md}"; do
  out="${src%.md}.html"
  # `pagetitle` rather than `title`: pandoc renders `title` as a heading in the
  # body too, which would duplicate the document's own H1.
  title=$(sed -n 's/^# //p' "$src" | head -1)
  pandoc "$src" -o "$out" \
    --standalone \
    --mathjax="$MATHJAX" \
    --include-in-header=assets/pandoc-header.html \
    --metadata pagetitle="${title:-$src}" \
    --metadata lang=en
  echo "$src -> $out"
done
