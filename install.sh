#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "[ERROR] Run as root: sudo ./install.sh"
  exit 1
fi

echo "[*] Installing Kerlix sysctl.d drop-in configs..."
install -m 0644 99-kerlix-tcp.conf /etc/sysctl.d/99-kerlix-tcp.conf
install -m 0644 99-kerlix-network.conf /etc/sysctl.d/99-kerlix-network.conf
install -m 0644 99-kerlix-kernel.conf /etc/sysctl.d/99-kerlix-kernel.conf
install -m 0644 99-kerlix-fs-bpf.conf /etc/sysctl.d/99-kerlix-fs-bpf.conf

echo "[*] Reloading live kernel parameters (zero-reboot)..."
sysctl --system >/dev/null

echo "[OK] Applied 4 Kerlix sysctl.d files. Run ./verify-sysctl.sh to audit."
