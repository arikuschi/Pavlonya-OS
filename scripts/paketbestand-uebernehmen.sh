#!/usr/bin/bash
# Paketbestand aus einem angehaltenen Bau übernehmen.
#   scripts/paketbestand-uebernehmen.sh <Lauf-Nummer> [Fedora-Version]
# Die Lauf-Nummer steht in der Adresse des Laufs auf GitHub (…/actions/runs/<Nummer>) oder in
# „gh run list“. Das Skript schreibt nur die Liste und zeigt die Änderung — committen erst, wenn
# jedes neue und jedes fehlende Paket erklärt ist.
set -euo pipefail
cd "$(dirname "$0")/.."
LAUF="${1:?Lauf-Nummer fehlt}"
FEDORA="${2:-45}"
LISTE="paketbestand/${FEDORA}.txt"
NEU="$(mktemp)"
trap 'rm -f "${NEU}"' EXIT
# Log des gescheiterten Jobs direkt über die API: „gh run view --log-failed“ liefert das Log nicht
# vollständig und ließ die Liste aus (gh 2.104, 14.12.2026)
JOB="$(gh run view "${LAUF}" --json jobs -q '.jobs[] | select(.conclusion == "failure") | .databaseId' | head -n 1)"
[[ -n "${JOB}" ]] || { echo "Im Lauf ${LAUF} ist kein Job gescheitert." >&2; exit 1; }
gh api --allow-escape-sequences "repos/{owner}/{repo}/actions/jobs/${JOB}/logs" | sed -n 's/.*PAKETBESTAND-IST \([^ ]*\)$/\1/p' | tr -d '\r' > "${NEU}"
if [[ ! -s "${NEU}" ]]; then
    echo "Im Lauf ${LAUF} steht keine Paketliste — ist er am Schritt „Paketbestand prüfen“ gescheitert?" >&2
    exit 1
fi
{ sed -n '/^#/p' "${LISTE}"; LC_ALL=C sort -u "${NEU}"; } > "${LISTE}.neu"
mv "${LISTE}.neu" "${LISTE}"
git --no-pager diff --stat -- "${LISTE}"
git --no-pager diff -U0 -- "${LISTE}" | grep -E '^[+-][^+-]' || true
