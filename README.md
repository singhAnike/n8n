# n8n AI Receptionist Starter

This starter project gives you a local setup for:

- n8n
- Postgres
- environment variables via `.env`
- starter database tables for clients, conversations, messages, and appointments

## 1) Create your environment file

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Then fill in your real values.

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
