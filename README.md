# GN Exams 2026 — déploiement homelab

Les trois apps Streamlit (CEE, BEPC, BAC) derrière un Caddy, servies sur
`exams.souleymanediallo.dev/{cee,bepc,bac}`. La racine redirige vers la fiche du portfolio.

Prérequis : les dépôts `gn-exams-cee-2026`, `gn-exams-bepc-2026` et `gn-exams-bac-2026`
à côté de ce dossier (les contextes de build sont `../gn-exams-*`).

```sh
docker compose up -d --build      # ou : podman compose up -d --build
```

Port : Caddy écoute sur `127.0.0.1:8090` par défaut (accessible au seul `cloudflared` local).
Si ce port est pris, choisis-en un autre dans un fichier `.env` à côté du compose :

```sh
echo "EXAMS_PORT=8095" > .env
```

Tunnel Cloudflare : public hostname `exams.souleymanediallo.dev` → service `http://localhost:<EXAMS_PORT>`.

Mise à jour d'une app : `git pull` dans son dépôt, puis `docker compose up -d --build <cee|bepc|bac>`.

Notes :
- RAM : ~300 Mo par app une fois les données chargées, ~1 Go en tout.
- Le premier visiteur après un redémarrage attend le chargement des données (CEE : ~20 s).
