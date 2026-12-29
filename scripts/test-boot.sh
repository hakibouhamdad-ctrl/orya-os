#!/bin/bash
# Demarre l'ISO dans QEMU et attend le bureau (ne teste pas le menu de demarrage)
set -euo pipefail
ISO=orya-os-0.1.iso
mkdir -p boot
xorriso -osirrox on -indev "$ISO" -extract /live boot/live >/dev/null 2>&1
KERNEL=$(ls boot/live/vmlinuz* | head -1)
INITRD=$(ls boot/live/initrd* | head -1)
touch serial.log
qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 6144 \
  -kernel "$KERNEL" -initrd "$INITRD" -cdrom "$ISO" \
  -append "boot=live components username=orya orya.ci console=ttyS0" \
  -vga virtio -display none -serial file:serial.log \
  -monitor unix:mon.sock,server,nowait &
PID=$!
trap 'kill $PID 2>/dev/null || true' EXIT
for i in $(seq 1 90); do
  sleep 10
  grep -qaE 'ORYA-DESKTOP-(OK|FAIL)' serial.log && break
  kill -0 $PID || break
done
echo "screendump screen.ppm" | socat - UNIX-CONNECT:mon.sock || true
sleep 3
[ -f screen.ppm ] && convert screen.ppm screen.png || true
tail -80 serial.log
grep -qa ORYA-DESKTOP-OK serial.log
