#!/usr/bin/env bash
# Tests scripts/init-secrets.sh, and scripts/init-secrets.ps1 when pwsh is on PATH.
#
# Each case starts from a copy of docker-compose/sample.env. Checked: a second run changes nothing, a published
# websocket key is replaced, a published client secret is refused (kept for the Community Edition), and the
# PowerShell script gives the same result as the bash one.
#
# Usage: scripts/tests/test-init-secrets.sh        (from anywhere inside the repository)
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SAMPLE="$ROOT/docker-compose/sample.env"
KEYS=(KEYCLOAK_BPM_CLIENT_SECRET KEYCLOAK_WEBAPI_CLIENT_SECRET KEYCLOAK_GATEWAY_CLIENT_SECRET KEYCLOAK_MCP_CLIENT_SECRET KEYCLOAK_ADMIN_CLIENT_SECRET KEYCLOAK_TENANT_BPM_CLIENT_SECRET WEBSOCKET_ENCRYPT_KEY)
PUBLISHED_CLIENT_SECRET="e4bdbd25-1467-4f7f-b993-bc4b1944c943"
PUBLISHED_WEBSOCKET_KEY="giert989jkwrgb@DR55"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
failures=0
fail() { echo "FAIL: $*" >&2; failures=$((failures + 1)); }
pass() { echo "ok:   $*"; }

value_of() { sed -n "s/^[[:space:]]*$2=//p" "$1" | tail -n 1 | tr -d '\r'; }
is_hex64() { [[ "$1" =~ ^[0-9a-f]{64}$ ]]; }

# new_env NAME [KEY=VALUE ...]: a copy of sample.env with the given lines added.
new_env() {
  local file="$TMP/$1.env" line
  shift
  cp "$SAMPLE" "$file"
  for line in "$@"; do printf '\n%s\n' "$line" >> "$file"; done
  printf '%s' "$file"
}

run_sh() { bash "$ROOT/scripts/init-secrets.sh" "$@" > "$TMP/last.out" 2>&1; }
run_ps() { pwsh -NoProfile -File "$ROOT/scripts/init-secrets.ps1" "$@" > "$TMP/last.out" 2>&1; }

# A summary of the outcome that does not depend on the random values: per key "hex64", or the value itself.
outcome() {
  local file="$1" key v
  for key in "${KEYS[@]}"; do
    v="$(value_of "$file" "$key")"
    if is_hex64 "$v"; then echo "$key=hex64"; else echo "$key=$v"; fi
  done
}

check_runner() {
  local name="$1" runner="$2" f status

  # 1. A fresh file: every key is generated; a second run changes nothing.
  f="$(new_env "$name-fresh")"
  $runner "$f"; status=$?
  if [ "$status" -ne 0 ]; then fail "$name fresh: exit $status"; cat "$TMP/last.out" >&2; fi
  for key in "${KEYS[@]}"; do
    is_hex64 "$(value_of "$f" "$key")" || fail "$name fresh: $key is not a 64-hex value"
  done
  cp "$f" "$f.first"
  $runner "$f"; status=$?
  if [ "$status" -eq 0 ] && cmp -s "$f" "$f.first"; then pass "$name: second run changes nothing"
  else fail "$name: second run changed the file or failed (exit $status)"; fi
  outcome "$f" > "$TMP/$name.fresh.outcome"

  # 2. A published websocket key is replaced.
  f="$(new_env "$name-ws" "WEBSOCKET_ENCRYPT_KEY=$PUBLISHED_WEBSOCKET_KEY")"
  $runner "$f"; status=$?
  if [ "$status" -eq 0 ] && is_hex64 "$(value_of "$f" WEBSOCKET_ENCRYPT_KEY)"; then
    pass "$name: published websocket key replaced"
  else fail "$name: published websocket key not replaced (exit $status)"; fi
  outcome "$f" > "$TMP/$name.ws.outcome"

  # 3. A published client secret is refused and left as it is.
  f="$(new_env "$name-pub" "KEYCLOAK_BPM_CLIENT_SECRET=$PUBLISHED_CLIENT_SECRET")"
  $runner "$f"; status=$?
  if [ "$status" -eq 1 ] && [ "$(value_of "$f" KEYCLOAK_BPM_CLIENT_SECRET)" = "$PUBLISHED_CLIENT_SECRET" ]; then
    pass "$name: published client secret refused"
  else fail "$name: published client secret not refused (exit $status)"; fi
  outcome "$f" > "$TMP/$name.pub.outcome"

  # 4. Community Edition: its published bpm secret is kept, without an error.
  f="$(new_env "$name-ce" "EDITION=ce" "KEYCLOAK_BPM_CLIENT_SECRET=$PUBLISHED_CLIENT_SECRET")"
  $runner "$f"; status=$?
  if [ "$status" -eq 0 ] && [ "$(value_of "$f" KEYCLOAK_BPM_CLIENT_SECRET)" = "$PUBLISHED_CLIENT_SECRET" ]; then
    pass "$name: Community Edition keeps its published bpm secret"
  else fail "$name: Community Edition bpm secret not kept (exit $status)"; cat "$TMP/last.out" >&2; fi
  outcome "$f" > "$TMP/$name.ce.outcome"

  # 5. A value with characters that sed would interpret is copied to a second file unchanged.
  local a b special='a|b&c\d/e-0123456789abcdef0123456789'
  a="$(new_env "$name-copy-a" "KEYCLOAK_BPM_CLIENT_SECRET=$special")"
  b="$(new_env "$name-copy-b")"
  $runner "$a" "$b"; status=$?
  if [ "$status" -eq 0 ] && [ "$(value_of "$b" KEYCLOAK_BPM_CLIENT_SECRET)" = "$special" ]; then
    pass "$name: value with | & \\ / copied unchanged"
  else fail "$name: special value not copied (exit $status, got '$(value_of "$b" KEYCLOAK_BPM_CLIENT_SECRET)')"; fi
}

check_runner sh run_sh

if command -v pwsh > /dev/null 2>&1; then
  check_runner ps run_ps
  for c in fresh ws pub ce; do
    if diff -u "$TMP/sh.$c.outcome" "$TMP/ps.$c.outcome" > /dev/null; then pass "sh and ps1 agree ($c)"
    else fail "sh and ps1 differ ($c)"; diff -u "$TMP/sh.$c.outcome" "$TMP/ps.$c.outcome" >&2; fi
  done
else
  echo "skip: pwsh not found, init-secrets.ps1 not tested"
fi

if [ "$failures" -gt 0 ]; then echo "$failures check(s) failed" >&2; exit 1; fi
echo "all checks passed"
