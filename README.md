# n8n AI Receptionist Starter

This starter project gives you a local setup for:

- n8n
- Postgres
- environment variables via `.env`
- starter database tables for clients, conversations, messages, and appointments

## 1) Create your environment file

Open `.env` and fill in your real values. If you want a clean start, you can delete the existing values and paste the template below.

```env
# ---------- Timezone ----------
GENERIC_TIMEZONE=Asia/Kolkata
TZ=Asia/Kolkata

# ---------- n8n ----------
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http
N8N_EDITOR_BASE_URL=http://localhost:5678
# Example after starting ngrok: https://your-subdomain.ngrok-free.app/
WEBHOOK_URL=http://localhost:5678/
N8N_ENCRYPTION_KEY=change-this-to-a-long-random-string
N8N_SECURE_COOKIE=false
N8N_DIAGNOSTICS_ENABLED=false
N8N_PERSONALIZATION_ENABLED=false
N8N_RUNNERS_AUTH_TOKEN=change-this-to-a-long-random-string

# ---------- Postgres ----------
POSTGRES_USER=n8n
POSTGRES_PASSWORD=change-me
POSTGRES_DB=ai_receptionist
POSTGRES_PORT=5433

# ---------- OpenAI ----------
OPENAI_API_KEY=sk-xxxxxxxxxxxxxxxx

# ---------- Twilio ----------
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_PHONE_NUMBER=+10000000000
TWILIO_WHATSAPP_NUMBER=whatsapp:+14155238886

# ---------- Google OAuth ----------
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
GOOGLE_REDIRECT_URI=

# ---------- Optional CRM ----------
HUBSPOT_API_KEY=
AIRTABLE_API_KEY=
AIRTABLE_BASE_ID=
```

**What each variable does (and which ones are required)**

Minimum required to boot the stack:
- `GENERIC_TIMEZONE` and `TZ`: Timezone used by n8n and containers. Use an IANA name like `America/New_York` or `Asia/Kolkata`.
- `N8N_HOST`, `N8N_PORT`, `N8N_PROTOCOL`, `N8N_EDITOR_BASE_URL`: Tell n8n where it is running so it can generate correct URLs in the UI and webhooks. For local dev, keep `localhost`, `5678`, `http`, and `http://localhost:5678`.
- `WEBHOOK_URL`: Base URL that external services use to call your workflows. For local dev, `http://localhost:5678/` works. It should include a trailing slash.
- `N8N_ENCRYPTION_KEY`: Required by n8n to encrypt credentials. Make it long and random. Changing it later will invalidate previously stored credentials.
- `N8N_SECURE_COOKIE`: Keep `false` for local HTTP. Set to `true` only when you are serving n8n over HTTPS.
- `N8N_DIAGNOSTICS_ENABLED` and `N8N_PERSONALIZATION_ENABLED`: Optional n8n telemetry/personalization toggles. These can stay `false`.
- `N8N_RUNNERS_AUTH_TOKEN`: Token for n8n task runners. Keep a long random value even if you are not using runners.
- `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `POSTGRES_PORT`: Database credentials for the Postgres container. Keep them consistent with your `docker-compose.yml`.

Required for AI workflows:
- `OPENAI_API_KEY`: Needed by the OpenAI nodes or HTTP requests in your workflows. Without it, any AI step will fail.

Required for Twilio workflows:
- `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`: Your Twilio API credentials used by webhook validation and API calls.
- `TWILIO_PHONE_NUMBER`: E.164 format (e.g., `+14155551234`) for voice calls.
- `TWILIO_WHATSAPP_NUMBER`: WhatsApp sender number, usually `whatsapp:+14155238886` in the sandbox.

Required only if you connect Google Calendar:
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`: From your Google Cloud OAuth app.
- `GOOGLE_REDIRECT_URI`: Must match the redirect URI configured in Google Cloud. In n8n, this is typically your n8n base URL plus `/rest/oauth2-credential/callback`.

Optional CRM integrations:
- `HUBSPOT_API_KEY`, `AIRTABLE_API_KEY`, `AIRTABLE_BASE_ID`: Only needed if you build HubSpot or Airtable nodes into your workflows.

If you are using ngrok:
- Set `WEBHOOK_URL`, `N8N_EDITOR_BASE_URL`, `N8N_HOST`, and `N8N_PROTOCOL` to your ngrok URL (see section 4 below), then restart the stack.

## 2) Start the stack

```bash
docker compose up -d
```

Open n8n at:

```text
http://localhost:5678
```

## 3) Stop the stack

```bash
docker compose down
```

## 4) Expose local webhooks for Twilio testing

Install and run ngrok:

```bash
ngrok http 5678
```

Then update `.env`:

```env
WEBHOOK_URL=https://YOUR-NGROK-URL.ngrok-free.app/
N8N_EDITOR_BASE_URL=https://YOUR-NGROK-URL.ngrok-free.app/
N8N_HOST=YOUR-NGROK-URL.ngrok-free.app
N8N_PROTOCOL=https
N8N_SECURE_COOKIE=false
```

Restart after updating:

```bash
docker compose down
docker compose up -d
```

## 5) Database tables

The SQL file in `db/init/001_init.sql` creates:

- clients
- conversations
- messages
- appointments

## 6) Recommended first n8n workflows

Create these workflows inside n8n:

### A. WhatsApp inbound
Webhook path:
```text
/twilio/whatsapp/inbound
```

Suggested node order:

1. Webhook
2. Set (extract sender + message body)
3. Postgres (lookup client by phone)
4. If (existing vs new)
5. OpenAI / HTTP Request
6. Google Calendar
7. Postgres insert/update
8. Respond to Webhook

### B. Voice incoming
Webhook path:
```text
/twilio/voice/incoming
```

Suggested flow:

1. Webhook
2. Respond with TwiML
3. Gather speech
4. Send result to another webhook
5. OpenAI extraction
6. Calendar lookup
7. DB logging
8. Respond with TwiML

## 7) Twilio setup

### WhatsApp sandbox
In Twilio console, set the inbound message webhook to:

```text
https://YOUR-NGROK-URL.ngrok-free.app/webhook/twilio/whatsapp/inbound
```

### Voice number
Set the voice webhook to:

```text
https://YOUR-NGROK-URL.ngrok-free.app/webhook/twilio/voice/incoming
```

## 8) Notes

- Keep secrets only in `.env`
- Do not commit `.env`
- For production, move from ngrok to a real domain + HTTPS reverse proxy
- Use n8n credentials UI for OAuth connections where possible
