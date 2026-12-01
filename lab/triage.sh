#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Step 2 of the A9 lesson: the version you cannot see from outside, and the
# one advisory that matters out of three dozen that do not.
#
# Usage:  bash lab/triage.sh
# ---------------------------------------------------------------------------
set -uo pipefail

# Git Bash on Windows rewrites /app/... into C:/Program Files/Git/app/...
# before it ever reaches the container. Turn that off; harmless elsewhere.
export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL='*'

# GHSA for the React flight-protocol RCE == CVE-2025-55182 (React2Shell)
R2S='GHSA-9qr9-h5gf-34mp'

# Every container-side command goes through `sh -c '...'` for the same reason.
inside() { docker compose exec -T "$1" sh -c "$2" 2>/dev/null; }

banner() { printf '\n\033[1m=== %s ===\033[0m\n' "$1"; }

for svc in webbook webbook-patched; do
  banner "$svc"

  if ! docker compose ps --status running --services 2>/dev/null | grep -qx "$svc"; then
    echo "  not running — start it with: docker compose up -d"
    continue
  fi

  echo "--- what the lockfile actually resolved to ---"
  inside "$svc" 'cat /app/versions.txt' | sed 's/^/    /'

  echo
  echo "--- how many advisories does npm audit report in total? ---"
  total=$(inside "$svc" \
    "grep -oE 'GHSA-[a-z0-9-]+' /app/audit-report.txt | sort -u | wc -l" | tr -dc '0-9')
  echo "    ${total:-0} distinct advisories"
  echo "    <- this is the noise. Nobody patches four dozen things on a Tuesday."

  echo
  echo "--- is React2Shell ($R2S) among them? ---"
  if inside "$svc" "grep -q '$R2S' /app/audit-report.txt"; then
    printf '    \033[1;31mPRESENT — unauthenticated RCE, CVSS 10.0\033[0m\n'
    inside "$svc" "grep -i 'flight protocol' /app/audit-report.txt" | sed 's/^/      /'
    echo "      => this is the one that ends the conversation. Patch today."
  else
    printf '    \033[1;32mabsent — CVE-2025-55182 does not apply to this build\033[0m\n'
  fi
done

banner "the whole lesson, in one line"
cat <<'TXT'
    Two containers. Identical application source. Identical UI.
    One argument different in the Dockerfile:  NEXT_VERSION

    The bug was never in code anyone here wrote. It arrived as a
    transitive dependency, and the only place it was ever visible
    was the lockfile.
TXT
