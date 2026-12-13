#!/bin/bash
set -euo pipefail

# see https://www.home-assistant.io/getting-started/onboarding/
# NB the API that handles the onboarding is at:
#     https://github.com/home-assistant/core/blob/2026.12.2/homeassistant/components/onboarding/views.py#L45

HA_IP="${HA_IP:?HA_IP is required}"
HA_BASE_URL="http://${HA_IP}"
HA_USERNAME="${HA_USERNAME:?HA_USERNAME is required}"
HA_PASSWORD="${HA_PASSWORD:?HA_PASSWORD is required}"
HA_LANGUAGE="${HA_LANGUAGE:-en}"
HA_CLIENT_ID="${HA_BASE_URL}"

# NB since this is executed right after the VM is created, we need to wait for
#    Home Assistant Operating System (HAOS) to download Home Assistant (HA) and
#    for the API to be ready before we can onboard.
echo "==> Waiting for Home Assistant to be ready at ${HA_BASE_URL}..."
for i in $(seq 1 120); do
  if curl -sf "${HA_BASE_URL}/api/onboarding" >/dev/null 2>&1; then
    break
  fi
  if [ "$i" -eq 120 ]; then
    echo "ERROR: API not reachable after 120 attempts" >&2
    exit 1
  fi
  sleep 10
done

echo "==> Creating the ${HA_USERNAME} user..."
USER_RESPONSE="$(curl -sS \
  -X POST \
  "${HA_BASE_URL}/api/onboarding/users" \
  -H "Content-Type: application/json" \
  -d "$(jq -nc \
    --arg c "$HA_CLIENT_ID" \
    --arg u "$HA_USERNAME" \
    --arg p "$HA_PASSWORD" \
    --arg l "$HA_LANGUAGE" \
    '{client_id:$c, name:$u, username:$u, password:$p, language:$l}')")"
AUTH_CODE="$(echo "$USER_RESPONSE" | jq -r '.auth_code // empty')"
[ -z "$AUTH_CODE" ] && { echo "ERROR: user creation failed: $USER_RESPONSE" >&2; exit 1; }

echo "==> Exchanging auth_code for access_token ..."
TOKEN_RESPONSE="$(curl -sS \
  -X POST \
  "${HA_BASE_URL}/auth/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data-urlencode "client_id=${HA_CLIENT_ID}" \
  --data-urlencode "grant_type=authorization_code" \
  --data-urlencode "code=${AUTH_CODE}")"
ACCESS_TOKEN=$(echo "$TOKEN_RESPONSE" | jq -r '.access_token // empty')
[ -z "$ACCESS_TOKEN" ] && { echo "ERROR: token exchange failed: $TOKEN_RESPONSE" >&2; exit 1; }

for STEP in core_config analytics integration; do
  echo "==> Completing ${STEP}..."
  case "$STEP" in
    integration)
      BODY="$(jq -nc \
        --arg c "$HA_CLIENT_ID" \
        '{client_id:$c, redirect_uri:($c + "/auth/external/callback")}')"
      ;;
    *)
      BODY='{}'
      ;;
  esac
  HTTP_CODE="$(curl -sS \
    -o /dev/null \
    -w "%{http_code}" \
    -X POST \
    "${HA_BASE_URL}/api/onboarding/${STEP}" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    -d "$BODY")"
  if [ "$HTTP_CODE" != "200" ] && [ "$HTTP_CODE" != "201" ]; then
    echo "WARN: ${STEP} returned HTTP ${HTTP_CODE} (may already be done)" >&2
  fi
done

echo "==> Onboarding complete."
