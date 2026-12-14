#!/bin/sh
# Instala o actualiza el módulo de Waybar para el usuario actual.
set -e
cd "$(dirname "$0")"
dest="${XDG_DATA_HOME:-$HOME/.local/share}/g733-battery-waybar"
install -Dm755 -t "$dest" src/g733-battery src/g733-waybar src/g733-popup
echo "Instalado en $dest."
echo "Si es la primera vez, añade el módulo a la config de Waybar (ver waybar/config.jsonc)."
echo "Si ya estaba en la barra, recarga Waybar: pkill -SIGUSR2 waybar"
