![Kernel and sysctl Hardening Overview](banner9p1.jpg)

# Linux Kernel & `sysctl` Hardening Baseline

A modular, zero-reboot Linux kernel hardening baseline deployed via `/etc/sysctl.d/` drop-ins. Protects production servers across four layers: TCP/SYN flood resilience, IPv4/IPv6 anti-spoofing, kernel memory protection, and process/eBPF/filesystem exploit mitigation.

## Defense Layers

- **Step 01 — TCP & SYN Flood (`99-kerlix-tcp.conf`)** — SYN cookies, backlog tuning, fast SYN-ACK retry drop, RFC 1337 TIME-WAIT protection, and idle hold timeouts.
- **Step 02 — Anti-Spoofing & Routing (`99-kerlix-network.conf`)** — Strict Reverse Path Filtering (`rp_filter = 1`), Martian packet logging, and IPv4/IPv6 ICMP redirect + RA lock.
- **Step 03 — Kernel & Memory (`99-kerlix-kernel.conf`)** — Full ASLR (`2`), kernel pointer hiding (`kptr_restrict = 2`), `dmesg` lock, `kexec` disable, and `perf_event_paranoid = 3`.
- **Step 04 — Process, eBPF & Filesystem (`99-kerlix-fs-bpf.conf`)** — `yama.ptrace_scope`, unprivileged eBPF disable, BPF JIT hardening, symlink/hardlink/FIFO race defense, and SUID core dump lock.

---

## Step 01 — TCP & SYN Flood Defense

![Step 01 TCP and SYN Flood Defense](banner9p2.jpg)

Mitigates half-open SYN floods, forged RST injection on `TIME-WAIT` sockets, and slow-drain connection holds.

---

## Step 02 — Anti-Spoofing & Routing Lock

![Step 02 Anti-Spoofing and Routing Lock](banner9p3.jpg)

Enforces strict reverse path filtering to drop forged source IPs, logs impossible Martian packets, and blocks IPv4/IPv6 MITM route redirects.

---

## Step 03 — Kernel & Memory Lock

![Step 03 Kernel and Memory Lock](banner9p4.jpg)

Hardens kernel memory layout with full ASLR, hides kernel symbol pointers from unprivileged users, and blocks live kernel replacement via `kexec`.

---

## Step 04 — Process, eBPF & Filesystem Lock

![Step 04 Process eBPF and Filesystem Lock](banner9p5.jpg)

Blocks cross-process memory snooping (`ptrace`), disables unprivileged eBPF programs, blinds BPF JIT constants, and stops symlink/FIFO race exploits.

---

## Step 05 — Apply & Audit Live (Zero-Reboot)

![Step 05 Apply and Audit Live](banner9p6.jpg)

Clone the repository, install the 4 drop-ins, reload live with `sysctl --system`, and run the automated compliance check:

```bash
git clone [https://github.com/KerlixOS/kernel-sysctl-baseline.git](https://github.com/KerlixOS/kernel-sysctl-baseline.git)
cd kernel-sysctl-baseline
chmod +x install.sh verify-sysctl.sh
sudo ./install.sh
./verify-sysctl.sh
```

> **Docker & WireGuard Note:** This baseline intentionally leaves `net.ipv4.ip_forward` untouched so Docker bridge networking and WireGuard VPN routing continue to work without disruption. If your host is a standalone non-container server, you may additionally set `net.ipv4.ip_forward = 0`.
