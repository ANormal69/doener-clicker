#!/bin/sh
# Setzt die Spielversion neu (in index.html und version.txt). Danach sehen laufende Spiele den Hinweis "Neues Update verfügbar".
cd "$(dirname "$0")" || exit 1
v=$(date +%Y%m%d-%H%M)
sed -i "s/const APP_VERSION = \"[^\"]*\"/const APP_VERSION = \"$v\"/" index.html
printf '%s\n' "$v" > version.txt
echo "Version: $v"
