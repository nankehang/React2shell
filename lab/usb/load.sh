#!/usr/bin/env bash
# Load the two lab images off the stick and start them. No internet needed.
set -euo pipefail
cd "$(dirname "$0")"

IMG=images/webbook-lab-images.tar.gz

command -v docker >/dev/null || {
  echo "Docker is not installed, or not on PATH." >&2
  echo "Install Docker first - nothing on this stick can do that for you." >&2
  exit 1
}
docker info >/dev/null 2>&1 || {
  echo "Docker is installed but not running. Start it and try again." >&2
  exit 1
}
[ -f "$IMG" ] || {
  echo "$IMG is missing. Copy the WHOLE folder off the stick, not just the scripts." >&2
  exit 1
}

if docker image inspect webbook-lab:vuln   >/dev/null 2>&1 \
&& docker image inspect webbook-lab:patched >/dev/null 2>&1; then
  echo "images already loaded, skipping"
else
  echo "loading images (~250MB, give it a minute)..."
  docker load -i "$IMG"
fi

echo
echo "starting..."
docker compose up -d

echo
echo "  http://localhost:8080   the shop"
echo "  http://localhost:8081   the same shop, one version newer"
echo
echo "Read START-HERE.md. Stop it later with:  docker compose down"
