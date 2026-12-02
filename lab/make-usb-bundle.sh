#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Build a USB folder students can run with NO INTERNET.
#
# The source bundle (lab/make-student-bundle.sh) still needs the npm registry:
# `docker compose up --build` downloads two dependency trees. In a room with no
# internet, or 30 laptops sharing one uplink, that is where the lesson dies.
# So this ships the two images pre-built instead: docker load, then up.
#
# What ends up on the stick:
#   images/webbook-lab-images.tar.gz   both twins, docker save | gzip  (~250MB)
#   docker-compose.yml                 image-based, no build step
#   docker-compose.build.yml           the online path, if they do have a link
#   load.sh / load.ps1                 load the images and start the stack
#   lab/ webbook/ README.md START-HERE.md
#
# The images are built from the STRIPPED student Dockerfile, so neither the
# flag nor its path is in the layers or in the image history. Verified below,
# not assumed: a flag on a USB stick is a flag in thirty pockets.
#
# Usage:  bash lab/make-usb-bundle.sh
# Output: dist-usb/webbook-lab-usb/   (copy that whole folder to the stick)
# ---------------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")/.."

VULN_TAG=webbook-lab:vuln
PATCHED_TAG=webbook-lab:patched
OUT=dist-usb
USB="$OUT/webbook-lab-usb"
SRC=dist-student/webbook-lab

export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL='*'

command -v docker >/dev/null || { echo "docker not found" >&2; exit 1; }

echo "==> staging the student tree (same stripping, same leak checks)"
STAGE_ONLY=1 bash lab/make-student-bundle.sh | sed 's/^/    /'
[ -d "$SRC" ] || { echo "staging did not produce $SRC" >&2; exit 1; }

echo
echo "==> building both twins from the stripped student Dockerfile"
docker build -q --build-arg NEXT_VERSION=15.1.0 -t "$VULN_TAG"    "$SRC/webbook" >/dev/null
docker build -q --build-arg NEXT_VERSION=15.1.9 -t "$PATCHED_TAG" "$SRC/webbook" >/dev/null
docker images webbook-lab --format '    {{.Repository}}:{{.Tag}}  {{.Size}}'

echo
echo "==> proving the images carry no flag"
for tag in "$VULN_TAG" "$PATCHED_TAG"; do
  if docker history --no-trunc "$tag" | grep -qE 'DCS\{|LAB_FLAG|/app/\.env'; then
    echo "ABORT: $tag has the flag or its path in image metadata" >&2
    exit 1
  fi
  if docker run --rm --entrypoint sh "$tag" -c 'test -e /app/.env' 2>/dev/null; then
    echo "ABORT: $tag contains /app/.env" >&2
    exit 1
  fi
  echo "    $tag - no flag in layers, none in history"
done

echo
echo "==> assembling $USB"
rm -rf "$OUT"
mkdir -p "$USB/images"
cp -r "$SRC/lab"     "$USB/lab"
cp -r "$SRC/webbook" "$USB/webbook"
cp "$SRC/README.md"  "$USB/README.md"
# The online path, kept under a second name so `docker compose up` cannot
# accidentally start a 4-minute build in a room with no uplink.
cp "$SRC/docker-compose.yml" "$USB/docker-compose.build.yml"
cp docker-compose.offline.yml "$USB/docker-compose.yml"
cp lab/usb/load.sh            "$USB/load.sh"
cp lab/usb/load.ps1           "$USB/load.ps1"
cp lab/usb/START-HERE.md      "$USB/START-HERE.md"
# Belt and braces: the staging step already drops lab/usb, since these three
# belong at the root of the stick next to the images they load.
rm -rf "$USB/lab/usb"
echo "    compose, load.sh, load.ps1, START-HERE.md"

echo
echo "==> saving images (this is the slow part, a few minutes)"
docker save "$VULN_TAG" "$PATCHED_TAG" \
  | gzip -1 > "$USB/images/webbook-lab-images.tar.gz"
ls -lh "$USB/images/webbook-lab-images.tar.gz" | awk '{print "    " $9 "  " $5}'

echo
echo "==> final sweep over everything going on the stick"
if grep -rIn 'DCS{\|LAB_FLAG\|/app/\.env' "$USB" --exclude='*.tar.gz' 2>/dev/null; then
  echo "ABORT: the flag or its path leaked onto the USB tree (see above)" >&2
  exit 1
fi
# The saved layers too, not just the files beside them.
if gzip -dc "$USB/images/webbook-lab-images.tar.gz" | grep -qa 'DCS{'; then
  echo "ABORT: a flag is inside the saved images" >&2
  exit 1
fi
echo "    clean - no flag value, no flag path, nothing in the image tar"

rm -rf dist-student
echo
echo "done -> $USB"
du -sh "$USB" 2>/dev/null | sed 's/^/     /'
echo
echo "Copy that folder to the stick. Keep .env and the scored instance to yourself."
