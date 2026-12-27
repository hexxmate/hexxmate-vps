#!/usr/bin/env bash
# Curated wordlists into $OPT/wordlists. Not the whole kitchen sink — the lists
# a hunter actually reaches for. Big clones are shallow.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

WL="${OPT_WORDLISTS}"
log "wordlists -> ${WL}"
install -d -m 0755 "${WL}"

# ---- SecLists (the standard) ------------------------------------------------
clone_or_update https://github.com/danielmiessler/SecLists "${WL}/SecLists"

# ---- Fresh validated resolvers (trickest) -----------------------------------
clone_or_update https://github.com/trickest/resolvers "${WL}/resolvers"
ln -sf "${WL}/resolvers/resolvers.txt" "${WL}/resolvers.txt" 2>/dev/null || true

# ---- Assetnote curated best-of (downloaded, not the full mirror) ------------
AN="${WL}/assetnote"
install -d -m 0755 "${AN}"
dl() { # <url> <dest>
  [ -s "${AN}/$2" ] && { ok "have $2"; return; }
  log "fetch assetnote/$2"
  curl -fsSL "$1" -o "${AN}/$2" || warn "could not fetch $2"
}
# These two are the stable "manual" lists (no year in the filename).
dl https://wordlists-cdn.assetnote.io/data/manual/best-dns-wordlist.txt best-dns-wordlist.txt
dl https://wordlists-cdn.assetnote.io/data/manual/2m-subdomains.txt     2m-subdomains.txt

ok "wordlists ready ($(du -sh "${WL}" 2>/dev/null | cut -f1))"
echo "   The automated lists (httparchive params/subdomains, api endpoints) rotate"
echo "   their filename each year — browse and grab current ones at https://wordlists.assetnote.io/"
