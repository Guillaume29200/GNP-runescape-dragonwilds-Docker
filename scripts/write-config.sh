#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="/opt/games/server"
CONFIG_DIR="/opt/games/config"
INI_DIR="${SERVER_DIR}/RSDragonwilds/Saved/Config/LinuxServer"
INI_FILE="${INI_DIR}/DedicatedServer.ini"

mkdir -p "${INI_DIR}" "${CONFIG_DIR}"

# Section + clés officielles (cf. doc Nodecraft / XGamingServer) :
#   [/Script/Dominion.DedicatedServerSettings]
#   OwnerId / ServerName / DefaultWorldName / AdminPassword / WorldPassword
cat > "${INI_FILE}" <<EOF
[/Script/Dominion.DedicatedServerSettings]
OwnerId=${GNP_OWNER_ID:-}
ServerName=${GNP_SERVER_NAME:-GNP Dragonwilds Server}
DefaultWorldName=${GNP_WORLD_NAME:-GNP World}
AdminPassword=${GNP_ADMIN_PASSWORD:-changeme}
WorldPassword=${GNP_WORLD_PASSWORD:-}
EOF

# Copie lisible côté GNP
cp -f "${INI_FILE}" "${CONFIG_DIR}/DedicatedServer.ini" || true

echo "============================================================"
echo "📝 Configuration Dragonwilds générée"
echo "➡️ INI       : ${INI_FILE}"
echo "➡️ Owner ID  : ${GNP_OWNER_ID:-(NON DÉFINI ⚠️)}"
echo "➡️ Serveur   : ${GNP_SERVER_NAME:-GNP Dragonwilds Server}"
echo "➡️ Monde     : ${GNP_WORLD_NAME:-GNP World}"
echo "============================================================"
