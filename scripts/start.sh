#!/usr/bin/env bash
set -e

if [ ! -f ".env" ]; then
  echo ".env file not found. Copy .env.example to .env first."
  exit 1
fi

docker compose up -d
echo "Stack started."
echo "Open n8n at http://localhost:5678"
