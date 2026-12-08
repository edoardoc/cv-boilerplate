#!/usr/bin/env bash
# Build the full CV and the one-page variant as edcv<letter>.pdf / edcv<letter>1.pdf.
# Usage: scripts/build-versions.sh [letter]
# Without a letter, the next letter after the highest edcv*.pdf found in the
# repo root or the output directory (~/Desktop) is used.
# Set OUT_DIR to change the output directory.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out_dir="${OUT_DIR:-$HOME/Desktop}"
cd "$root"

alphabet=abcdefghijklmnopqrstuvwxyz

next_letter() {
  local best="" dir file base letter rest

  for dir in "$root" "$out_dir"; do
    for file in "$dir"/edcv?.pdf "$dir"/edcv?1.pdf; do
      [ -e "$file" ] || continue
      base="$(basename "$file")"
      [[ "$base" =~ ^edcv([a-z])1?\.pdf$ ]] || continue
      letter="${BASH_REMATCH[1]}"
      if [[ -z "$best" || "$letter" > "$best" ]]; then
        best="$letter"
      fi
    done
  done

  if [[ -z "$best" ]]; then
    printf 'a'
    return
  fi

  rest="${alphabet#*"$best"}"
  if [[ -z "$rest" ]]; then
    echo "error: no letters left after '$best'" >&2
    exit 1
  fi
  printf '%s' "${rest:0:1}"
}

letter="${1:-$(next_letter)}"
if [[ ! "$letter" =~ ^[a-z]$ ]]; then
  echo "error: version letter must be a single letter a-z (got '$letter')" >&2
  exit 1
fi

mkdir -p "$out_dir"
full="$out_dir/edcv${letter}.pdf"
one_page="$out_dir/edcv${letter}1.pdf"

echo "Building $full (full CV)..."
make --no-print-directory check
pandoc details.yml \
  -o "$full" \
  --template=template.tex \
  --from=markdown \
  --pdf-engine=xelatex

echo "Building $one_page (one-page CV)..."
(
  cd variants/one-page
  pandoc details.yml \
    -o "$one_page" \
    --template=template.tex \
    --from=markdown \
    --pdf-engine=xelatex
)

echo "Done: $full, $one_page"
