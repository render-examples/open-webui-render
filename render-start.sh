#!/usr/bin/env bash
# Fills in Render-specific settings, then runs Open WebUI's own start script.
set -euo pipefail

# Without an admin account from the environment, the first person to open the
# site becomes the admin. Refuse to start rather than leave that open.
if [[ -z "${WEBUI_ADMIN_EMAIL:-}" || -z "${WEBUI_ADMIN_PASSWORD:-}" ]]; then
  echo "WEBUI_ADMIN_EMAIL and WEBUI_ADMIN_PASSWORD are required. They create the" >&2
  echo "admin account on first startup, before the site accepts requests." >&2
  exit 1
fi

# Render sets RENDER_EXTERNAL_URL to the service's onrender.com address.
# Upstream allows any origin by default. If you add a custom domain, set
# WEBUI_URL and CORS_ALLOW_ORIGIN yourself (separate origins with ";").
if [[ -n "${RENDER_EXTERNAL_URL:-}" ]]; then
  export WEBUI_URL="${WEBUI_URL:-$RENDER_EXTERNAL_URL}"
  export CORS_ALLOW_ORIGIN="${CORS_ALLOW_ORIGIN:-$RENDER_EXTERNAL_URL}"
fi

exec bash /app/backend/start.sh
