#!/usr/bin/env bash
# Fixed directory structure: the central tool home and the engagement layout.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

log "directory structure"

# ---- central tool home (/opt/tools) ----------------------------------------
as_root install -d -m 0755 "${OPT}" "${OPT_BIN}" "${OPT_REPOS}" "${OPT_WORDLISTS}" "${GOPATH}"
# Own it as the hunting user so no install or run ever needs root/password.
as_root chown -R "${TARGET_USER}:${TARGET_USER}" "${OPT}"
ok "${OPT} (owned by ${TARGET_USER})"

# ---- engagement layout (~/targets/<platform>/<program>/) --------------------
TARGETS="${TARGET_HOME}/targets"
PLATFORMS=(hackerone bugcrowd intigriti yeswehack external)
for p in "${PLATFORMS[@]}"; do
  install -d -m 0755 "${TARGETS}/${p}"
done
# Leave programs empty — scaffold per engagement with `newtarget`.
cat > "${TARGETS}/README.md" <<'EOF'
# targets/

Engagement workspace. One directory per program:

    ~/targets/<platform>/<program>/

Platforms: hackerone, bugcrowd, intigriti, yeswehack, external
(external = self-hosted / direct / non-platform programs).

Scaffold a new program's folders with:

    newtarget <platform> <program>

which creates <program>/{recon,scans,notes,loot}. Programs are intentionally
left empty until you start one.
EOF
ok "${TARGETS} -> {${PLATFORMS[*]// /,}}"

# ---- install the newtarget helper onto PATH --------------------------------
install -m 0755 "${ROOT_DIR}/bin/newtarget" "${OPT_BIN}/newtarget"
ok "newtarget helper -> ${OPT_BIN}/newtarget"
