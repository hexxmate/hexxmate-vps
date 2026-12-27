#!/usr/bin/env bash
# Python tools via uv — each in its own isolated venv. System Python untouched.
# Installs exactly the uv / uv-git method entries in tools.yaml.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
ensure_yq

have uv || die "uv not on PATH; run lib/10-languages.sh first"

# uv tool binaries land in ~/.local/bin — make sure it is wired onto PATH.
uv tool update-shell >/dev/null 2>&1 || true

log "Python tools (uv tool install)"
fail=0

install_one() { # <pkg> [prefix]
  local pkg="$1"
  log "uv tool install ${pkg}"
  if uv tool install --force "${pkg}"; then ok "${pkg}"; else warn "failed: ${pkg}"; fail=$((fail+1)); fi
}

while IFS= read -r pkg; do [ -n "${pkg}" ] && install_one "${pkg}"; done < <(yq_packages uv)
while IFS= read -r pkg; do [ -n "${pkg}" ] && install_one "${pkg}"; done < <(yq_packages uv-git)

[ "${fail}" -eq 0 ] && ok "all Python tools installed" || warn "${fail} Python tool(s) failed — see doctor.sh"
