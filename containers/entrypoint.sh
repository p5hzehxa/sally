#!/bin/sh
set -eu

: "${SALLY_ALIAS:=sally}"
: "${SALLY_NAME:=sally}"
: "${SALLY_HTTP_PORT:=9723}"
: "${SALLY_LOG_LEVEL:=INFO}"
: "${SALLY_WEBHOOK_URL:=}"
: "${SALLY_AUTHORITY_ID:=}"
: "${SALLY_CONFIG_DIR:=/sally/scripts/keri/cf}"
: "${SALLY_CONFIG_FILE:=sally.json}"
: "${SALLY_INCEPT_FILE:=/sally/scripts/sally-incept.json}"
: "${SALLY_ALLOW_INSECURE_WEBHOOK:=false}"

if [ -z "$SALLY_WEBHOOK_URL" ] || [ -z "$SALLY_AUTHORITY_ID" ]; then
  echo "ERROR: SALLY_WEBHOOK_URL and SALLY_AUTHORITY_ID must be configured." >&2
  exit 64
fi

case "$SALLY_HTTP_PORT" in
  ''|*[!0-9]*) echo "ERROR: SALLY_HTTP_PORT must be numeric." >&2; exit 64 ;;
esac
if [ "$SALLY_HTTP_PORT" -lt 1 ] || [ "$SALLY_HTTP_PORT" -gt 65535 ]; then
  echo "ERROR: SALLY_HTTP_PORT must be between 1 and 65535." >&2
  exit 64
fi

case "$SALLY_WEBHOOK_URL" in
  https://*) ;;
  http://127.0.0.1:*|http://localhost:*)
    if [ "$SALLY_ALLOW_INSECURE_WEBHOOK" != "true" ]; then
      echo "ERROR: HTTP webhook is allowed only when SALLY_ALLOW_INSECURE_WEBHOOK=true for local testing." >&2
      exit 64
    fi
    ;;
  *)
    echo "ERROR: SALLY_WEBHOOK_URL must use HTTPS (except explicitly allowed localhost testing)." >&2
    exit 64
    ;;
esac

if [ ! -f "$SALLY_CONFIG_DIR/$SALLY_CONFIG_FILE" ]; then
  echo "ERROR: KERI config file not found: $SALLY_CONFIG_DIR/$SALLY_CONFIG_FILE" >&2
  exit 66
fi
if [ ! -f "$SALLY_INCEPT_FILE" ]; then
  echo "ERROR: inception file not found: $SALLY_INCEPT_FILE" >&2
  exit 66
fi

set -- server start --direct --http "$SALLY_HTTP_PORT" \
  --name "$SALLY_NAME" --alias "$SALLY_ALIAS" \
  --config-dir "$SALLY_CONFIG_DIR" --config-file "$SALLY_CONFIG_FILE" \
  --incept-file "$SALLY_INCEPT_FILE" \
  --web-hook "$SALLY_WEBHOOK_URL" --auth "$SALLY_AUTHORITY_ID" \
  --loglevel "$SALLY_LOG_LEVEL"

if [ -n "${SALLY_PASSCODE:-}" ]; then
  set -- "$@" --passcode "$SALLY_PASSCODE"
fi

exec sally "$@"
