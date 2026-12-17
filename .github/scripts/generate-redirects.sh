#!/usr/bin/env bash
# Writes static redirect pages so that these URLs return HTTP 200 on GitHub Pages:
#   /                      -> /manual/<latest>/
#   /manual/               -> /manual/<latest>/
#   /manual/latest/<path>  -> /manual/<latest>/<path>   (one stub per page of the latest version)
#
# Usage: generate-redirects.sh <latest-version> <public-dir> <gh-pages-clone-dir>
set -euo pipefail

LATEST="$1"
PUBLIC="$2"
PAGES="$3"
SITE="https://docs.fluxnova.finos.org"

# Pages of the latest version: use the fresh build if this run built it,
# otherwise the copy already published on gh-pages (e.g. a patch release of an older version).
if [ -d "$PUBLIC/manual/$LATEST" ]; then
  SRC="$PUBLIC/manual/$LATEST"
elif [ -d "$PAGES/manual/$LATEST" ]; then
  SRC="$PAGES/manual/$LATEST"
else
  echo "::error::Cannot find pages for latest version $LATEST" >&2
  exit 1
fi

write_redirect() {
  local file="$1" target="$2"
  mkdir -p "$(dirname "$file")"
  cat > "$file" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Redirecting to the latest Fluxnova documentation</title>
<link rel="canonical" href="${SITE}${target}">
<meta name="robots" content="noindex">
<meta http-equiv="refresh" content="0; url=${target}">
<script>location.replace("${target}" + location.hash);</script>
</head>
<body><p>Redirecting to <a href="${target}">${SITE}${target}</a>.</p></body>
</html>
EOF
}

write_redirect "$PUBLIC/index.html"        "/manual/$LATEST/"
write_redirect "$PUBLIC/manual/index.html" "/manual/$LATEST/"

count=0
while IFS= read -r page; do
  rel="${page#"$SRC"/}"          # e.g. get-started/index.html
  dir="${rel%index.html}"        # e.g. get-started/
  write_redirect "$PUBLIC/manual/latest/$rel" "/manual/$LATEST/$dir"
  count=$((count + 1))
done < <(find "$SRC" -name index.html -type f)

echo "Wrote root, /manual/ and $count /manual/latest/ redirect pages -> /manual/$LATEST/"
