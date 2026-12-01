#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Step 3 of the A9 lesson: "so what if it RCEs?"
#
# This does NOT exploit anything. It runs commands *as the application user*
# inside the container to show the class exactly what an attacker who reached
# code execution would already hold. Same answer, no weapon in the room.
#
# Usage:  bash lab/blast-radius.sh
# ---------------------------------------------------------------------------
set -uo pipefail
SVC="${1:-webbook}"

# Git Bash on Windows rewrites /app/... into C:/Program Files/Git/app/...
# before it reaches the container. Turn that off; harmless elsewhere.
export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL='*'

run() {
  printf '\n\033[1m$ %s\033[0m\n' "$*"
  docker compose exec -T -u node "$SVC" sh -c "$*" 2>&1 | sed 's/^/    /'
}

printf '\n\033[1m=== What the Webbook process can already reach ===\033[0m\n'
printf 'Running as the same user the Next.js server runs as.\n'

run 'id'
run 'uname -a'
run 'cat /home/node/flag.txt'
run 'env | grep -iE "node_env|next" | head -6'
run 'ls -la /app | head -12'
run 'cat /app/package.json'

cat <<'TXT'

    ------------------------------------------------------------------
    Everything above is what a single unauthenticated HTTP request
    buys an attacker against the vulnerable build: the application's
    secrets, its source, its network position, its credentials.

    Note what it did NOT buy: root, the host filesystem, other
    containers. That is the container boundary doing its job, and it
    is the reason this lab is safe to run. It is also the argument for
    why your production Next.js should not run as root either.
    ------------------------------------------------------------------
TXT
