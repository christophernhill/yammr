#!/usr/bin/env bash
# Rebuild the self-contained HTML copies of the markdown guides. Keep the two
# in pairs: every docs/<guide>.md ships a docs/<guide>.html built by this
# script, and a change to one guide rebuilds both. Each result is one
# self-contained file: styles, script and diagrams are embedded, so it opens
# from disk with no network access.
# Needs pandoc 3 or later (macOS: brew install pandoc).
set -euo pipefail
cd "$(dirname "$0")"

build() {
    local src="$1" title="$2" out="${1%.md}.html"
    pandoc "$src" \
        --from gfm \
        --to html5 \
        --standalone \
        --embed-resources \
        --toc --toc-depth=2 \
        --syntax-highlighting=none \
        --metadata pagetitle="$title" \
        --metadata lang=en \
        --css assets/style.css \
        --include-after-body assets/after-body.html \
        --output "$out"
    echo "wrote $(pwd)/$out"
}

build setup-guide.md "yammr setup guide"
build developer-guide.md "yammr developer guide"
