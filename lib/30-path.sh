#!/usr/bin/env bash
# Wire every toolchain onto PATH, system-wide and for the user's shells, so an
# agent gets the default-named binaries (nmap, nuclei, ffuf, ...) with no setup.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

log "PATH / environment"

PROFILE=/etc/profile.d/bbvps.sh
TMP="$(mktemp)"
cat > "${TMP}" <<EOF
# Managed by hexxmate-vps. Toolchains + central tool home on PATH.
export GOROOT=${GOROOT}
export GOPATH=${GOPATH}
export GOBIN=${GOBIN}
export BBVPS_HOME=${OPT}
export WORDLISTS=${OPT_WORDLISTS}
export SECLISTS=${OPT_WORDLISTS}/SecLists
export RESOLVERS=${OPT_WORDLISTS}/resolvers.txt
export PATH="\$PATH:${GOROOT}/bin:${OPT_BIN}:\$HOME/.local/bin:\$HOME/.cargo/bin"
EOF
as_root install -m 0644 "${TMP}" "${PROFILE}"
rm -f "${TMP}"
ok "${PROFILE}"

# Also source it from the user's interactive shells (login + non-login).
LINE="[ -f ${PROFILE} ] && . ${PROFILE}"
for rc in "${TARGET_HOME}/.bashrc" "${TARGET_HOME}/.profile" "${TARGET_HOME}/.zshrc"; do
  [ -e "${rc}" ] || continue
  grep -qF "${PROFILE}" "${rc}" || printf '\n# hexxmate-vps\n%s\n' "${LINE}" >> "${rc}"
done
ok "shell rc files wired"

echo "   Open a new shell, or run:  source ${PROFILE}"
