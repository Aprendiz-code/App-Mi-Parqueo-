#!/bin/sh
set -e

service apache2 start
exec java -jar /app/app.jar
