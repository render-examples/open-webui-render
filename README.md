# Open WebUI on Render

Deploy [Open WebUI](https://github.com/open-webui/open-webui) to Render with one click. Open WebUI is a self-hosted chat interface for OpenAI, Ollama, and any OpenAI-compatible provider. It supports multiple users, document search (RAG), web search, tools, and model presets.

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/render-examples/open-webui-render)

## What gets deployed

| Resource | Type | Plan | Purpose |
| --- | --- | --- | --- |
| `open-webui` | Web service (Docker) | Standard | Chat UI and API |
| `open-webui-data` | Disk, 10 GB | | Uploaded files |
| `open-webui-db` | Render Postgres 17 | Basic 1 GB | Users, chats, settings, and document embeddings (pgvector) |

The service runs the official `ghcr.io/open-webui/open-webui` image unchanged, with a short start script ([`render-start.sh`](render-start.sh)) that fills in Render-specific settings.

## Deploy

1. Click **Deploy to Render**.
2. Fill in:
   - `WEBUI_ADMIN_EMAIL` (required): the email address for the admin account.
   - `OPENAI_API_KEY` (optional): an OpenAI API key. You can leave it empty and add providers in the app later.
3. Click **Deploy Blueprint**. The first deploy takes a few minutes.
4. When the service is live, copy the generated `WEBUI_ADMIN_PASSWORD` from its **Environment** tab, open `https://<your-service>.onrender.com`, and sign in.

Change the password under **Settings > Account** after you sign in. Changing `WEBUI_ADMIN_EMAIL` or `WEBUI_ADMIN_PASSWORD` later has no effect, because the admin account is only created when the database has no users.

## Add users

Sign-up is closed once the admin account exists. To add people, go to **Admin Panel > Users** and add them, or reopen sign-up under **Admin Panel > Settings > Authentication**. New sign-ups are pending until an admin approves them, unless you change the default role there.

## Add models

- **OpenAI:** set `OPENAI_API_KEY` at deploy time, or add it under **Admin Panel > Settings > Connections**.

> [!IMPORTANT]
> Open WebUI reads settings like `OPENAI_API_KEY` from the environment only on the first deploy, then saves them in the database. After that, changing the variable in the **Environment** tab has no effect. Change these settings in the Admin Panel instead.
- **Other providers:** add any OpenAI-compatible API under **Connections**, such as OpenRouter, Groq, Together, or a [LiteLLM](https://github.com/render-examples/litellm-render) proxy.
- **Ollama:** this deploy doesn't include an Ollama server, so the Ollama connection is off (`ENABLE_OLLAMA_API=false`). If you run Ollama elsewhere, turn it back on under **Connections** and enter its URL. Ollama on CPU is slow for anything but small models.

## Documents

Uploaded files are stored on the disk, and their embeddings in Postgres with pgvector. Embeddings are computed in the service with the image's built-in `all-MiniLM-L6-v2` model, so document search works without an API key. You can switch to an embedding API under **Admin Panel > Settings > Documents**.

## How it works

- **Admin account at startup:** upstream makes the first person to open the site the admin. Here, the admin account is created from `WEBUI_ADMIN_EMAIL` and the generated `WEBUI_ADMIN_PASSWORD` before the site accepts requests, and sign-up is closed. The start script refuses to start if either is missing.
- **CORS limited to your site:** upstream allows any website to call the API with the user's cookies. The start script sets `CORS_ALLOW_ORIGIN` and `WEBUI_URL` to the service's onrender.com address. If you add a custom domain, set both yourself in the **Environment** tab (separate several origins with `;`).
- **Public addresses only for web fetches:** Open WebUI refuses to fetch private, loopback, and link-local addresses when it loads web pages for chats and documents. It checks the resolved address on every connection, so hostnames that resolve to private addresses are refused too. This protection is built into Open WebUI. The template doesn't add it.
- **Disk at `/var/data`:** `DATA_DIR` points there instead of `/app/backend/data`, because the image keeps its embedding and speech models in `/app/backend/data`, and a disk mounted on top would hide them.

**Why the Standard plan:** the service uses about 800 MB with the embedding model loaded. Starter's 512 MB isn't enough.

## Upgrade

Change the image tag in the [`Dockerfile`](Dockerfile) to a newer [release](https://github.com/open-webui/open-webui/releases), then commit. The service redeploys and runs database migrations on startup. Migrations can't be undone, so take a [database backup](https://render.com/docs/postgresql-backups) before a major upgrade.

## Notes

- A disk means the service can't scale to more than one instance, and deploys have a few seconds of downtime.
- Speech-to-text and image generation are off unless you configure them. The image's built-in Whisper model runs on CPU, so it's slow for long recordings.

## License

This template is MIT licensed. Open WebUI uses the [Open WebUI License](https://github.com/open-webui/open-webui/blob/main/LICENSE), which is BSD-3-Clause with an added branding clause: you may not remove or change the "Open WebUI" branding unless your deployment has 50 or fewer users in a rolling 30-day period, you have written permission, or you have an enterprise license. This template doesn't change the branding.
