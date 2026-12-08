#!/usr/bin/env bash
# Generates the client secrets of an installation, once.
#
# Fills only keys that are empty or missing. It never overwrites a value, so it is safe to run again:
# Keycloak imports a realm only once, and a changed secret would no longer match the realm.
# The one exception is a published WEBSOCKET_ENCRYPT_KEY (see REPLACEABLE), which is replaced.
#
# Usage: ./init-secrets.sh [ENV_FILE ...]
#   Every file gets the same value for each key. A missing file is created from the sample.env beside it.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_ENV_FILES=("$SCRIPT_DIR/../docker-compose/.env")
# One secret per Keycloak client. Keycloak needs each of them when it imports the realm, also for a
# service that this Compose file does not start. The KEYCLOAK_TENANT/ADMIN ones are for multi-tenant
# installations. Last, the key with which forms-flow-bpm encrypts the token on the socket.
KEYS=(KEYCLOAK_BPM_CLIENT_SECRET KEYCLOAK_WEBAPI_CLIENT_SECRET KEYCLOAK_GATEWAY_CLIENT_SECRET KEYCLOAK_MCP_CLIENT_SECRET KEYCLOAK_ADMIN_CLIENT_SECRET KEYCLOAK_TENANT_BPM_CLIENT_SECRET WEBSOCKET_ENCRYPT_KEY)
# Values that were published in earlier releases. They are never generated and never accepted as "set".
PUBLISHED=("e4bdbd25-1467-4f7f-b993-bc4b1944c943" "786001d6-68a8-4519-903c-bc5b5a870d68" "giert989jkwrgb@DR55" "FormsFlow.AI")
# Keys whose published value is replaced with a new one. Nothing stored depends on them; the services that
# share the key read it again on restart. A client secret is different: the realm must change with it.
REPLACEABLE=(WEBSOCKET_ENCRYPT_KEY)
# Community Edition: its realm still has one shared client with the published secret, so these keep it.
CE_PUBLISHED_OK=(KEYCLOAK_BPM_CLIENT_SECRET KEYCLOAK_WEBAPI_CLIENT_SECRET)

if [ "$#" -gt 0 ]; then FILES=("$@"); else FILES=("${DEFAULT_ENV_FILES[@]}"); fi

new_secret() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -hex 32
  else
    od -An -N32 -tx1 /dev/urandom | tr -d ' \n'
  fi
}

# Prints the value of KEY in FILE (last uncommented assignment), without surrounding whitespace, quotes or a
# trailing CR. Keys match case-sensitively, as in Docker Compose. init-secrets.ps1 reads the same way.
read_value() {
  [ -f "$1" ] || return 0
  sed -n "s/^[[:space:]]*$2=//p" "$1" | tail -n 1 | tr -d '\r' \
    | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}

# Sets every KEY= line of FILE to VALUE. awk takes both from the environment, so no character in the value
# (| & \ /) is interpreted. The file is rewritten in place, which keeps its owner.
write_value() {
  local tmp
  tmp="$(mktemp "$1.XXXXXX")"
  KEY="$2" VALUE="$3" awk '
    BEGIN { k = ENVIRON["KEY"]; v = ENVIRON["VALUE"] }
    { line = $0; sub(/^[ \t]+/, "", line); if (index(line, k "=") == 1) print k "=" v; else print $0 }
  ' "$1" > "$tmp" && cat "$tmp" > "$1"
  rm -f "$tmp"
}

# The edition: EDITION from the environment, else the last EDITION= in the given files (install.bash writes it).
edition() {
  local f e="${EDITION:-}"
  if [ -z "$e" ]; then
    for f in "${FILES[@]}"; do
      v="$(read_value "$f" EDITION)"
      if [ -n "$v" ]; then e="$v"; fi
    done
  fi
  printf '%s' "$e" | tr '[:upper:]' '[:lower:]'
}

is_ce_published_ok() {
  local k
  [ "$EDITION_NOW" = "ce" ] || return 1
  for k in "${CE_PUBLISHED_OK[@]}"; do
    if [ "$1" = "$k" ]; then return 0; fi
  done
  return 1
}

is_published() {
  local p
  for p in "${PUBLISHED[@]}"; do
    if [ "$1" = "$p" ]; then return 0; fi
  done
  return 1
}

is_replaceable() {
  local k
  for k in "${REPLACEABLE[@]}"; do
    if [ "$1" = "$k" ]; then return 0; fi
  done
  return 1
}

# True when FILE has no usable value for KEY: empty, or a published value of a replaceable key.
needs_value() {
  local v
  v="$(read_value "$1" "$2")"
  [ -z "$v" ] && return 0
  is_replaceable "$2" && is_published "$v"
}

umask 077
for f in "${FILES[@]}"; do
  if [ ! -f "$f" ]; then
    mkdir -p "$(dirname "$f")"
    if [ -f "$(dirname "$f")/sample.env" ]; then
      cp "$(dirname "$f")/sample.env" "$f"
      echo "created $f from sample.env"
    else
      : > "$f"
      echo "created $f"
    fi
  fi
done

EDITION_NOW="$(edition)"
status=0
for key in "${KEYS[@]}"; do
  value=""
  for f in "${FILES[@]}"; do
    v="$(read_value "$f" "$key")"
    if [ -z "$v" ]; then continue; fi
    if is_published "$v" && is_replaceable "$key"; then
      echo "$key in $f is a published default; it is replaced"
      continue
    fi
    if is_published "$v" && is_ce_published_ok "$key"; then
      echo "$key in $f is the Community Edition's published secret; kept, because its realm still uses it"
    elif is_published "$v"; then
      echo "ERROR: $key in $f is a published default. It is not safe and is left unchanged." >&2
      echo "       Compose install of this repository: Keycloak keeps its realm only in the container. Empty the" >&2
      echo "       value, run this script again, then recreate Keycloak (docker compose up -d --force-recreate keycloak)" >&2
      echo "       so that it imports the realm with the new secret. Users created in that Keycloak are lost." >&2
      echo "       To keep them, rotate it with secure_realm.py (forms-flow-ai-ee, forms-flow-idm/migration/SECURE_REALM.md)." >&2
      status=1
      continue 2
    fi
    if [ -n "$value" ] && [ "$value" != "$v" ]; then
      echo "ERROR: $key has different values in the given files. Nothing was changed for this key." >&2
      status=1
      continue 2
    fi
    value="$v"
  done
  generated=0
  if [ -z "$value" ]; then
    value="$(new_secret)"
    generated=1
  fi
  for f in "${FILES[@]}"; do
    if ! needs_value "$f" "$key"; then continue; fi
    if grep -q "^[[:space:]]*$key=" "$f"; then
      write_value "$f" "$key" "$value"
    else
      printf '\n%s=%s\n' "$key" "$value" >> "$f"
    fi
    chmod 600 "$f" 2>/dev/null || true   # it holds secrets now; umask 077 covers only files created here
    if [ "$generated" -eq 1 ]; then
      echo "$key: generated, written to $f"
    else
      echo "$key: copied to $f"
    fi
  done
  if [ "$generated" -eq 0 ]; then echo "$key: already set, kept"; fi
done
exit "$status"
