#!/usr/bin/env bash
# OPTIONAL: your own private recon tools. No-op unless HEXX_PRIVATE_TOOLS is set
# (a git URL) in ~/.bbvps.env or the environment. Keeps this public repo clean
# and leaks nothing private.
#
# Expected layout of that repo: an `install.sh` at its root, OR a `bin/`
# directory whose executables are symlinked onto PATH.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

ENV_FILE="${BBVPS_ENV:-${TARGET_HOME}/.bbvps.env}"
# shellcheck disable=SC1090
[ -f "${ENV_FILE}" ] && { set -a; source "${ENV_FILE}"; set +a; }

if [ -z "${HEXX_PRIVATE_TOOLS:-}" ]; then
  ok "no HEXX_PRIVATE_TOOLS set — skipping private tools (expected for public use)"
  return 0 2>/dev/null || exit 0
fi

log "private tools: ${HEXX_PRIVATE_TOOLS}"
DEST="${OPT_REPOS}/private-tools"
clone_or_update "${HEXX_PRIVATE_TOOLS}" "${DEST}"

if [ -x "${DEST}/install.sh" ]; then
  ( cd "${DEST}" && ./install.sh ) || warn "private install.sh failed"
elif [ -d "${DEST}/bin" ]; then
  for f in "${DEST}/bin/"*; do
    [ -x "${f}" ] && ln -sf "${f}" "${OPT_BIN}/$(basename "${f}")"
  done
  ok "symlinked $(ls -1 "${DEST}/bin" | wc -l) private tools onto PATH"
else
  warn "no install.sh or bin/ in private repo — nothing wired"
fi
