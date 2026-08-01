#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_root"

python3 -m unittest discover -s tests -v

if command -v shellcheck >/dev/null; then
  shellcheck scripts/*.sh
else
  echo "shellcheck not installed; skipping shell lint" >&2
fi

for file in scripts/*.sh; do
  bash -n "$file"
done

if command -v nft >/dev/null; then
  nft --check --file config/nftables/lab-firewall.nft
else
  echo "nft not installed; skipping nftables parser" >&2
fi

if command -v squid >/dev/null; then
  squid -k parse -f config/squid/squid.conf
else
  echo "squid not installed; skipping Squid parser" >&2
fi

if command -v docker >/dev/null && docker compose version >/dev/null 2>&1; then
  docker compose config --quiet
else
  echo "Docker Compose not installed; skipping Compose validation" >&2
fi
