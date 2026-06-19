#!/usr/bin/env bash
set -euo pipefail

export HOME=/home/gnp
export USER=gnp

# ── Defaults ─────────────────────────────────────────────────
export GNP_TZ="${GNP_TZ:-Europe/Paris}"
export GNP_PUID="${GNP_PUID:-1000}"
export GNP_PGID="${GNP_PGID:-1000}"

export GNP_STEAM_APP_ID="${GNP_STEAM_APP_ID:-4019830}"
export GNP_STEAM_USER="${GNP_STEAM_USER:-anonymous}"
export GNP_STEAM_PASSWORD="${GNP_STEAM_PASSWORD:-}"
export GNP_GAME_UPDATE="${GNP_GAME_UPDATE:-true}"
export GNP_VALIDATE_FILES="${GNP_VALIDATE_FILES:-false}"

export GNP_OWNER_ID="${GNP_OWNER_ID:-}"
export GNP_SERVER_NAME="${GNP_SERVER_NAME:-GNP Dragonwilds Server}"
export GNP_WORLD_NAME="${GNP_WORLD_NAME:-GNP World}"
export GNP_ADMIN_PASSWORD="${GNP_ADMIN_PASSWORD:-changeme}"
export GNP_WORLD_PASSWORD="${GNP_WORLD_PASSWORD:-}"

export GNP_GAME_PORT="${GNP_GAME_PORT:-7777}"
export GNP_QUERY_PORT="${GNP_QUERY_PORT:-27015}"
export GNP_EXTRA_ARGS="${GNP_EXTRA_ARGS:-}"

SERVER_DIR="/opt/games/server"

# ── Timezone ─────────────────────────────────────────────────
ln -snf "/usr/share/zoneinfo/${GNP_TZ}" /etc/localtime || true
echo "${GNP_TZ}" > /etc/timezone || true

# ── PUID / PGID ──────────────────────────────────────────────
if [ "$(id -u gnp)" != "${GNP_PUID}" ]; then
    usermod -u "${GNP_PUID}" gnp
fi
if [ "$(id -g gnp)" != "${GNP_PGID}" ]; then
    groupmod -g "${GNP_PGID}" gnp
fi

mkdir -p "${SERVER_DIR}" /opt/games/config /home/gnp/.steam /opt/steamcmd
chown -R gnp:gnp /opt/games /home/gnp /opt/steamcmd

cat <<EOF_BANNER
============================================================
🐉 Démarrage image GNP - RuneScape: Dragonwilds
➡️ User        : gnp (${GNP_PUID}:${GNP_PGID})
➡️ Server dir  : ${SERVER_DIR}
➡️ AppID Steam : ${GNP_STEAM_APP_ID}
➡️ Port        : ${GNP_GAME_PORT}/udp (+ ${GNP_QUERY_PORT} query)
➡️ Owner ID    : ${GNP_OWNER_ID:-(NON DÉFINI ⚠️)}
============================================================
EOF_BANNER

if [ -z "${GNP_OWNER_ID}" ]; then
    echo "⚠️ GNP_OWNER_ID est vide : le serveur Dragonwilds NE DÉMARRERA PAS sans Owner ID."
    echo "➡️ Récupère ton Player ID en jeu (bas du menu Paramètres) et renseigne GNP_OWNER_ID."
fi

# ── Installation / mise à jour via SteamCMD ──────────────────
if [ "${GNP_GAME_UPDATE}" = "true" ] || [ ! -f "${SERVER_DIR}/RSDragonwildsServer.sh" ]; then
    gosu gnp /scripts/install-dragonwilds.sh
else
    echo "⏭️ Mise à jour ignorée (GNP_GAME_UPDATE=false et serveur présent)."
fi

# ── Génération de la configuration ───────────────────────────
gosu gnp /scripts/write-config.sh

exec gosu gnp /scripts/start-server.sh
