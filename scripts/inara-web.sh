#!/usr/bin/env bash
set -euo pipefail

# --- Configuration Defaults ---
REPO_DIR="${REPO_DIR:-${HOME}/apps/inara-web}"
COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.yml}"
TARGET_BRANCH="develop"
TARGET_ENV_FILE="/home/deployer/apps/environment/inara-web/deploy_dev.env"
TARGET_FILE="${COMPOSE_FILE}"

# --- Help Message ---
usage() {
  cat << EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  -b, --branch    Target git branch (default: develop)
  -f, --file      Compose file path or name (default: docker-compose.yml)
  -e, --env       Path to env file, must define DOMAIN
                  (default: /home/deployer/apps/environment/inara-web/deploy_dev.env)
  -d, --dir       Repository directory (default: \$HOME/apps/inara-web)
  -h, --help      Show this help message
EOF
  exit 1
}

# --- Parse Named Arguments ---
while [[ $# -gt 0 ]]; do
  case "$1" in
    -b|--branch)
      TARGET_BRANCH="$2"
      shift 2
      ;;
    -f|--file)
      TARGET_FILE="$2"
      shift 2
      ;;
    -e|--env)
      TARGET_ENV_FILE="$2"
      shift 2
      ;;
    -d|--dir)
      REPO_DIR="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Error: Unknown argument: $1" >&2
      usage
      ;;
  esac
done

echo "=========================================="
echo "Starting deployment: inara-web"
echo "Directory:    ${REPO_DIR}"
echo "Compose File: ${TARGET_FILE}"
echo "Branch:       ${TARGET_BRANCH}"
echo "Env File:     ${TARGET_ENV_FILE}"
echo "=========================================="

if [[ ! -f "${TARGET_ENV_FILE}" ]]; then
  echo "Error: Env file not found: ${TARGET_ENV_FILE}" >&2
  echo "       Create it with at least: DOMAIN=inara.187.127.189.58.nip.io" >&2
  exit 1
fi
# Resolve to an absolute path before changing directory
TARGET_ENV_FILE="$(cd "$(dirname "${TARGET_ENV_FILE}")" && pwd)/$(basename "${TARGET_ENV_FILE}")"

cd "${REPO_DIR}"

# 1. Ensure working directory is clean
git update-index -q --refresh
if ! git diff-index --quiet HEAD --; then
  echo "Error: Uncommitted changes detected in working tree. Stash or commit them first." >&2
  exit 1
fi

# 2. Fetch remote references
echo "--> Fetching remote updates..."
git fetch --prune origin

# 3. Checkout and pull target branch
echo "--> Checking out branch '${TARGET_BRANCH}'..."
git checkout "${TARGET_BRANCH}"

echo "--> Pulling latest commits..."
git pull --ff-only origin "${TARGET_BRANCH}"

# 4. Trigger Docker Compose deployment
echo "--> Pulling base/remote images..."
docker compose -f "${TARGET_FILE}" --env-file "${TARGET_ENV_FILE}" pull --ignore-buildable || true

echo "--> Building and recreating containers..."
docker compose -f "${TARGET_FILE}" --env-file "${TARGET_ENV_FILE}" up -d --build --remove-orphans

echo "--> Cleaning up dangling images..."
docker image prune -f

docker compose -f "${TARGET_FILE}" --env-file "${TARGET_ENV_FILE}" ps

echo "=========================================="
echo "Deployment completed successfully!"
echo "Current commit: $(git rev-parse --short HEAD)"
echo "=========================================="

## HOW TO USE:
# ~/apps/inara-web/scripts/inara-web.sh
# ~/apps/inara-web/scripts/inara-web.sh --branch main --env /home/deployer/apps/environment/inara-web/deploy_prod.env
# Optional shortcut:  ln -s ~/apps/inara-web/scripts/inara-web.sh ~/apps/inara-web.sh
