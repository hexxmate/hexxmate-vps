#!/usr/bin/env bash
# Health check: run every tool's `verify` command from tools.yaml and print a
# table. Writes versions.lock. Exit non-zero if anything is missing.
#   ./doctor.sh            check everything
#   ./doctor.sh --lock     also (re)write versions.lock only
set -uo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${ROOT_DIR}/lib/common.sh" 2>/dev/null || { echo "common.sh missing"; exit 1; }
ensure_yq

LOCK="${ROOT_DIR}/versions.lock"
pass=0; fail=0
: > "${LOCK}.tmp"

printf '%-22s %-9s %s\n' "TOOL" "STATUS" "VERSION/NOTE"
printf '%-22s %-9s %s\n' "----" "------" "------------"

# name<TAB>verify for every tool entry.
while IFS=$'\t' read -r name verify; do
  [ -n "${name}" ] || continue
  if out="$(bash -c "${verify}" 2>&1)"; then
    ver="$(printf '%s' "${out}" | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1)"
    printf '%-22s %sok%s       %s\n' "${name}" "${_C_G}" "${_C_0}" "${ver:-present}"
    printf '%s\t%s\n' "${name}" "${ver:-present}" >> "${LOCK}.tmp"
    pass=$((pass+1))
  else
    printf '%-22s %sMISSING%s  %s\n' "${name}" "${_C_R}" "${_C_0}" "$(printf '%s' "${out}" | head -n1)"
    fail=$((fail+1))
  fi
done < <(yq -r '.tools[] | .name + "\t" + .verify' "${TOOLS_YAML}")

mv "${LOCK}.tmp" "${LOCK}"
echo
printf 'passed %s%d%s / %d   (missing %s%d%s)   lockfile: %s\n' \
  "${_C_G}" "${pass}" "${_C_0}" "$((pass+fail))" "${_C_R}" "${fail}" "${_C_0}" "${LOCK}"

[ "${fail}" -eq 0 ]
