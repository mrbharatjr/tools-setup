#!/bin/bash
# Official Activepieces Backup Script
set -e

BACKUP_DIR="./backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "📦 Backing up database..."
if [ -f ".env" ]; then
    source .env
    PGPASSWORD="$AP_POSTGRES_PASSWORD" docker compose exec -T postgres pg_dump -U "$AP_POSTGRES_USERNAME" -d "$AP_POSTGRES_DATABASE" > "$BACKUP_DIR/db.sql"
    echo "✓ Database saved"
else
    echo "❌ .env file not found. Please copy .env.example to .env and fill secrets."
    exit 1
fi

echo "📦 Backing up configuration..."
cp .env "$BACKUP_DIR/.env"
cp docker-compose.yml "$BACKUP_DIR/docker-compose.yml"

echo "✅ Backup Complete: $BACKUP_DIR"
