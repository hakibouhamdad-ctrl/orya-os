#!/bin/bash
# Construit l'ISO dans un conteneur Debian 13 privilegie
set -euo pipefail
apt-get update
apt-get install -y live-build
cd /w/iso
lb config --distribution trixie --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid --debian-installer none \
  --iso-volume "ORYA_OS_01" --iso-application "ORYA OS" \
  --bootappend-live "boot=live components quiet splash locales=fr_FR.UTF-8 keyboard-layouts=fr timezone=Africa/Porto-Novo hostname=orya username=orya"
lb build
mv ./*.iso /w/orya-os-0.1.iso
