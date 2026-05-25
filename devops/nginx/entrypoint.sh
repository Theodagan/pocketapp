#!/bin/sh
set -e

: "${UPLOAD_BODY_LIMIT:=20MB}"

if ! printf '%s\n' "$UPLOAD_BODY_LIMIT" | grep -Eq '^[0-9]+([kKmMgG][bB]?)?$'; then
    printf '%s\n' "Invalid UPLOAD_BODY_LIMIT: expected integer bytes or K/KB/M/MB/G/GB value, got \"$UPLOAD_BODY_LIMIT\"" >&2
    exit 1
fi

NGINX_UPLOAD_BODY_LIMIT="$(printf '%s' "$UPLOAD_BODY_LIMIT" | sed -E 's/[bB]$//')"
export NGINX_UPLOAD_BODY_LIMIT

envsubst '${NGINX_UPLOAD_BODY_LIMIT}' < /etc/nginx/templates/default.conf.template > /etc/nginx/conf.d/default.conf

mkdir -p /usr/share/nginx/html
cat > /usr/share/nginx/html/config.js <<EOF
window.__APP_CONFIG = { pocketBaseUrl: "${POCKETBASE_URL:-/pb}" };
EOF

exec "$@"
