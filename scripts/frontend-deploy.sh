#!/usr/bin/env bash
# Pull the latest code and (re)build + run the Inara Web container behind Traefik.
# Run on the VPS from anywhere:  ./scripts/frontend-deploy.sh
#   ENV_FILE=/path/to/file.env  deploy env file (must define DOMAIN)
#   BRANCH=develop              git branch to deploy
set -euo pipefail

ENV_FILE="${ENV_FILE:-/home/deployer/apps/environment/frontend/deploy_dev.env}"
BRANCH="${BRANCH:-develop}"

cd "$(dirname "$0")/.."

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Env file not found: $ENV_FILE (copy the DOMAIN line from .env.example)" >&2
  exit 1
fi

echo "==> Updating code ($BRANCH)"
git fetch --prune origin
git checkout "$BRANCH"
git pull --ff-only origin "$BRANCH"

echo "==> Building image"
docker compose --env-file "$ENV_FILE" build --pull

echo "==> Starting container"
docker compose --env-file "$ENV_FILE" up -d --remove-orphans

echo "==> Pruning dangling images"
docker image prune -f

docker compose --env-file "$ENV_FILE" ps
