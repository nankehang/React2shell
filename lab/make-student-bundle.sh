#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Build the archive you hand to students.
#
# It contains the full lab MINUS anything that reveals the flag, because the
# flag has to stay on the instance you control. Anyone holding the image can
# read it straight out without exploiting a thing:
#
#     docker run --rm --entrypoint sh <image> -c 'cat /app/.env'
#
# So: students get the source and the tooling, you keep the flag.
#
# Usage:  bash lab/make-student-bundle.sh
# Output: dist-student/webbook-lab-student.zip
# ---------------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=dist-student
STAGE="$OUT/webbook-lab"
rm -rf "$OUT"
mkdir -p "$STAGE"

echo "staging..."
cp -r webbook "$STAGE/webbook"
rm -rf "$STAGE/webbook/node_modules" "$STAGE/webbook/.next"
# The flag now lives at /app/.env, so a stray webbook/.env on the host would
# ride along inside the copied source tree. Drop it before anything else.
rm -f "$STAGE/webbook/.env" "$STAGE/webbook/.env.local" "$STAGE/webbook/.env.production"
cp -r lab "$STAGE/lab"
# Instructor-only tooling. blast-radius.sh names the flag file's exact path and
# plant-flag.sh sets it, which hands students the second half of the challenge
# for free.
rm -f "$STAGE/lab/make-student-bundle.sh" "$STAGE/lab/blast-radius.sh" \
      "$STAGE/lab/plant-flag.sh"
# TEACHING.md is deliberately NOT copied: it is the lesson plan, which means
# it is the answer key — root cause, patched versions, flag locations, the lot.
cp docker-compose.yml "$STAGE/"
cp .env.example "$STAGE/.env.example"

# README minus the flag section — students should not know what they are
# looking for, or where.
awk '/^## The flag$/{skip=1} /^## Running the demo$/{skip=0} !skip' README.md \
  > "$STAGE/README.md"

cat > "$STAGE/START-HERE.md" <<'TXT'
# Webbook lab — student copy

```bash
docker compose up -d --build     # first build takes ~4 minutes
```

- http://localhost:8080 — the shop
- http://localhost:8081 — the same shop, one version newer

Your job is to work out what the difference between them is, and why one of
them should keep you awake at night.

```bash
bash lab/fingerprint.sh     # what can you tell from outside?
bash lab/triage.sh          # what does the dependency tree say?
bash lab/probe.sh           # the request format, one layer at a time
```

This copy has no flags in it. The scored instance is the one your instructor
is hosting — ask for the address.
TXT

echo "checking for leaked flags..."
if grep -rIn "DCS{" "$STAGE" 2>/dev/null; then
  echo "ABORT: a flag made it into the bundle (see above)" >&2
  exit 1
fi
# Any .env anywhere in the tree, not just at the root — the flag lives in one
# now, and `cp -r webbook` is happy to carry a nested copy.
STRAY=$(find "$STAGE" -name '.env' -o -name '.env.local' -o -name '.env.production')
if [ -n "$STRAY" ]; then
  echo "ABORT: an env file was copied into the bundle:" >&2
  echo "$STRAY" >&2
  exit 1
fi
echo "  clean — no flags, no .env"

echo "archiving..."
ZIP="webbook-lab-student.zip"
if command -v zip >/dev/null 2>&1; then
  (cd "$OUT" && zip -qr "$ZIP" webbook-lab)
elif command -v powershell >/dev/null 2>&1; then
  powershell -NoProfile -Command \
    "Compress-Archive -Path '$OUT/webbook-lab' -DestinationPath '$OUT/$ZIP' -Force"
else
  ZIP="webbook-lab-student.tar.gz"
  tar -czf "$OUT/$ZIP" -C "$OUT" webbook-lab
fi

rm -rf "$STAGE"
echo
echo "done -> $OUT/$ZIP"
du -h "$OUT/$ZIP" 2>/dev/null | sed 's/^/     /'
echo
echo "Hand that to students. Keep .env and the scored instance to yourself."
