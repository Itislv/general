#!/bin/bash
set -euo pipefail

# Only run in remote cloud environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

# Require auth key — bail early with a clear message if missing
if [ -z "${TAILSCALE_AUTH_KEY:-}" ]; then
  echo "TAILSCALE_AUTH_KEY is not set — skipping Tailscale setup." >&2
  exit 0
fi

# Install Tailscale if not already present
if ! command -v tailscale &>/dev/null; then
  echo "Installing Tailscale..."
  curl -fsSL https://tailscale.com/install.sh | sh
fi

# Start tailscaled daemon if not running
if ! tailscale status &>/dev/null; then
  tailscaled --state=mem: &
  sleep 2
fi

# Connect to tailnet using ephemeral key (node auto-expires when container stops)
tailscale up \
  --authkey="${TAILSCALE_AUTH_KEY}" \
  --hostname="claude-cloud-$(hostname)" \
  --ephemeral \
  --accept-routes \
  --accept-dns

echo "Tailscale connected. Node IP: $(tailscale ip -4 2>/dev/null || echo 'pending')"
