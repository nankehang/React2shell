#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# INSTRUCTOR ONLY. Plants the flag into a container that is ALREADY running,
# so you do not have to rebuild just to set or rotate it.
#
# Why this exists: LAB_FLAG is a build arg and .env is gitignored, so a fresh
# `git clone` builds a flag-free lab (on purpose). This is the no-rebuild path
# to the scored version. It also keeps the flag out of image metadata, which
# the build-arg route cannot do: `docker history` on an image built with
# LAB_FLAG set prints the flag in clear text.
#
# Usage:
#   bash lab/plant-flag.sh 'DCS{your_flag_here}' [vuln-container] [patched-container]
#
# Lifetime: the file lives in the container's writable layer. It survives
# `restart` and `stop`/`start`. It is GONE after `down`, `rm`, or any `up`
# that recreates the container — rerun this script then.
# ---------------------------------------------------------------------------
set -euo pipefail

FLAG="${1:-}"
VULN="${2:-webbook-vuln}"
PATCHED="${3:-webbook-patched}"

if [ -z "$FLAG" ]; then
  echo "usage: bash lab/plant-flag.sh 'DCS{...}' [vuln-container] [patched-container]" >&2
  exit 2
fi

# Git Bash on Windows rewrites /app/... into C:/Program Files/Git/app/...
# before it reaches the container. Turn that off; harmless elsewhere.
export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL='*'

if ! docker inspect -f '{{.State.Running}}' "$VULN" 2>/dev/null | grep -q true; then
  echo "ERROR: container '$VULN' is not running. Start the stack first:" >&2
  echo "  docker compose up -d" >&2
  exit 1
fi

# The flag goes in over stdin, never interpolated into a shell string, so a
# quote or a $ inside it cannot break out. chmod 400 leaves the file read-only
# even to its owner, hence the rm first — otherwise a rotation fails.
printf 'LAB_FLAG=%s\n' "$FLAG" \
  | docker exec -i -u node "$VULN" sh -c \
      'rm -f /app/.env && cat > /app/.env && chmod 400 /app/.env'

echo "planted in $VULN:"
docker exec -u node "$VULN" sh -c 'ls -l /app/.env; cat /app/.env' | sed 's/^/    /'

# The patched twin must have nothing to capture: that is what makes
# "did it land on 8080 or 8081?" an unambiguous question.
echo "patched twin ($PATCHED) must be empty:"
if docker exec -u node "$PATCHED" cat /app/.env 2>/dev/null; then
  echo "    WARNING: $PATCHED has a flag too — the lab no longer proves anything." >&2
else
  echo "    no flag — correct"
fi

# Next's env loader only reads /app/.env at startup, so process.env.LAB_FLAG
# stays unset until the server restarts. Restart keeps the writable layer.
docker restart "$VULN" >/dev/null
echo "restarted $VULN — flag now reachable as a file read and as process.env.LAB_FLAG"
