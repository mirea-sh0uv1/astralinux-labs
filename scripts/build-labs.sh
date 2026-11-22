#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RAW_OUT_DIR="${1:-$REPO_ROOT/dist}"

mkdir -p "$RAW_OUT_DIR"
OUT_DIR="$(cd "$RAW_OUT_DIR" && pwd)"

found=0
for dir in "$REPO_ROOT"/lab*/; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  md_file="$dir/$name.md"

  if [ -f "$md_file" ]; then
    found=1
    echo "Building $name -> $OUT_DIR/$name.pdf"
    (
      cd "$dir"

      cleanup() {
        for f in "$REPO_ROOT"/templates/*.typ; do
          [ -e "$f" ] || continue
          base="$(basename "$f")"
          [ -L "./$base" ] && rm -f "./$base"
        done
      }
      trap cleanup EXIT

      # Временно линкуем вспомогательные файлы (photo-lab.typ), чтобы #import "photo-lab.typ" находил их
      for f in "$REPO_ROOT"/templates/*.typ; do
        [ -e "$f" ] || continue
        base="$(basename "$f")"
        [ ! -e "./$base" ] && ln -s "$f" "./$base"
      done

      pandoc "$name.md" \
        --from=markdown \
        --lua-filter="$REPO_ROOT/scripts/simple-images.lua" \
        --pdf-engine=typst \
        --pdf-engine-opt="--root=$REPO_ROOT" \
        --template="$REPO_ROOT/templates/pandoc-photo.typ" \
        --resource-path=".:assets:$REPO_ROOT/templates:$REPO_ROOT" \
        -o "$OUT_DIR/$name.pdf"
    )
  fi
done

if [ "$found" -eq 0 ]; then
  echo "No lab*/lab*.md files found in $REPO_ROOT" >&2
  exit 1
fi
