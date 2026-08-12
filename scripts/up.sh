#!/usr/bin/env bash
#
# Convenience wrapper to bring up a CubeAPM stack with sensible checks.
#
# Usage:
#   ./scripts/up.sh single-node   # start the single-node stack
#   ./scripts/up.sh cluster       # start the three-node cluster
#
# It verifies that a `.env` file exists (creating one from `.env.example` on
# first run) and then runs `docker compose up -d` in the chosen directory.

set -euo pipefail

FLAVOR="${1:-single-node}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STACK_DIR="${ROOT_DIR}/docker/${FLAVOR}"

if [[ ! -d "${STACK_DIR}" ]]; then
  echo "error: unknown stack '${FLAVOR}' (expected 'single-node' or 'cluster')" >&2
  exit 1
fi

cd "${STACK_DIR}"

if [[ ! -f .env ]]; then
  echo "No .env found in ${STACK_DIR}; creating one from .env.example."
  cp .env.example .env
  echo "Edit ${STACK_DIR}/.env to set CUBE_TOKEN and CUBE_AUTH_KEY_SESSION, then re-run." >&2
  exit 1
fi

if grep -Eq 'CUBE_TOKEN=<|CUBE_AUTH_KEY_SESSION=<' .env; then
  echo "error: CUBE_TOKEN and/or CUBE_AUTH_KEY_SESSION are still placeholders in .env" >&2
  echo "       Generate a session key with ./scripts/generate-session-key.sh" >&2
  exit 1
fi

docker compose up -d

echo "CubeAPM is starting. Once healthy it will be available on http://localhost:3125"
