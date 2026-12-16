# GN Exams 2026 — déploiement homelab

Les trois apps Streamlit (CEE, BEPC, BAC) derrière un Caddy, servies sur
`exams.souleymanediallo.dev/{cee,bepc,bac}`. La racine redirige vers la fiche du portfolio.

Prérequis : les dépôts `gn-exams-cee-2026`, `gn-exams-bepc-2026` et `gn-exams-bac-2026`
à côté de ce dossier (les contextes de build sont `../gn-exams-*`).

```sh
docker compose --profile tunnel up -d --build      # sans --profile tunnel : apps + Caddy seulement
```

Port : Caddy écoute sur `127.0.0.1:8090` par défaut (accessible au seul `cloudflared` local).
Si ce port est pris, choisis-en un autre dans un fichier `.env` à côté du compose :

```sh
echo "EXAMS_PORT=8095" > .env
```

Tunnel Cloudflare : un tunnel dédié `gn-exams` (même modèle que AG35 et Soodou Shop),
lancé par le service `tunnel` du compose. Son token va dans `.env` :

```sh
echo "TUNNEL_TOKEN=<token de cloudflared tunnel token gn-exams>" >> .env
docker compose --profile tunnel up -d
```

La route DNS `exams.souleymanediallo.dev` → tunnel `gn-exams` se crée une fois avec
`cloudflared tunnel route dns gn-exams exams.souleymanediallo.dev`.

Mise à jour d'une app : `git pull` dans son dépôt, puis `docker compose up -d --build <cee|bepc|bac>`.

Notes :
- RAM : ~300 Mo par app une fois les données chargées, ~1 Go en tout.
- Le premier visiteur après un redémarrage attend le chargement des données (CEE : ~20 s).
