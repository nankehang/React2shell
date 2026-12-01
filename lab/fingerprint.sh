#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Step 1 of the A9 lesson: can you tell what a site is built on, from outside?
# Pure black-box recon against YOUR OWN lab. No exploitation.
# ---------------------------------------------------------------------------
set -uo pipefail
TARGET="${1:-http://127.0.0.1:8080}"

case "$TARGET" in
  http://127.0.0.1:*|http://localhost:*|https://127.0.0.1:*|https://localhost:*) ;;
  *) echo "refusing: this script only points at the local lab (got: $TARGET)"; exit 1 ;;
esac

echo "=== Fingerprinting $TARGET ==="
echo
echo "--- response headers ---"
curl -sSI "$TARGET/" | sed 's/^/    /'

echo
echo "--- framework tells in the HTML ---"
body=$(curl -sS "$TARGET/")
echo "$body" | grep -oE '/_next/static/[a-zA-Z0-9_-]+/' | sort -u | sed 's/^/    build id: /' | head -5
echo "$body" | grep -oE 'self\.__next_f' | head -1 | sed 's/^/    RSC flight payload marker: /'
echo "$body" | grep -c 'script' | sed 's/^/    script tags: /'

echo
echo "--- is the Server Action surface actually live? ---"
# A status code alone proves NOTHING here: an App Router server happily answers
# 200 with the ordinary HTML page when it ignores the Next-Action header.
# The tell is the CONTENT TYPE. Only the Server Action handler replies with the
# RSC flight content type. Body stays empty — this asks "does the handler
# engage", it carries no payload.
hdrs=$(curl -sS -D - -o /dev/null -X POST "$TARGET/" \
        -H 'Next-Action: 0000000000000000000000000000000000000000' \
        -H 'Content-Type: multipart/form-data; boundary=x' --data '')
code=$(printf '%s' "$hdrs" | head -1 | tr -d '\r')
ctype=$(printf '%s' "$hdrs" | grep -i '^content-type:' | tr -d '\r' | head -1)

echo "    $code"
echo "    ${ctype:-content-type: (none)}"
if printf '%s' "$ctype" | grep -qi 'text/x-component'; then
  echo "    => RSC flight response: the Server Action handler IS engaging."
  echo "       This is the deserialization path CVE-2025-55182 lives in."
else
  echo "    => text/html: the handler is NOT engaging, the request fell through"
  echo "       to ordinary page rendering. An app with zero \"use server\""
  echo "       actions in its build never reaches the vulnerable code path."
fi

echo
echo "Note how little of this is version information. From outside you can tell"
echo "Next.js + App Router + RSC, and nothing about WHICH version."
echo "Version truth lives in the lockfile. Run lab/triage.sh"
