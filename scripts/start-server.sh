#!/usr/bin/env bash
set -euo pipefail

export HOME=/home/gnp
export USER=gnp

SERVER_DIR="/opt/games/server"
GAME_PORT="${GNP_GAME_PORT:-7777}"
cd "${SERVER_DIR}"

# Script de lancement natif Linux (nom selon version)
LAUNCH=""
if [ -f "RSDragonwildsServer.sh" ]; then
    LAUNCH="./RSDragonwildsServer.sh"
elif [ -f "RSDragonwilds.sh" ]; then
    LAUNCH="./RSDragonwilds.sh"
else
    echo "❌ Script de lancement Dragonwilds introuvable dans ${SERVER_DIR}"
    find "${SERVER_DIR}" -maxdepth 2 -iname "RSDragonwilds*" | sort || true
    exit 1
fi
chmod +x "${LAUNCH}" 2>/dev/null || true

ARGS=(-log "-Port=${GAME_PORT}")
if [ -n "${GNP_EXTRA_ARGS:-}" ]; then
    # shellcheck disable=SC2206
    EXTRA=( ${GNP_EXTRA_ARGS} )
    ARGS+=( "${EXTRA[@]}" )
fi

cat <<EOF
============================================================
🚀 Lancement RuneScape: Dragonwilds Dedicated Server
➡️ Script    : ${LAUNCH}
➡️ Game port : ${GAME_PORT}/udp
➡️ Config    : RSDragonwilds/Saved/Config/LinuxServer/DedicatedServer.ini
============================================================
EOF

exec "${LAUNCH}" "${ARGS[@]}"
