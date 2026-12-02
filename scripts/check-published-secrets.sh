#!/usr/bin/env bash
# Fails when a client secret that earlier releases published appears in a tracked file.
#
# Both values are public, so any installation that still accepts one is open to everyone. They must
# never come back as a default in a realm, Compose, env, chart or config file.
#
# The files in scripts/published-secrets-allowlist.txt name the values on purpose: they are the
# check itself, the secret generator, the Keycloak startup check, and the installers (Community Edition).
#
# Usage: scripts/check-published-secrets.sh        (from anywhere inside the repository)
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
ALLOWLIST="scripts/published-secrets-allowlist.txt"
PUBLISHED=(
  "e4bdbd25-1467-4f7f-b993-bc4b1944c943"   # forms-flow-ai realm, installer and Helm chart default
  "786001d6-68a8-4519-903c-bc5b5a870d68"   # multi-tenant realm and admin API sample.env default
  "giert989jkwrgb@DR55"                    # WEBSOCKET_ENCRYPT_KEY default (Compose, installers, sample.env)
)
# The Helm chart's old websocket key default, FormsFlow.AI, is not checked here: the product name is
# written that way in ordinary text.

patterns=()
for value in "${PUBLISHED[@]}"; do patterns+=(-e "$value"); done

allowed="$(grep -vE '^[[:space:]]*(#|$)' "$ALLOWLIST" | tr -d '\r' | sort -u)"
found="$(git grep -l -I -F "${patterns[@]}" -- . | sort -u || true)"

status=0
unexpected="$(comm -23 <(printf '%s\n' "$found") <(printf '%s\n' "$allowed") | sed '/^$/d')"
if [ -n "$unexpected" ]; then
  echo "ERROR: a published client secret is in:" >&2
  while IFS= read -r file; do
    git grep -n -I -F "${patterns[@]}" -- "$file" | cut -c1-160 | sed 's/^/  /' >&2
  done <<< "$unexpected"
  echo "Remove the value. Secrets are generated per installation (scripts/init-secrets)." >&2
  echo "If the file must name the value to refuse it, add the file to $ALLOWLIST." >&2
  status=1
fi

stale="$(comm -13 <(printf '%s\n' "$found") <(printf '%s\n' "$allowed") | sed '/^$/d')"
if [ -n "$stale" ]; then
  echo "ERROR: $ALLOWLIST lists files that no longer hold a published secret:" >&2
  printf '%s\n' "$stale" | sed 's/^/  /' >&2
  echo "Remove them from the list, so the list stays as short as it can be." >&2
  status=1
fi

[ "$status" -eq 0 ] && echo "ok: no published client secret outside the $(printf '%s\n' "$allowed" | wc -l | tr -d ' ') allow-listed files"
exit "$status"
