#!/usr/bin/env bash
# Language toolchains: Go (latest, from go.dev) and uv (Python tool manager).
# No apt Go (stale); no pip into the system Python (PEP 668 safe).
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# ---- Go ---------------------------------------------------------------------
install_go() {
  local latest
  latest="$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -n1)"   # e.g. go1.26.x
  [ -n "${latest}" ] || die "could not determine latest Go version from go.dev"

  if have go && [ "$(go version | awk '{print $3}')" = "${latest}" ]; then
    ok "Go up to date (${latest})"
    return 0
  fi

  local arch; arch="$(uname -m)"
  case "${arch}" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) die "unsupported arch for Go: ${arch}" ;;
  esac

  log "install ${latest} (linux-${arch})"
  local tmp; tmp="$(mktemp -d)"
  curl -fsSL "https://go.dev/dl/${latest}.linux-${arch}.tar.gz" -o "${tmp}/go.tgz"
  as_root rm -rf /usr/local/go
  as_root tar -C /usr/local -xzf "${tmp}/go.tgz"
  rm -rf "${tmp}"
  ok "$(/usr/local/go/bin/go version)"
}

# ---- uv (Astral) ------------------------------------------------------------
install_uv() {
  if have uv; then
    uv self update >/dev/null 2>&1 || true
    ok "uv present ($(uv --version))"
  else
    log "install uv"
    curl -LsSf https://astral.sh/uv/install.sh | sh
    ok "uv installed"
  fi
  # Ensure a managed CPython exists so isolated tool venvs never touch system py.
  "${TARGET_HOME}/.local/bin/uv" python install 2>/dev/null \
    || uv python install 2>/dev/null || warn "uv python install skipped"
}

log "language toolchains"
install_go
install_uv
ok "toolchains ready"
