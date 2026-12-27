#!/usr/bin/env bash
# Password-free, interruption-free operation for an autonomous agent on a
# DEDICATED hunting VPS: raw-socket capabilities + passwordless sudo.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

log "permissions (password-free operation)"

# ---- raw-socket capability on the scanners (no sudo needed at all) ----------
# Lets `nmap -sS` / masscan / naabu do SYN scans without root.
for b in nmap masscan "${OPT_BIN}/naabu"; do
  path="$(command -v "${b}" 2>/dev/null || true)"; [ -n "${path}" ] || path="${b}"
  if [ -e "${path}" ]; then
    as_root setcap 'cap_net_raw,cap_net_admin+eip' "${path}" 2>/dev/null \
      && ok "setcap ${path}" || warn "setcap failed for ${path}"
  fi
done

# ---- passwordless sudo (safety net so no invocation ever prompts) -----------
# A dedicated bug-bounty box. Scope it down if this box is shared — see README.
SUDOERS=/etc/sudoers.d/90-hexxmate-vps
TMP="$(mktemp)"
printf '# Managed by hexxmate-vps — passwordless sudo for the hunting user.\n%s ALL=(ALL) NOPASSWD:ALL\n' "${TARGET_USER}" > "${TMP}"
if visudo -cf "${TMP}" >/dev/null 2>&1; then
  as_root install -m 0440 "${TMP}" "${SUDOERS}"
  ok "passwordless sudo for ${TARGET_USER}"
else
  err "generated sudoers failed validation — NOT installed"
fi
rm -f "${TMP}"

ok "permissions configured"
