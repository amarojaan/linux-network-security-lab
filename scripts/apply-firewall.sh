#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 --wan IFACE --lan IFACE [--replace]"
}

wan=""
lan=""
replace="false"

while (($#)); do
  case "$1" in
    --wan) wan="${2:-}"; shift 2 ;;
    --lan) lan="${2:-}"; shift 2 ;;
    --replace) replace="true"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -z "$wan" || -z "$lan" || "$wan" == "$lan" ]]; then
  echo "Provide two different, non-empty interface names." >&2
  exit 2
fi

interface_pattern='^[A-Za-z0-9_.:-]+$'
if [[ ! "$wan" =~ $interface_pattern || ! "$lan" =~ $interface_pattern ]]; then
  echo "Interface names may contain only letters, numbers, underscore, dot, colon, and hyphen." >&2
  exit 2
fi

for command_name in nft ip mktemp sed; do
  command -v "$command_name" >/dev/null || {
    echo "Required command not found: $command_name" >&2
    exit 1
  }
done

ip link show dev "$wan" >/dev/null
ip link show dev "$lan" >/dev/null

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source_file="$script_dir/../config/nftables/lab-firewall.nft"
temporary_file="$(mktemp)"
trap 'rm -f -- "$temporary_file"' EXIT

sed \
  -e "s/define WAN_IF = \"eth0\"/define WAN_IF = \"$wan\"/" \
  -e "s/define LAN_IF = \"eth1\"/define LAN_IF = \"$lan\"/" \
  "$source_file" > "$temporary_file"

nft --check --file "$temporary_file"

existing="false"
nft list table inet lab_filter >/dev/null 2>&1 && existing="true"
nft list table ip lab_nat >/dev/null 2>&1 && existing="true"

if [[ "$existing" == "true" && "$replace" != "true" ]]; then
  echo "Project-owned nftables tables already exist. Re-run with --replace to replace only those tables." >&2
  exit 1
fi

if [[ "$replace" == "true" ]]; then
  nft delete table inet lab_filter 2>/dev/null || true
  nft delete table ip lab_nat 2>/dev/null || true
fi

nft --file "$temporary_file"
echo "Applied lab firewall using WAN=$wan and LAN=$lan."
