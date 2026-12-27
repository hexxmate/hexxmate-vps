#!/usr/bin/env bash
# Shared helpers for all hexxmate-vps install modules.
# Sourced by setup.sh and each lib/*.sh module. Not meant to run directly.

set -euo pipefail

# --- paths -------------------------------------------------------------------
# ROOT_DIR is the repo checkout. setup.sh exports it; fall back if sourced alone.
: "${ROOT_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export ROOT_DIR
export TOOLS_YAML="${ROOT_DIR}/tools.yaml"

# Central tool home — everything the hunter installs lives here, owned by the
# user (never root), so no tool install or run ever needs a password.
export OPT="${OPT:-/opt/tools}"
export OPT_BIN="${OPT}/bin"
export OPT_REPOS="${OPT}/repos"
export OPT_WORDLISTS="${OPT}/wordlists"

export GOROOT="${GOROOT:-/usr/local/go}"
export GOPATH="${GOPATH:-${OPT}/go}"
export GOBIN="${GOBIN:-${OPT_BIN}}"

# The user the box is being set up for (the sudo-capable human/agent account),
# never root even when a module calls sudo internally.
export TARGET_USER="${SUDO_USER:-${USER:-$(id -un)}}"
export TARGET_HOME
TARGET_HOME="$(getent passwd "${TARGET_USER}" | cut -d: -f6)"
export TARGET_HOME="${TARGET_HOME:-$HOME}"

# Make the freshly-installed toolchains usable within this same run.
export PATH="${GOROOT}/bin:${OPT_BIN}:${TARGET_HOME}/.local/bin:${TARGET_HOME}/.cargo/bin:${PATH}"

# --- non-interactive everything ---------------------------------------------
# So apt, needrestart and kernel-upgrade prompts never stall an autonomous run.
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
export NEEDRESTART_SUSPEND=1
export PIP_ROOT_USER_ACTION=ignore
export GOFLAGS="${GOFLAGS:-}"

# --- logging -----------------------------------------------------------------
if [ -t 1 ]; then
  _C_B=$'\033[1m'; _C_G=$'\033[32m'; _C_Y=$'\033[33m'; _C_R=$'\033[31m'; _C_C=$'\033[36m'; _C_0=$'\033[0m'
else
  _C_B=""; _C_G=""; _C_Y=""; _C_R=""; _C_C=""; _C_0=""
fi
log()   { printf '%s==>%s %s\n' "${_C_C}${_C_B}" "${_C_0}" "$*"; }
ok()    { printf '%s  ok%s %s\n' "${_C_G}" "${_C_0}" "$*"; }
warn()  { printf '%swarn%s %s\n' "${_C_Y}" "${_C_0}" "$*" >&2; }
err()   { printf '%s err%s %s\n' "${_C_R}" "${_C_0}" "$*" >&2; }
die()   { err "$*"; exit 1; }

# --- small utilities ---------------------------------------------------------
have()  { command -v "$1" >/dev/null 2>&1; }

# Run a command as root. We are a normal user; escalate only for root-only work.
as_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo -n "$@"; fi
}

# Run a command as the target user (used when the orchestrator itself is root).
as_user() {
  if [ "$(id -un)" = "${TARGET_USER}" ]; then "$@"; else sudo -u "${TARGET_USER}" -H "$@"; fi
}

# git clone (or fast-forward if already present) into the central repos dir.
clone_or_update() {
  local url="$1" dest="$2"
  if [ -d "${dest}/.git" ]; then
    log "update $(basename "${dest}")"
    git -C "${dest}" pull --ff-only --quiet || warn "could not fast-forward ${dest}"
  else
    log "clone  ${url}"
    git clone --depth 1 --quiet "${url}" "${dest}"
  fi
}

# Bootstrap mikefarah/yq (static Go binary) so modules can read tools.yaml.
ensure_yq() {
  have yq && return 0
  log "bootstrap yq (reads tools.yaml)"
  local arch; arch="$(uname -m)"
  case "${arch}" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) die "unsupported arch for yq: ${arch}" ;;
  esac
  as_root curl -fsSL \
    "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${arch}" \
    -o /usr/local/bin/yq
  as_root chmod +x /usr/local/bin/yq
  ok "yq $(yq --version 2>/dev/null)"
}

# Read values out of tools.yaml by install method.
#   yq_packages <method>  -> prints one `package` per line for that method
yq_packages() { yq -r ".tools[] | select(.method == \"$1\") | .package" "${TOOLS_YAML}"; }
yq_names()    { yq -r ".tools[] | select(.method == \"$1\") | .name"    "${TOOLS_YAML}"; }
