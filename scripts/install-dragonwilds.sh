#!/usr/bin/env bash
set -euo pipefail

export HOME=/home/gnp
export USER=gnp

STEAMCMD="/opt/steamcmd/steamcmd.sh"
INSTALL_DIR="/opt/games/server"
APP_ID="${GNP_STEAM_APP_ID:-4019830}"
STEAM_USER="${GNP_STEAM_USER:-anonymous}"
STEAM_PASSWORD="${GNP_STEAM_PASSWORD:-}"

VALIDATE_ARG=()
if [ "${GNP_VALIDATE_FILES:-false}" = "true" ]; then
    VALIDATE_ARG=(validate)
fi

if [ ! -x "${STEAMCMD}" ]; then
    echo "❌ SteamCMD introuvable : ${STEAMCMD}"
    exit 1
fi

mkdir -p "${INSTALL_DIR}" /home/gnp/.steam

# Le serveur dédié Dragonwilds est un produit Steam GRATUIT installable en anonyme.
if [ "${STEAM_USER}" = "anonymous" ] || [ -z "${STEAM_PASSWORD}" ]; then
    LOGIN_ARGS=(+login anonymous)
else
    LOGIN_ARGS=(+login "${STEAM_USER}" "${STEAM_PASSWORD}")
fi

echo "============================================================"
echo "🔄 Installation / mise à jour RuneScape: Dragonwilds"
echo "➡️ AppID       : ${APP_ID}"
echo "➡️ Install dir : ${INSTALL_DIR}"
echo "➡️ User Steam  : ${STEAM_USER}"
echo "➡️ Validate    : ${GNP_VALIDATE_FILES:-false}"
echo "➡️ Plateforme  : Linux natif (pas de ForcePlatformType)"
echo "============================================================"

# Build natif Linux : on NE force PAS la plateforme Windows.
"${STEAMCMD}" \
    +force_install_dir "${INSTALL_DIR}" \
    "${LOGIN_ARGS[@]}" \
    +app_update "${APP_ID}" "${VALIDATE_ARG[@]}" \
    +quit

if [ ! -f "${INSTALL_DIR}/RSDragonwildsServer.sh" ] && [ ! -f "${INSTALL_DIR}/RSDragonwilds.sh" ]; then
    echo "❌ Script de lancement Dragonwilds introuvable après installation."
    echo "➡️ Exécutables/scripts détectés :"
    find "${INSTALL_DIR}" -maxdepth 2 -iname "RSDragonwilds*" | sort || true
    exit 1
fi

echo "✅ RuneScape: Dragonwilds installé / mis à jour."
