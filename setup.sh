#!/usr/bin/env bash
# =============================================================================
# hexxmate-vps — one-shot, idempotent bug-bounty VPS provisioner.
#
#   ./setup.sh                 run every module in order
#   ./setup.sh 50-go-tools     run a single module (prefix match)
#   ./setup.sh --list          list modules
#
# Safe to re-run: every module skips what is already installed.
# Run as a normal, sudo-capable user (NOT root). Target: Ubuntu/Debian LTS.
# =============================================================================
set -euo pipefail

export ROOT_DIR
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${ROOT_DIR}/lib/common.sh"

banner() {
  cat <<'EOF'
 _                                  _
| |__   _____  ____  ___ __ ___   __ _| |_ ___       __   ___ __  ___
| '_ \ / _ \ \/ /\ \/ / '_ ` _ \ / _` | __/ _ \ _____\ \ / / '_ \/ __|
| | | |  __/>  <  >  <| | | | | | (_| | ||  __/_____|\ V /| |_) \__ \
|_| |_|\___/_/\_\/_/\_\_| |_| |_|\__,_|\__\___|       \_/ | .__/|___/
                                                          |_|
     bug-bounty VPS provisioner — github.com/hexxmate/hexxmate-vps
EOF
}

preflight() {
  log "preflight"
  [ "$(id -u)" -ne 0 ] || die "run as a normal sudo-capable user, NOT root (so files are owned by you)."
  have sudo || die "sudo is required."
  # Trigger (and cache) one sudo auth up front, so nothing stalls mid-run.
  if ! sudo -n true 2>/dev/null; then
    warn "sudo will prompt once now (it becomes passwordless after 90-permissions)."
    sudo -v
  fi
  if have lsb_release; then
    local id; id="$(lsb_release -is 2>/dev/null || true)"
    case "${id}" in Ubuntu|Debian|Pop|Kali|Linuxmint) ok "OS: ${id} $(lsb_release -rs)";;
      *) warn "untested OS '${id}' — built for Ubuntu/Debian LTS; continuing.";; esac
  fi
  ok "running as ${TARGET_USER} (home ${TARGET_HOME})"
}

modules() { find "${ROOT_DIR}/lib" -maxdepth 1 -name '[0-9]*.sh' | sort; }

run_module() { local m="$1"; log "── ${m##*/} ──"; bash "${m}"; }

main() {
  case "${1:-}" in
    --list) modules | sed 's#.*/##'; exit 0 ;;
    -h|--help) sed -n '2,12p' "${BASH_SOURCE[0]}"; exit 0 ;;
  esac

  banner
  preflight

  if [ $# -gt 0 ]; then
    for m in $(modules); do
      case "${m##*/}" in "$1"*) run_module "${m}";; esac
    done
  else
    for m in $(modules); do run_module "${m}"; done
  fi

  echo
  ok "setup complete."
  echo "  1) load PATH:   source /etc/profile.d/bbvps.sh   (or open a new shell)"
  echo "  2) verify:      ${ROOT_DIR}/doctor.sh"
  echo "  3) API keys:    cp ${ROOT_DIR}/config/env.example ~/.bbvps.env && edit && ${ROOT_DIR}/keys.sh"
  echo "  4) manual bits: ${ROOT_DIR}/docs/MANUAL-STEPS.md"
}

main "$@"
