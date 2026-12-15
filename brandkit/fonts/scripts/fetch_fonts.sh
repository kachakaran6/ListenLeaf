#!/usr/bin/env bash
# Downloads the regional + reading fonts that could NOT be bundled in the kit.
# Needs internet ONCE, at build time. The shipped app still makes zero network font calls.
set -e
cd "$(dirname "$0")/.."
B=https://github.com/google/fonts/raw/main/ofl
mkdir -p NotoSansDevanagari NotoSansGujarati AtkinsonHyperlegible
curl -fL "$B/notosansdevanagari/NotoSansDevanagari%5Bwdth%2Cwght%5D.ttf" -o NotoSansDevanagari/NotoSansDevanagari-Variable.ttf
curl -fL "$B/notosansgujarati/NotoSansGujarati%5Bwdth%2Cwght%5D.ttf"   -o NotoSansGujarati/NotoSansGujarati-Variable.ttf
curl -fL "$B/atkinsonhyperlegible/AtkinsonHyperlegible-Regular.ttf"     -o AtkinsonHyperlegible/AtkinsonHyperlegible-Regular.ttf
curl -fL "$B/atkinsonhyperlegible/AtkinsonHyperlegible-Bold.ttf"        -o AtkinsonHyperlegible/AtkinsonHyperlegible-Bold.ttf
echo "Done. If a URL 404s, download the family from fonts.google.com and save under the SAME file name."
