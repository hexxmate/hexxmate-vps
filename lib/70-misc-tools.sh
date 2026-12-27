#!/usr/bin/env bash
# Special tools: release binaries + git-clone-with-wrapper. Each listed in
# tools.yaml (method: special) so the repo is documented and doctor verifies it.
# Failures here are non-fatal (warn) — the core suite is already installed.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

log "misc tools (release binaries + cloned)"
install -d -m 0755 "${OPT_BIN}" "${OPT_REPOS}"

ARCH="$(uname -m)"
case "${ARCH}" in x86_64|amd64) ARCH=amd64 ;; aarch64|arm64) ARCH=arm64 ;; esac

# Find a release asset URL by regex (uses the GitHub API; jq from 00-system).
gh_latest_asset() { # <owner/repo> <extended-regex>
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" 2>/dev/null \
    | jq -r '.assets[].browser_download_url' | grep -E "$2" | head -n1
}

# Build a Python-script tool: clone, isolated uv venv, wrapper on PATH.
py_script_tool() { # <repo-url> <dirname> <wrapper-name> <entry.py>
  local url="$1" dir="${OPT_REPOS}/$2" wrapper="$3" entry="$4"
  clone_or_update "${url}" "${dir}"
  ( cd "${dir}" && uv venv --quiet .venv \
      && uv pip install --quiet --python .venv/bin/python -r requirements.txt ) \
    || warn "venv/deps for $2 failed"
  cat > "${OPT_BIN}/${wrapper}" <<EOF
#!/usr/bin/env bash
exec "${dir}/.venv/bin/python" "${dir}/${entry}" "\$@"
EOF
  chmod +x "${OPT_BIN}/${wrapper}"
}

# ---- feroxbuster (official installer -> OPT_BIN) ----------------------------
if ! have feroxbuster; then
  log "feroxbuster"
  ( cd "${OPT_BIN}" && curl -fsSL \
      https://raw.githubusercontent.com/epi052/feroxbuster/main/install-nix.sh \
      | bash -s "${OPT_BIN}" ) || warn "feroxbuster install failed"
fi

# ---- trufflehog (official installer -> OPT_BIN) -----------------------------
if ! have trufflehog; then
  log "trufflehog"
  curl -fsSL https://raw.githubusercontent.com/trufflesecurity/trufflehog/main/scripts/install.sh \
    | sh -s -- -b "${OPT_BIN}" || warn "trufflehog install failed"
fi

# ---- gitleaks (release tarball) ---------------------------------------------
if ! have gitleaks; then
  log "gitleaks"
  url="$(gh_latest_asset gitleaks/gitleaks "linux_(x64|amd64)" )"
  [ "${ARCH}" = arm64 ] && url="$(gh_latest_asset gitleaks/gitleaks 'linux_arm64')"
  if [ -n "${url}" ]; then
    tmp="$(mktemp -d)"; curl -fsSL "${url}" -o "${tmp}/g.tgz" \
      && tar -C "${tmp}" -xzf "${tmp}/g.tgz" gitleaks \
      && install -m0755 "${tmp}/gitleaks" "${OPT_BIN}/gitleaks"; rm -rf "${tmp}"
  else warn "gitleaks asset not found"; fi
fi

# ---- x8 (release binary) ----------------------------------------------------
if ! have x8; then
  log "x8"
  url="$(gh_latest_asset Sh1Yo/x8 "linux.*(${ARCH}|x86_64)|x8_${ARCH}")"
  if [ -n "${url}" ]; then
    tmp="$(mktemp -d)"; curl -fsSL "${url}" -o "${tmp}/x8.bin"
    case "${url}" in
      *.tar.gz|*.tgz) tar -C "${tmp}" -xzf "${tmp}/x8.bin" \
          && install -m0755 "$(find "${tmp}" -type f -name x8 | head -n1)" "${OPT_BIN}/x8" ;;
      *) install -m0755 "${tmp}/x8.bin" "${OPT_BIN}/x8" ;;
    esac
    rm -rf "${tmp}"
  else warn "x8 asset not found (optional)"; fi
fi

# ---- massdns (resolver engine for puredns/shuffledns) -----------------------
if ! have massdns; then
  log "massdns"
  clone_or_update https://github.com/blechschmidt/massdns "${OPT_REPOS}/massdns"
  ( cd "${OPT_REPOS}/massdns" && make -s ) && install -m0755 "${OPT_REPOS}/massdns/bin/massdns" "${OPT_BIN}/massdns" \
    || warn "massdns build failed"
fi

# ---- LinkFinder / unwebpack-sourcemap (python-script tools) -----------------
have linkfinder          || py_script_tool https://github.com/GerbenJavado/LinkFinder       LinkFinder          linkfinder          linkfinder.py
have unwebpack-sourcemap || py_script_tool https://github.com/rarecoil/unwebpack-sourcemap   unwebpack-sourcemap  unwebpack-sourcemap  unwebpack_sourcemap.py

ok "misc tools done"
