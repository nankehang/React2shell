#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Step-by-step probe harness for the RSC Flight reply parser.
#
# Teaches the wire format one layer at a time instead of throwing a finished
# payload at the wall. Run it on the projector: every step prints what was
# sent and what came back, for BOTH twins side by side.
#
# It stops at proving the parser surface is reachable and that the two builds
# disagree. It does not carry an execution payload.
#
# Usage:  bash lab/probe.sh
# ---------------------------------------------------------------------------
set -uo pipefail
export MSYS_NO_PATHCONV=1
export MSYS2_ARG_CONV_EXCL='*'

VULN=http://127.0.0.1:8080
PATCHED=http://127.0.0.1:8081

bold() { printf '\n\033[1m%s\033[0m\n' "$1"; }
dim()  { printf '\033[2m%s\033[0m\n' "$1"; }

# --- step 1 -----------------------------------------------------------------
# The action id is a build-specific hash. It changes on every rebuild, so
# never hardcode it — pull it out of the client chunk the page loads.
discover_action_id() {
  local base="$1" html chunks id
  html=$(curl -s "$base/") || return 1
  chunks=$(printf '%s' "$html" | grep -oE '/_next/static/chunks/[^"]+\.js' | sort -u)
  for c in $chunks; do
    id=$(curl -s "$base$c" | grep -oE '"[0-9a-f]{40,42}"' | tr -d '"' | sort -u | head -1)
    [ -n "$id" ] && { printf '%s' "$id"; return 0; }
  done
  return 1
}

bold "STEP 1 — find the Server Action id (it is per-build, never hardcode it)"
AID_VULN=$(discover_action_id "$VULN")   || { echo "  :8080 unreachable"; exit 1; }
AID_PATCHED=$(discover_action_id "$PATCHED") || { echo "  :8081 unreachable"; exit 1; }
echo "  :8080  $AID_VULN"
echo "  :8081  $AID_PATCHED"
dim  "  different hashes: the id is salted per build, not per function"

# --- the request shape ------------------------------------------------------
# Captured from the real newsletter form with a fetch interceptor. Field names
# are <chunkId>_<name>; values starting with \$ are REFERENCES to other chunks:
#   \$@1  a Promise pointing at chunk 1
#   \$K1  the FormData of chunk 1
#   \$1:a:b  chunk 1, then walk .a.b   <-- the surface getOutlinedModel parses
send() {
  local base="$1" aid="$2" arg0="$3" out code
  # Relative path on purpose: MSYS_NO_PATHCONV stops Git Bash rewriting paths,
  # which means an absolute /tmp/... would reach native curl.exe unusable.
  out=".probe-response.tmp"
  code=$(curl -s -o "$out" -w '%{http_code}' -X POST "$base/" \
    -H 'Accept: text/x-component' \
    -H "Next-Action: $aid" \
    -F '1_$ACTION_REF_1=' \
    -F "1_\$ACTION_1:0={\"id\":\"$aid\",\"bound\":\"\$@1\"}" \
    -F '1_$ACTION_1:1=[null]' \
    -F '1_$ACTION_KEY=k1' \
    -F '1_email=probe@example.com' \
    -F "0=$arg0")
  printf '    HTTP %s  %s\n' "$code" "$(head -c 150 "$out" | tr '\n' ' ')"
  rm -f "$out"
}

step() {
  local title="$1" arg0="$2" note="${3:-}"
  bold "$title"
  echo "  field 0 = $arg0"
  [ -n "$note" ] && dim "  $note"
  echo "  :8080 vulnerable"; send "$VULN"    "$AID_VULN"    "$arg0"
  echo "  :8081 patched";    send "$PATCHED" "$AID_PATCHED" "$arg0"
}

step "STEP 2 — baseline: a well-formed, legitimate call" \
     '[null,"$K1"]' \
     'both should answer 200 with the subscribe() return value.
  If this fails, stop: your transport is wrong, not your payload.'

step "STEP 3 — break the argument shape on purpose" \
     '[null,"$1"]' \
     'chunk 0 no longer hands the action its FormData.
  Expect 500 on BOTH twins. This is a control, not a finding.'

step "STEP 4 — walk a path through the reference" \
     '[null,"$1:bound"]' \
     'the ":" segments are a property walk, which IS the syntax
  getOutlinedModel parses. Expect 500 on both again.'

cat <<'TXT'

  ------------------------------------------------------------------
  What steps 3 and 4 do and do not prove

  Both twins answer 500 with "Connection closed." in the container
  log. That is the stream being torn down because the action never
  received usable arguments — the request died BEFORE the interesting
  parsing. So these steps prove the transport and the reference
  syntax, and they prove nothing at all about the vulnerability.

  Say that out loud in class. Learning to tell "my probe failed" from
  "the target is not vulnerable" is most of what separates a working
  tester from someone spraying payloads. The two look identical from
  outside, and here they genuinely are identical.

  Check for yourself:
      docker compose logs --tail=20 webbook
      docker compose logs --tail=20 webbook-patched

  ------------------------------------------------------------------
  STEP 5 — the real differential

  Reaching getOutlinedModel needs a correctly shaped payload, which
  this repo does not ship. Run the one you brought against BOTH:

      <your PoC>  http://127.0.0.1:8080     -> lands, flags come back
      <your PoC>  http://127.0.0.1:8081     -> nothing

  Identical source, identical UI, one version apart. That contrast is
  the whole lesson, and it is far more convincing than any single
  shell on its own.

  ------------------------------------------------------------------
  Blue team

  A digest that is NOT a plain number means someone is using the error
  channel to carry data back out. Normal digests look like '434108181'.

      docker compose logs webbook | grep -E "digest: '[^0-9]"

  Run that after a successful exploitation and you will see the
  exfiltrated output sitting in your own application logs.
  ------------------------------------------------------------------
TXT
