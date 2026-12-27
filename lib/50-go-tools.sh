#!/usr/bin/env bash
# Go tools (go install) + gf pattern packs.
# Installs exactly the go-method packages listed in tools.yaml.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
ensure_yq

log "Go tools (go install -> ${GOBIN})"
install -d -m 0755 "${GOBIN}" "${GOPATH}"

have go || die "Go not on PATH; run lib/10-languages.sh first"

fail=0
while IFS= read -r pkg; do
  [ -n "${pkg}" ] || continue
  log "go install ${pkg}"
  if go install "${pkg}"; then
    ok "${pkg}"
  else
    warn "failed: ${pkg}"
    fail=$((fail + 1))
  fi
done < <(yq_packages go)

# ---- gf pattern packs into ~/.gf -------------------------------------------
log "gf patterns -> ${TARGET_HOME}/.gf"
install -d -m 0755 "${TARGET_HOME}/.gf"
tmp="$(mktemp -d)"
git clone --depth 1 --quiet https://github.com/tomnomnom/gf          "${tmp}/gf"       || true
git clone --depth 1 --quiet https://github.com/1ndianl33t/Gf-Patterns "${tmp}/patterns" || true
cp -n "${tmp}/gf/examples/"*.json       "${TARGET_HOME}/.gf/" 2>/dev/null || true
cp -n "${tmp}/patterns/"*.json          "${TARGET_HOME}/.gf/" 2>/dev/null || true
rm -rf "${tmp}"
ok "gf patterns: $(ls -1 "${TARGET_HOME}/.gf/"*.json 2>/dev/null | wc -l) packs"

[ "${fail}" -eq 0 ] && ok "all Go tools installed" || warn "${fail} Go tool(s) failed — see doctor.sh"
