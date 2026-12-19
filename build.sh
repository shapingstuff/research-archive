#!/bin/bash
set -e

echo "Building site…"

mkdir -p site/build

# ----------------------------
# 1. Build individual record pages
# ----------------------------

for file in archive/*.md; do
  id=$(basename "$file" .md)
  echo "→ record: $id"

  pandoc "$file" \
    --template=site/template.html \
    -o "site/build/$id.html"
done

# ----------------------------
# 2. Build archive index (markdown)
# ----------------------------

ARCHIVE_MD="site/archive.md"
> "$ARCHIVE_MD"

for file in archive/*.md; do
  title=$(grep '^title:' "$file" | sed 's/title:[[:space:]]*//')
  year=$(grep '^year:' "$file" | sed 's/year:[[:space:]]*//')
  id=$(basename "$file" .md)

  if [[ -n "$title" && -n "$year" ]]; then
    echo "- $year · [$title]($id.html)" >> "$ARCHIVE_MD"
  fi
done

# Sort newest first (numerically by year)
sort -r "$ARCHIVE_MD" -o "$ARCHIVE_MD"

# ----------------------------
# 3. Assemble one-page site
# ----------------------------

echo "Assembling one-page site…"

ONEPAGE="site/onepage.md"
> "$ONEPAGE"

cat site/home.md >> "$ONEPAGE"
echo "" >> "$ONEPAGE"

cat "$ARCHIVE_MD" >> "$ONEPAGE"
echo "" >> "$ONEPAGE"

echo "---" >> "$ONEPAGE"
echo "" >> "$ONEPAGE"
echo "## Log" >> "$ONEPAGE"
echo "" >> "$ONEPAGE"

cat site/log.md >> "$ONEPAGE"

pandoc "$ONEPAGE" \
  --template=site/index-template.html \
  -o site/build/index.html

echo "Build complete."