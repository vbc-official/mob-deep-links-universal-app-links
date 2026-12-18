#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="085"
SKILL_SLUG="mob-deep-links-universal-app-links"
REPO_URL="https://github.com/vbc-official/mob-deep-links-universal-app-links.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Domain & Path Matrix" "Canonical domains, subdomains, and URL path patterns to open in-app."
  printf '  - %s: %s\n' "iOS App Identifiers" "Apple Team ID and Bundle Identifier(s) for AASA."
  printf '  - %s: %s\n' "Android App Identifiers" "Package name and SHA-256 signing certificate fingerprints (debug + Play App Signing)."
  printf '  - %s: %s\n' "Auth & Fallback Rules" "Behavior when unauthenticated or when a link points to an unsupported route."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Valid /.well-known/apple-app-site-association and /.well-known/assetlinks.json files."
  printf '%s\n' "2. [ ] Configured Xcode Associated Domains and AndroidManifest autoVerify intent-filters."
  printf '%s\n' "3. [ ] Typed URL parser with auth-gated pending-link replay."
  printf '%s\n' "4. [ ] Verification logs from adb pm get-app-links and iOS physical device tests."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
