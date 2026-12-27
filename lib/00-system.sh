#!/usr/bin/env bash
# System packages (apt). Only the libraries/CLIs the toolchain genuinely needs.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

log "system packages (apt)"

as_root apt-get update -y -q

# Core build + fetch deps, DNS/network utils, and libs some tools link against.
PKGS=(
  build-essential pkg-config git curl wget unzip zip tar
  ca-certificates gnupg lsb-release software-properties-common
  jq ripgrep file
  python3 python3-venv
  dnsutils whois ldnsutils
  libpcap-dev            # naabu / masscan
  nmap masscan           # port/service scanning (setcap'd later)
  chromium-browser       # headless engine for katana/dalfox/nuclei/gowitness
)

# chromium-browser is a snap shim on some Ubuntu; fall back to `chromium`.
if ! as_root apt-get install -y -q "${PKGS[@]}" 2>/dev/null; then
  warn "full set failed; installing without the browser, then the browser separately"
  CORE=(); for p in "${PKGS[@]}"; do [ "${p}" = chromium-browser ] || CORE+=("${p}"); done
  as_root apt-get install -y -q "${CORE[@]}"
  as_root apt-get install -y -q chromium-browser \
    || as_root apt-get install -y -q chromium \
    || warn "no apt chromium; install a browser manually for headless tools"
fi

# ---- GitHub CLI (gh) — not in Ubuntu's default repos; add the official one ---
if ! have gh; then
  log "GitHub CLI (gh) from cli.github.com"
  as_root install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | as_root tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  as_root chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | as_root tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  as_root apt-get update -y -q
  as_root apt-get install -y -q gh || warn "gh install failed"
fi

ok "system packages installed"
