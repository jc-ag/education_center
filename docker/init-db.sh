#!/bin/bash
set -e

# Wait for MySQL to be available then run updateDB.php once
DB_HOST=${DB_SERVER:-db}
DB_USER=${DB_USERNAME:-root}
DB_PASS=${DB_PASSWORD:-}
DB_NAME=${DB_DATABASE:-}

echo "Waiting for database at ${DB_HOST}..."
for i in {1..60}; do
  if mysqladmin ping -h"${DB_HOST}" -u"${DB_USER}" -p"${DB_PASS}" >/dev/null 2>&1; then
    echo "Database is up"
    break
  fi
  sleep 2
done

echo "Running updateDB.php"
php /var/www/html/updateDB.php || true

echo "Init DB complete"
