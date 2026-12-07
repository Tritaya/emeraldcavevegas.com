#!/bin/sh
# Netlify build step: copy ONLY the public files into _public/ (the publish directory).
# Notes, research, scripts, analysis JSON and netlify/ stay in the repo and are never served
# (edge functions keep working from netlify/). Owner rule: never ship how a page was made.
# Add a new public file type here, never by publishing the repo root again.
set -eu
cd "$(dirname "$0")" || exit 1
OUT=_public
# JSON files the site's own pages load at runtime: site files, published as they are.
RUNTIME_JSON=""
rm -rf "$OUT"
mkdir -p "$OUT"
# Pages, styles, browser scripts, images, fonts and media at any depth; working folders skipped.
find . \( -path ./.git -o -path ./.netlify -o -path ./netlify -o -path "./$OUT" -o -path ./node_modules \
  -o -path ./scripts -o -name __pycache__ -o -path ./img/raw \) -prune -o -type f \( \
  -iname '*.html' -o -iname '*.css' -o -iname '*.js' -o -iname '*.webp' -o -iname '*.png' -o -iname '*.jpg' \
  -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.svg' -o -iname '*.avif' -o -iname '*.ico' \
  -o -iname '*.woff' -o -iname '*.woff2' -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.pdf' \) -print |
while IFS= read -r f; do
  mkdir -p "$OUT/$(dirname "$f")"
  cp "$f" "$OUT/$f"
done
# Top level: robots, sitemap, redirect / header rules, manifest
for f in ./robots.txt ./sitemap*.xml ./_redirects ./_headers ./*.webmanifest ./manifest.json ./ads.txt; do
  if [ -f "$f" ]; then cp "$f" "$OUT/"; fi
done
# IndexNow key file: a 32-hex-character name ending .txt
for f in ./*.txt; do
  case "$(basename "$f")" in
    [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f].txt)
      cp "$f" "$OUT/" ;;
  esac
done
for f in $RUNTIME_JSON; do
  if [ -f "$f" ]; then mkdir -p "$OUT/$(dirname "$f")"; cp "$f" "$OUT/$f"; fi
done
echo "published: $(find "$OUT" -type f | wc -l) files"
