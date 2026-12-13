#!/bin/sh
# prepare-site.sh SRC SITE RESET
#
# Brings the published repository (SITE, a checkout of `pages`) up to the
# roots merged into main (SRC/root/N.root.json). hobkeep-publish add-root
# publishes a root only if it is the next version and is signed by the
# threshold of the current root and of its own; an identical published
# root is skipped. RESET=true first removes the published metadata and
# targets: only for the one-time move from the test keys to the real root.
set -eu
src=$1
site=$2
reset=$3

if [ "$reset" = true ]; then
  echo "Reset: removing the published metadata and targets"
  rm -rf "$site/metadata" "$site/targets"
fi

[ -d "$src/root" ] || exit 0
for r in $(ls "$src/root" | grep -E '^[0-9]+\.root\.json$' | sort -n); do
  if ! out=$(hobkeep-publish add-root -dir "$site" "$src/root/$r" 2>&1); then
    echo "$out" >&2
    case $out in
    *"different version"*)
      echo "::error::root/$r differs from the published root of that version. For the one-time move from the test keys to the real root, run the sign workflow by hand with reset ticked." ;;
    *) echo "::error::root/$r was not published: $out" ;;
    esac
    exit 1
  fi
  echo "$out"
done
