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
# Output: dist-student/webbook-lab-student.zip  (or .tar.gz when zip is absent)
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
# for free. lab/usb/ is the USB loader: it belongs at the root of the stick,
# next to the images it loads, not inside a source-only bundle.
rm -f "$STAGE/lab/make-student-bundle.sh" "$STAGE/lab/make-usb-bundle.sh" \
      "$STAGE/lab/blast-radius.sh" "$STAGE/lab/plant-flag.sh"
rm -rf "$STAGE/lab/usb"
# TEACHING.md is deliberately NOT copied: it is the lesson plan, which means
# it is the answer key — root cause, patched versions, flag locations, the lot.
# Nor is .env.example: its only job is to advertise LAB_FLAG to whoever runs
# the scored build, and students never do.
cp docker-compose.yml "$STAGE/"

# webbook/Dockerfile and docker-compose.yml both have to ship — students build
# from them — and both named the flag's exact path, which made the claim above
# false for anyone who opened them. Strip the flag steps instead: LAB_FLAG is
# always empty on a student build, so they were dead code in this copy anyway.
awk '/^# The flag\./{skip=1} skip&&/^    fi$/{skip=0; next} !skip' \
    "$STAGE/webbook/Dockerfile" > "$STAGE/webbook/Dockerfile.tmp"
mv "$STAGE/webbook/Dockerfile.tmp" "$STAGE/webbook/Dockerfile"
awk '/^        # The flag/{skip=1} skip&&/^        LAB_FLAG:/{skip=0; next} !skip' \
    "$STAGE/docker-compose.yml" > "$STAGE/docker-compose.tmp"
mv "$STAGE/docker-compose.tmp" "$STAGE/docker-compose.yml"

# README minus the flag section, minus anything fenced off as instructor-only,
# minus the Layout lines for tooling students do not get. Students should not
# know what they are looking for, or where.
awk '/<!-- instructor -->/{ins=1; next}
     /<!-- \/instructor -->/{ins=0; next}
     /^## The flag$/{skip=1}
     /^## Running the demo$/{skip=0}
     !skip && !ins' README.md \
  | grep -v "(instructor only)" \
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
# The flag's path, not just its value. Both shipped files named it before, so
# assert the strip above actually happened rather than trusting it.
if grep -rIn "LAB_FLAG\|/app/\.env" "$STAGE" 2>/dev/null; then
  echo "ABORT: the flag's location leaked into the bundle (see above)" >&2
  exit 1
fi
echo "  clean — no flag value, no env file, no flag path"

# make-usb-bundle.sh needs the staged tree, not an archive: it builds the
# offline images from this exact stripped source so the USB copy and the
# student copy cannot drift apart.
if [ "${STAGE_ONLY:-0}" = "1" ]; then
  echo
  echo "stage kept at $STAGE (STAGE_ONLY=1), not archiving"
  exit 0
fi

echo "archiving..."
# Order matters. PowerShell's Compress-Archive writes entry names with
# backslashes, which Linux `unzip` warns about and some tools refuse outright
# — and the classroom runs Kali. Use it only if nothing else is available.
if command -v zip >/dev/null 2>&1; then
  ZIP="webbook-lab-student.zip"
  (cd "$OUT" && zip -qr "$ZIP" webbook-lab)
elif command -v tar >/dev/null 2>&1; then
  ZIP="webbook-lab-student.tar.gz"
  tar -czf "$OUT/$ZIP" -C "$OUT" webbook-lab
else
  ZIP="webbook-lab-student.zip"
  powershell -NoProfile -Command \
    "Compress-Archive -Path '$OUT/webbook-lab' -DestinationPath '$OUT/$ZIP' -Force"
  echo "  note: made with Compress-Archive — entry paths use backslashes;" >&2
  echo "        tell students to extract with 'unzip' and ignore the warning." >&2
fi

rm -rf "$STAGE"
echo
echo "done -> $OUT/$ZIP"
du -h "$OUT/$ZIP" 2>/dev/null | sed 's/^/     /'
echo
echo "Hand that to students. Keep .env and the scored instance to yourself."
