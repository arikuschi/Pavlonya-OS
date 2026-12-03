#!/usr/bin/bash
# niri-cosmic/build.sh — Bindeglied für die Sitzung „COSMIC auf Niri“ (Test, 03.12.2026).
#
# cosmic-session startet statt cosmic-comp einen anderen Compositor (`cosmic-session niri`),
# wartet aber auf die Umgebungsvariablen, die sonst cosmic-comp über COSMIC_SESSION_SOCK
# schickt (WAYLAND_DISPLAY, DISPLAY). Das übernimmt cosmic-ext-alternative-startup, das Niri
# per spawn-at-startup startet. Upstream: github.com/Drakulix/cosmic-ext-alternative-startup
# (GPL-3.0-only), fest auf einen Commit mit Prüfsumme. Gegen COSMIC 1.12 geprüft: cosmic-comp
# schickt dort nur noch SetEnv — dieselbe Nachricht wie hier (src/session.rs, epoch-1.12.0).
#
# Eigene Baustufe, damit Rust und Cargo nicht im Image landen. Ergebnis in /out,
# eingespielt von build_files/50-system.sh.
set -euxo pipefail

COMMIT=8ceda00197c7ec0905cf1dccdc2d67d738e45417
SHA256=c5923f30dea9a71dc769927bc1abaab63dcbfc32180fd9a2c84ba04d6c0f7efd

dnf -y install cargo rust

cd /tmp
curl -fsSL -o quelle.tar.gz \
    "https://github.com/Drakulix/cosmic-ext-alternative-startup/archive/${COMMIT}.tar.gz"
echo "${SHA256}  quelle.tar.gz" | sha256sum -c -
tar xzf quelle.tar.gz
cd "cosmic-ext-alternative-startup-${COMMIT}"
cargo build --release --locked

mkdir -p /out
install -m755 target/release/cosmic-ext-alternative-startup /out/
install -m644 LICENSE /out/LICENSE
ls -l /out
