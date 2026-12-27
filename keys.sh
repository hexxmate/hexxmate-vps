#!/usr/bin/env bash
# Wire API keys from a single ~/.bbvps.env into each tool's real config file,
# so you paste keys in ONE place instead of editing six config files by hand.
#   cp config/env.example ~/.bbvps.env   # then edit
#   ./keys.sh
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${ROOT_DIR}/lib/common.sh" 2>/dev/null || true

ENV_FILE="${BBVPS_ENV:-${HOME}/.bbvps.env}"
[ -f "${ENV_FILE}" ] || die "no ${ENV_FILE} — copy config/env.example there and add your keys first."

set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a
log "wiring keys from ${ENV_FILE}"

emit() { [ -n "${!1:-}" ] && printf '%s: [%s]\n' "$2" "${!1}"; }   # subfinder yaml line

# ---- subfinder provider-config ---------------------------------------------
SF="${HOME}/.config/subfinder"; install -d -m 0700 "${SF}"
{
  emit VIRUSTOTAL_API_KEY  virustotal
  emit SHODAN_API_KEY      shodan
  emit SECURITYTRAILS_API_KEY securitytrails
  emit CENSYS_API_KEY      censys
  emit CHAOS_API_KEY       chaos
  emit GITHUB_TOKEN        github
  emit BINARYEDGE_API_KEY  binaryedge
  emit FOFA_API_KEY        fofa
  emit BEVIGIL_API_KEY     bevigil
} > "${SF}/provider-config.yaml"
chmod 600 "${SF}/provider-config.yaml"
ok "subfinder provider-config.yaml ($(grep -c : "${SF}/provider-config.yaml") providers)"

# ---- notify (telegram / discord / slack) -----------------------------------
NT="${HOME}/.config/notify"; install -d -m 0700 "${NT}"
: > "${NT}/provider-config.yaml"
if [ -n "${TELEGRAM_API_KEY:-}" ] && [ -n "${TELEGRAM_CHAT_ID:-}" ]; then
  cat >> "${NT}/provider-config.yaml" <<EOF
telegram:
  - id: tel
    telegram_api_key: "${TELEGRAM_API_KEY}"
    telegram_chat_id: "${TELEGRAM_CHAT_ID}"
    telegram_format: "{{data}}"
EOF
fi
if [ -n "${DISCORD_WEBHOOK:-}" ]; then
  cat >> "${NT}/provider-config.yaml" <<EOF
discord:
  - id: disc
    discord_webhook_url: "${DISCORD_WEBHOOK}"
    discord_format: "{{data}}"
EOF
fi
chmod 600 "${NT}/provider-config.yaml"
ok "notify provider-config.yaml"

# ---- nuclei cloud templates (ProjectDiscovery Cloud) -----------------------
[ -n "${PDCP_API_KEY:-}" ] && { export PDCP_API_KEY; have nuclei && nuclei -update-templates -silent 2>/dev/null || true; ok "PDCP_API_KEY exported"; }

# ---- make env-var keys (GITHUB_TOKEN, SHODAN_API_KEY, ...) live in shells ---
for rc in "${HOME}/.bashrc" "${HOME}/.zshrc" "${HOME}/.profile"; do
  [ -e "${rc}" ] || continue
  grep -qF "${ENV_FILE}" "${rc}" || printf '\n# hexxmate-vps keys\n[ -f %s ] && set -a && . %s && set +a\n' "${ENV_FILE}" "${ENV_FILE}" >> "${rc}"
done
ok "keys wired. open a new shell to pick up env-var-based keys."
