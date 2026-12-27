#!/usr/bin/env bash
# ProjectDiscovery suite via pdtm (their official tool manager).
# Installs exactly the pdtm-method tools listed in tools.yaml.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
ensure_yq

log "ProjectDiscovery tools (pdtm)"

# pdtm itself (installs its managed binaries into $GOBIN = /opt/tools/bin).
if ! have pdtm; then
  log "install pdtm"
  go install -v github.com/projectdiscovery/pdtm/cmd/pdtm@latest
fi
have pdtm || die "pdtm not on PATH after install (check \$GOBIN=${GOBIN})"

mapfile -t PD < <(yq_names pdtm)
[ "${#PD[@]}" -gt 0 ] || die "no pdtm tools found in tools.yaml"

# Comma-separated list for a single pdtm invocation. `-bp` installs the binaries
# straight into our central bin (which is on PATH), default-named.
PD_CSV="$(IFS=,; echo "${PD[*]}")"
log "install: ${PD_CSV}"
pdtm -install "${PD_CSV}" -bp "${OPT_BIN}" -duc || pdtm -update "${PD_CSV}" -bp "${OPT_BIN}" -duc || true

# nuclei templates (nuclei fetches on first run; prime them now, non-interactive).
if have nuclei; then
  log "fetch nuclei templates"
  nuclei -update-templates -silent 2>/dev/null || warn "nuclei template update skipped (set PDCP_API_KEY for full set)"
fi

ok "ProjectDiscovery suite installed"
