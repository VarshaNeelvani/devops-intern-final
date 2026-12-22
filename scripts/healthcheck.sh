#!/usr/bin/env bash

set -euo pipefail

URL="${1:-http://localhost:8080}"

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is not installed." >&2
    exit 1
fi

HTTP_STATUS=$(curl --silent --output /dev/null --write-out "%{http_code}" --max-time 5 "$URL" || true)

if [ "$HTTP_STATUS" = "200" ]; then
    echo "Health check passed: $URL returned HTTP 200."
    exit 0
else
    echo "Health check failed: $URL returned HTTP ${HTTP_STATUS:-no response}." >&2
    exit 1
fi

