#!/bin/sh
set -e

APACHE_PORT="${PORT:-80}"
case "$APACHE_PORT" in
  ''|*[!0-9]*)
    echo "Invalid PORT value: $APACHE_PORT" >&2
    exit 1
    ;;
esac

if [ "$APACHE_PORT" -ne 80 ]; then
  sed -i "s/^Listen 80$/Listen ${APACHE_PORT}/" /etc/apache2/ports.conf
  sed -i "s|<VirtualHost \\*:80>|<VirtualHost *:${APACHE_PORT}>|" /etc/apache2/sites-available/000-default.conf
fi

service apache2 start
exec java -jar /app/app.jar
