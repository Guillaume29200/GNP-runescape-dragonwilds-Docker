# 🐉 RuneScape: Dragonwilds Dedicated Server - GNP Standard

Image Docker dédiée au serveur **RuneScape: Dragonwilds**, standardisée pour l'écosystème **GameNodePanel (GNP)**.

Dragonwilds dispose d'un **serveur Linux natif** — **aucun Wine**. Les fichiers serveur (produit Steam **gratuit**) sont téléchargés automatiquement via **SteamCMD** en anonyme.

---

## 📌 Informations serveur (sources officielles)

| Élément | Valeur |
|---|---|
| Jeu | RuneScape: Dragonwilds (Jagex) |
| Serveur dédié | Produit Steam gratuit |
| Steam AppID | `4019830` |
| Linux natif | ✅ Oui (pas de Wine) |
| Téléchargement | SteamCMD (anonyme) |
| Script de lancement | `RSDragonwildsServer.sh` |
| Config | `RSDragonwilds/Saved/Config/LinuxServer/DedicatedServer.ini` |
| Port jeu | `7777/udp` (secondaire `7778/udp`) |
| Port query Steam | `27015/udp` |
| Joueurs max | **6** (limite du jeu) |
| RAM conseillée | 2 Go + 1 Go / joueur (~8 Go à 6 joueurs) |

> ⚠️ **Owner ID OBLIGATOIRE** : le serveur **ne démarre pas** sans. C'est ton *Player ID* visible en jeu, en bas du menu Paramètres.

---

## 🚀 Fonctionnalités GNP

- Installation / mise à jour automatique via SteamCMD (app 4019830, anonyme)
- Serveur **natif Linux** (pas de Wine, pas de Xvfb) — léger
- Génération automatique de `DedicatedServer.ini` depuis les variables `GNP_*`
- PUID/PGID configurable à l'exécution
- Variables GNP standardisées
- Healthcheck Docker intégré
- Compatible panel Docker GNP

---

## 📁 Structure GNP

```txt
/opt/steamcmd       -> SteamCMD (persistant)
/opt/games/server   -> Fichiers serveur Dragonwilds
   └─ RSDragonwilds/Saved/Config/LinuxServer/DedicatedServer.ini  (config)
/opt/games/config   -> Copie externe de DedicatedServer.ini (lisible par GNP)
/home/gnp           -> HOME utilisateur Docker
```

---

## ⚙️ Variables à mettre dans GNP

| Variable | Défaut | Description |
|---|---|---|
| `GNP_OWNER_ID` | *(vide)* | ⚠️ **OBLIGATOIRE** — ton Player ID (en jeu, bas des Paramètres) |
| `GNP_SERVER_NAME` | `GNP Dragonwilds Server` | Nom affiché dans le navigateur |
| `GNP_WORLD_NAME` | `GNP World` | Nom du monde auto-créé |
| `GNP_ADMIN_PASSWORD` | `changeme` | Mot de passe admin (gestion serveur) |
| `GNP_WORLD_PASSWORD` | *(vide)* | Mot de passe d'accès au monde (optionnel) |
| `GNP_GAME_PORT` | `7777` | Port de jeu (UDP) |
| `GNP_QUERY_PORT` | `27015` | Port query Steam (UDP) |
| `GNP_GAME_UPDATE` | `true` | Mise à jour au démarrage |
| `GNP_VALIDATE_FILES` | `false` | Validation SteamCMD |
| `GNP_STEAM_USER` / `GNP_STEAM_PASSWORD` | `anonymous` | Normalement inutile (dépôt gratuit) |
| `GNP_TZ` / `GNP_PUID` / `GNP_PGID` | std | Standard GNP |

> 💡 Le jeu plafonne à **6 joueurs** — il n'y a pas de variable « max players » côté serveur.

---

## 📝 DedicatedServer.ini généré

```ini
[/Script/Dominion.DedicatedServerSettings]
OwnerId=ton-player-id
ServerName=Mon serveur Dragonwilds
DefaultWorldName=Mon Monde
AdminPassword=changeme
WorldPassword=
```

---

## 🌐 Ports

```txt
7777/udp  -> Game Port
7778/udp  -> Secondary Port (2e serveur / interne)
27015/udp -> Steam Query Port
```

---

## ▶️ Exemple docker-compose

```yaml
services:
  dragonwilds:
    image: slymer29/gnp-runescape-dragonwilds:latest
    container_name: gnp-runescape-dragonwilds
    restart: unless-stopped
    ports:
      - "7777:7777/udp"
      - "7778:7778/udp"
      - "27015:27015/udp"
    environment:
      GNP_OWNER_ID: "ton-player-id"     # OBLIGATOIRE
      GNP_SERVER_NAME: "Mon serveur Dragonwilds"
      GNP_WORLD_NAME: "Mon Monde"
      GNP_ADMIN_PASSWORD: "monMotDePasse"
      GNP_GAME_PORT: "7777"
    volumes:
      - ./data/steam:/opt/steamcmd
      - ./data/server:/opt/games/server
      - ./data/config:/opt/games/config
```

---

## 🛑 Limites importantes

- **`GNP_OWNER_ID` est obligatoire** : sans lui, le serveur ne démarre pas.
- Premier démarrage long (téléchargement SteamCMD).
- `GNP_GAME_UPDATE=false` désactive la mise à jour au démarrage.
- Jeu récent / Early Access : les clés de config peuvent évoluer (re-vérifier après une grosse maj).

---

## 🔥 Auteur

Image maintenue par **slymer29** pour l'écosystème **GameNodePanel (GNP)**.

**Sources :** [Wiki officiel Dragonwilds — Dedicated Servers](https://dragonwilds.runescape.wiki/w/Dedicated_Servers) · [Jagex how-to](https://dragonwilds.runescape.com/news/how-to-dedicated-servers)
