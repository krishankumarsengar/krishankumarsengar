#!/usr/bin/env bash
#
# Generate a 32-character hex session key for CubeAPM's `auth.key.session`.
#
# Usage:
#   ./scripts/generate-session-key.sh
#
# Copy the output into your `.env` file (CUBE_AUTH_KEY_SESSION) or Helm values.

set -euo pipefail

if command -v openssl >/dev/null 2>&1; then
  openssl rand -hex 16
elif command -v python3 >/dev/null 2>&1; then
  python3 -c "import secrets; print(secrets.token_hex(16))"
else
  echo "error: need either 'openssl' or 'python3' to generate a key" >&2
  exit 1
fi
