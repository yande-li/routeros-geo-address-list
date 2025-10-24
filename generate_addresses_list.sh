#!/bin/bash

set -e

usage() {
  echo "Usage: $0 [options]"
  echo "Options:"
  echo "  --region=     Generate list for a specific 2-letter country code (e.g., CN, US)."
  echo "  --type=       Generate list for a specific IP type. TYPE can be 'ipv4', 'ipv6', or 'all'."
  echo "                (default: 'all')"
  exit 1
}

region=""
ip_type="all"

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --region=*) region="${1#*=}"; shift ;;
    --type=*) ip_type="${1#*=}"; shift ;;
    --help) usage ;;
    *) echo "Error: Unknown parameter '$1'"; usage ;;
  esac
done

if [[ -n "$region" && ! "$region" =~ ^[A-Z]{2}$ ]]; then
  echo "Error: Invalid region format. Please use a two-letter country code (e.g., CN)."
  exit 1
fi

if [[ "$ip_type" != "ipv4" && "$ip_type" != "ipv6" && "$ip_type" != "all" ]]; then
  echo "Error: Invalid type. Use 'ipv4', 'ipv6', or 'all'."
  exit 1
fi

trap 'rm -f delegated-apnic-latest' EXIT

# download latest APNIC delegated list
echo "Downloading..."
curl -s https://ftp.apnic.net/stats/apnic/delegated-apnic-latest -o delegated-apnic-latest

# output filenames based on parameters
ipv4_out=""
if [[ "$ip_type" == "ipv4" || "$ip_type" == "all" ]]; then
  ipv4_out="${region:-all}_ipv4.rsc"
fi

ipv6_out=""
if [[ "$ip_type" == "ipv6" || "$ip_type" == "all" ]]; then
  ipv6_out="${region:-all}_ipv6.rsc"
fi

# generate IPv4 list
if [[ -n "$ipv4_out" ]]; then
  if [[ -n "$region" ]]; then
    echo "/ip firewall address-list remove [find list=$region]" > "$ipv4_out"
    awk -F'|' -v cc="$region" '/ipv4/ && $2==cc {printf "/ip firewall address-list add list=%s address=%s/%d comment=\"%s_ipv4\"\n", cc, $4, 32-log($5)/log(2), $2}' delegated-apnic-latest >> "$ipv4_out"
  else
    awk -F'|' '/ipv4/ && $2 ~ /^[A-Z]{2}$/ { if (!seen[$2]++) printf "/ip firewall address-list remove [find list=%s]\n", $2; printf "/ip firewall address-list add list=%s address=%s/%d comment=\"%s_ipv4\"\n", $2, $4, 32-log($5)/log(2), $2 }' delegated-apnic-latest >> "$ipv4_out"
  fi
  ipv4_count=$(grep -c 'add' "$ipv4_out")
  echo "IPv4 entry count: $ipv4_count, output file: $ipv4_out"
fi

# generate IPv6 list
if [[ -n "$ipv6_out" ]]; then
  if [[ -n "$region" ]]; then
    echo "/ipv6 firewall address-list remove [find list=$region]" > "$ipv6_out"
    awk -F'|' -v cc="$region" '/ipv6/ && $2==cc {printf "/ipv6 firewall address-list add list=%s address=%s/%s comment=\"%s_ipv6\"\n", cc, $4, $5, $2}' delegated-apnic-latest >> "$ipv6_out"
  else
    awk -F'|' '/ipv6/ && $2 ~ /^[A-Z]{2}$/ { if (!seen[$2]++) printf "/ipv6 firewall address-list remove [find list=%s]\n", $2; printf "/ipv6 firewall address-list add list=%s address=%s/%s comment=\"%s_ipv6\"\n", $2, $4, $5, $2 }' delegated-apnic-latest >> "$ipv6_out"
  fi
  ipv6_count=$(grep -c 'add' "$ipv6_out")
  echo "IPv6 entry count: $ipv6_count, output file: $ipv6_out"
fi

rm delegated-apnic-latest
