# NovaNET - Network & Diagnostic Tool

Zero-dependency **Windows 10/11** and **Linux** network configuration, diagnostics, local AI endpoint probing, and hardware/VRAM monitoring toolbox.

Developed by **SuperNova**

## Releases & Patch Notes
Download the latest stable `.bat` (Windows) or `.sh` (Linux) release from the **[Releases](../../releases)** page, or view full version history and timestamps in **[CHANGELOG.md](CHANGELOG.md)**:
- **v2.5.3 Linux Edition (Stable):** Native Bash + Python 3 stdlib port with full `[1]`–`[D]` feature parity, cross-OS `TCP 52010` Windows↔Linux LAN throughput interop, shared `favorites.txt` format, auto-detected Wi-Fi power-save toggle, and `AF_PACKET` raw packet sniffer with bright-purple hostname resolution. Works on most mainstream Linux distros (see compatibility & exceptions below).
- **v2.5.3 Windows (Latest Stable):** Adds `[V]` Visual ASCII Network Topology Map with device icons and `[T]` live tagging, `[D]` Nmap-style Deep Host Fingerprinter (NBNS, mDNS, ICMP TTL, 17-port service & SSH/HTTP banner grabs), `[D]` Packet Sniffer bright-purple IP→Hostname resolution, and full Favorites hostname sync/editing.
- **v2.4.1 (Stable):** Replaces passive ARP with the Active `/24` Network Devices Sweeper (OUI lookup + Wake-on-LAN), adds persistent Favorites across target prompts, upgrades `[A]` into a Cloud + LAN AI Agent Watchdog, fixes stale GPU registry detection, standardizes submenu colors, and delivers major WMI/CIM/firewall speedups.
- **v2.3.0 (Stable):** Adds Local AI API/TTFT/Tok/s probe, LAN peer throughput & jitter tester, AMD GPU VRAM contention monitor, AI socket watchdog, and raw IPv4 packet sniffer (`SIO_RCVALL`).
- **v2.1.0 (Stable):** Core IP/MAC, hardware specs, ARP scanner, network troubleshooter, bandwidth test, live latency monitor, firewall console, and restore point rollback.

## Requirements

### Windows Edition (`.bat`)
- Windows 10 / 11 (Administrator privileges — auto-elevates via UAC)
- No Python, Npcap/WinPcap, or external binaries required

### Linux Edition (`.sh`)
- Works out of the box on **most mainstream Linux distributions** (Kali, Ubuntu, Debian, Linux Mint, Fedora, Arch, Manjaro, Pop!_OS, Raspberry Pi OS, etc.) with Bash 4+, Python 3 (stdlib only), `iproute2` (`ip`/`ss`), `ping`, and `curl`.
- Run with `sudo bash "NovaNET_linux_stable - 2.5.3.sh"` for full privileges (`[B]` firewall changes & `[D]` `AF_PACKET` raw sniffing), or plain `bash` for unprivileged tools.
- **Known Exceptions / Distro Caveats:**
  - **Firewall `[B]` & Restore `[C]`:** Targets `ufw` with an `iptables` fallback. Distros using `firewalld` (Fedora/RHEL/openSUSE) or pure `nftables` without `iptables-nft` may not have full firewall rule management.
  - **Troubleshooter `[4]` Quick Repairs:** DNS flush (`[F]`) requires `systemd-resolved` (`resolvectl`), service restart (`[R]`) requires `NetworkManager` (not `systemd-networkd`), and Wi-Fi power-save (`[W]`) requires `iw` and a supported wireless NIC.
  - **GPU / VRAM Monitor `[9]`:** Live VRAM telemetry supports AMD (`amdgpu` sysfs) and NVIDIA (`nvidia-smi`); Intel iGPUs and VMs fall back to basic `lspci` adapter detection.
  - **Minimal / Embedded Distros (Alpine, OpenWrt):** Do not bundle `bash`, `python3`, `iproute2`, or `curl` by default; these must be installed first.
  - **Android (Termux):** Standard/AI modules (`[1]`–`[8]`, `[A]`) work after `pkg install python curl iproute2`, while root-only modules (`[B]` firewall, `[D]` `AF_PACKET` sniffing) require root.
