#!/usr/bin/env bash
set -e

cd /var/www/html

# Ensure writable directories exist and have proper ownership
mkdir -p /data \
    /var/www/html/storage/app/public \
    /var/www/html/storage/framework/cache \
    /var/www/html/storage/framework/sessions \
    /var/www/html/storage/framework/views \
    /var/www/html/storage/logs \
    /var/www/html/bootstrap/cache

if [ "${DB_CONNECTION:-sqlite}" = "sqlite" ]; then
    DB_FILE="${DB_DATABASE:-/data/database.sqlite}"
    mkdir -p "$(dirname "$DB_FILE")"
    if [ ! -f "$DB_FILE" ]; then
        touch "$DB_FILE"
    fi
fi

# Ensure .env exists for artisan commands even when config comes from container env
if [ ! -f /var/www/html/.env ]; then
    touch /var/www/html/.env
fi

chown -R www-data:www-data /data /var/www/html/storage /var/www/html/bootstrap/cache

# Ensure storage symlink exists
if [ ! -L /var/www/html/public/storage ]; then
    php artisan storage:link --no-interaction || true
fi

# Discover packages, run migrations, and cache framework artifacts
rm -f /var/www/html/bootstrap/cache/*.php
php artisan package:discover --ansi --no-interaction
php artisan migrate --force --no-interaction
php artisan optimize --no-interaction

chown -R www-data:www-data /data /var/www/html/storage /var/www/html/bootstrap/cache

exec "$@"
