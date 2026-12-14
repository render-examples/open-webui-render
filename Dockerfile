# Open WebUI on Render.
#
# Runs the official image unchanged, with a small start script that fills in
# Render-specific settings (see render-start.sh).
#
# To upgrade: change the tag to a newer release from
# https://github.com/open-webui/open-webui/releases and redeploy. Database
# migrations run automatically on startup.
FROM ghcr.io/open-webui/open-webui:v0.14.0

COPY render-start.sh /app/render-start.sh

CMD ["bash", "/app/render-start.sh"]
