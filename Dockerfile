# ============================================================
# GNP — RuneScape: Dragonwilds Dedicated Server
# Serveur Linux NATIF (pas de Wine). Téléchargé via SteamCMD (app 4019830, anonyme).
# Doc : https://dragonwilds.runescape.wiki/w/Dedicated_Servers
# ============================================================
FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates curl wget tar jq procps gosu locales tzdata \
        lib32gcc-s1 lib32stdc++6 libstdc++6 && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/steamcmd /opt/games/server /opt/games/config && \
    useradd -m -u 1000 -s /bin/bash gnp && \
    chown -R gnp:gnp /opt/steamcmd /opt/games /home/gnp

USER gnp
WORKDIR /opt/steamcmd
RUN wget -qO steamcmd_linux.tar.gz https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz && \
    tar -xzf steamcmd_linux.tar.gz && rm steamcmd_linux.tar.gz && \
    HOME=/home/gnp ./steamcmd.sh +quit || true

USER root
COPY scripts/ /scripts/
RUN chmod +x /scripts/*.sh

# ── Variables standard GNP ──
ENV GNP_TZ="Europe/Paris"
ENV GNP_PUID="1000"
ENV GNP_PGID="1000"

# Steam / install (serveur dédié gratuit, anonyme)
ENV GNP_STEAM_APP_ID="4019830"
ENV GNP_STEAM_USER="anonymous"
ENV GNP_STEAM_PASSWORD=""
ENV GNP_GAME_UPDATE="true"
ENV GNP_VALIDATE_FILES="false"

# Config serveur (DedicatedServer.ini)
# ⚠️ GNP_OWNER_ID est OBLIGATOIRE : le serveur ne démarre pas sans (Player ID en jeu).
ENV GNP_OWNER_ID=""
ENV GNP_SERVER_NAME="GNP Dragonwilds Server"
ENV GNP_WORLD_NAME="GNP World"
ENV GNP_ADMIN_PASSWORD="changeme"
ENV GNP_WORLD_PASSWORD=""

# Réseau
ENV GNP_GAME_PORT="7777"
ENV GNP_QUERY_PORT="27015"

# Runtime
ENV GNP_EXTRA_ARGS=""

WORKDIR /opt/games/server

EXPOSE 7777/udp
EXPOSE 7778/udp
EXPOSE 27015/udp

HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=3 CMD /scripts/healthcheck.sh

ENTRYPOINT ["/scripts/entrypoint.sh"]
