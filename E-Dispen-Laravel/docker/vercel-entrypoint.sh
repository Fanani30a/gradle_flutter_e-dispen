#!/usr/bin/env sh
set -eu

PORT_VALUE="${PORT:-80}"

mkdir -p \
  /tmp/bootstrap-cache \
  /tmp/storage/app/private \
  /tmp/storage/app/public \
  /tmp/storage/framework/cache/data \
  /tmp/storage/framework/sessions \
  /tmp/storage/framework/views \
  /tmp/storage/logs

# Generate package & service manifests cleanly inside writable /tmp
CACHE_STORE=array php /var/www/html/artisan package:discover --ansi || true

# Inisialisasi migrasi & seeder awal secara aman di PostgreSQL cloud jika belum tersedia
CACHE_STORE=array php /var/www/html/artisan edispen:ensure-database || true

if [ "$(id -u)" = "0" ]; then
  chown -R www-data:www-data /tmp/bootstrap-cache /tmp/storage
fi

if [ "${PORT_VALUE}" != "80" ]; then
  sed -ri "s/Listen 80/Listen ${PORT_VALUE}/g" /etc/apache2/ports.conf 2>/dev/null || true
  sed -ri "s/<VirtualHost \*:80>/<VirtualHost *:${PORT_VALUE}>/g" /etc/apache2/sites-available/000-default.conf 2>/dev/null || true
fi

exec apache2-foreground
