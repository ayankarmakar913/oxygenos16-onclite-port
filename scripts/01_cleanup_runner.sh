#!/usr/bin/env bash
# 01_cleanup_runner.sh — Aggressively free disk space on GitHub Actions ubuntu-latest runners.
set -euo pipefail

MIN_FREE_GB="${MIN_FREE_GB:-30}"

echo "=== Disk usage BEFORE cleanup ==="
df -h /

echo "Removing unused preinstalled toolchains (.NET, Haskell, Android SDK, Swift, CodeQL, Boost)..."
sudo rm -rf \
  /usr/share/dotnet \
  /usr/local/lib/android \
  /opt/ghc \
  /usr/local/.ghcup \
  /usr/share/swift \
  /opt/hostedtoolcache/CodeQL \
  /usr/local/share/boost \
  /usr/local/share/phantomjs \
  /usr/local/share/chromium \
  /usr/local/share/powershell \
  /usr/share/miniconda \
  /usr/local/julia* \
  /opt/az \
  /usr/local/lib/node_modules \
  "$HOME/.dotnet" \
  "$HOME/.rustup" \
  "$HOME/.cargo" || true

echo "Removing cached Docker images and volumes (if Docker is present)..."
if command -v docker >/dev/null 2>&1; then
  sudo docker system prune -af --volumes >/dev/null 2>&1 || true
  sudo rm -rf /var/lib/docker/tmp/* || true
fi

echo "Cleaning apt cache and old journals..."
sudo apt-get clean >/dev/null 2>&1 || true
sudo rm -rf /var/lib/apt/lists/* /tmp/* || true
if command -v journalctl >/dev/null 2>&1; then
  sudo journalctl --vacuum-time=1s >/dev/null 2>&1 || true
fi

echo "=== Disk usage AFTER cleanup ==="
df -h /

FREE_KB="$(df -Pk / | awk 'NR==2 {print $4}')"
FREE_GB=$(( FREE_KB / 1024 / 1024 ))
echo "Available space on /: ${FREE_GB} GB (minimum required: ${MIN_FREE_GB} GB)"

if (( FREE_GB < MIN_FREE_GB )); then
  echo "ERROR: Insufficient disk space (${FREE_GB} GB < ${MIN_FREE_GB} GB)." >&2
  exit 1
fi

echo "Disk cleanup complete."
