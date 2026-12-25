#!/usr/bin/env bash
set -euo pipefail

CONTROLS=(
  "net.ipv4.tcp_syncookies=1"
  "net.ipv4.tcp_max_syn_backlog=4096"
  "net.ipv4.tcp_synack_retries=2"
  "net.ipv4.tcp_rfc1337=1"
  "net.ipv4.tcp_fin_timeout=15"
  "net.ipv4.tcp_keepalive_time=600"
  "net.ipv4.conf.all.rp_filter=1"
  "net.ipv4.conf.default.rp_filter=1"
  "net.ipv4.conf.all.log_martians=1"
  "net.ipv4.conf.all.accept_redirects=0"
  "net.ipv4.conf.all.send_redirects=0"
  "net.ipv4.conf.all.accept_source_route=0"
  "net.ipv4.icmp_echo_ignore_broadcasts=1"
  "kernel.randomize_va_space=2"
  "kernel.kptr_restrict=2"
  "kernel.dmesg_restrict=1"
  "kernel.kexec_load_disabled=1"
  "kernel.sysrq=0"
  "kernel.perf_event_paranoid=3"
  "kernel.yama.ptrace_scope=1"
  "kernel.unprivileged_bpf_disabled=1"
  "net.core.bpf_jit_harden=2"
  "fs.protected_hardlinks=1"
  "fs.protected_symlinks=1"
  "fs.protected_fifos=2"
  "fs.suid_dumpable=0"
)

PASSED=0
FAILED=0
TOTAL=${#CONTROLS[@]}

for entry in "${CONTROLS[@]}"; do
  key="${entry%%=*}"
  expected="${entry#*=}"
  actual="$(sysctl -n "$key" 2>/dev/null || echo "UNAVAILABLE")"

  if [[ "$actual" == "$expected" ]]; then
    echo "[OK]   ${key} = ${actual}"
    ((PASSED+=1))
  else
    echo "[FAIL] ${key} = ${actual} (expected: ${expected})"
    ((FAILED+=1))
  fi
done

echo "---"
if [[ $FAILED -eq 0 ]]; then
  echo "[PASS] ${PASSED}/${TOTAL} kernel controls enforced"
else
  echo "[WARN] ${PASSED}/${TOTAL} enforced, ${FAILED} failed"
  exit 1
fi
