# NovaNET - Network & Diagnostic Tool

Zero-dependency **Windows 10/11**, **Linux**, and **Android (APK)** network configuration, diagnostics, local AI endpoint probing, and hardware/VRAM monitoring toolbox.

Developed by **SuperNova**

## Releases & Patch Notes
Download the latest stable `.bat` (Windows), `.sh` (Linux), or `.apk` (Android) release directly from `main` or the **[Releases](../../releases)** page, and view full version history with timestamps in **[CHANGELOG.md](CHANGELOG.md)**.

### Latest Releases (`main` branch)
- **v2.5.3 Windows (Latest Stable — `NovaNET_stable - 2.5.3.bat`):** Adds `[V]` Visual ASCII Network Topology Map with device icons and `[T]` live tagging, `[D]` Nmap-style Deep Host Fingerprinter (NBNS, mDNS, ICMP TTL, 17-port service & SSH/HTTP banner grabs), `[D]` Packet Sniffer bright-purple IP→Hostname resolution, and full Favorites hostname sync/editing.
- **v2.5.3 Linux Edition (Stable — `NovaNET_linux_stable - 2.5.3.sh`):** Native Bash + Python 3 stdlib port with full `[1]`–`[D]` feature parity, cross-OS `TCP 52010` Windows↔Linux LAN throughput interop, shared `favorites.txt` format, auto-detected Wi-Fi power-save toggle, and `AF_PACKET` raw packet sniffer with bright-purple hostname resolution. Works on most mainstream Linux distros (see compatibility & exceptions below).
- **v2.5.3 Android Edition (Stable — `NovaNET_android_stable - 2.5.3.apk`):** Native Kotlin + Jetpack Compose mobile app (`Android 8.0+`) featuring the neon dark NovaNET UI, `[1]` IP/Wi-Fi Info, `[2]` Device Specs & Battery Telemetry, `[3]` Active `/24` Subnet Sweeper + `[V]` Visual Topology Map + `[D]` Deep Host Fingerprinter (NBNS/mDNS/19-port banners) + `[W]` Wake-on-LAN, `[4]`–`[6]` Diagnostics / Cloudflare Speed Test / Live 24-Col Dual Latency & Throughput Graph, `[7]` & `[A]` Local AI Probe & LAN AI Sweep, `[8]` `TCP 52010` Peer Throughput (**wire-compatible with Windows & Linux NovaNET**), `[B]` Port Sweeper & TCP Listener, and `[F]` Favorites Vault.

### Older / Archived Versions (`archive` branch & [Releases](../../releases))
Previous stable builds are moved out of `main` into the **[`archive`](../../tree/archive)** branch (and remain downloadable on **[Releases](../../releases)**):
- **v2.4.1 (Archived):** Replaces passive ARP with the Active `/24` Network Devices Sweeper (OUI lookup + Wake-on-LAN), adds persistent Favorites across target prompts, upgrades `[A]` into a Cloud + LAN AI Agent Watchdog, fixes stale GPU registry detection, standardizes submenu colors, and delivers major WMI/CIM/firewall speedups.
- **v2.3.0 (Archived):** Adds Local AI API/TTFT/Tok/s probe, LAN peer throughput & jitter tester, AMD GPU VRAM contention monitor, AI socket watchdog, and raw IPv4 packet sniffer (`SIO_RCVALL`).
- **v2.1.0 (Archived):** Core IP/MAC, hardware specs, ARP scanner, network troubleshooter, bandwidth test, live latency monitor, firewall console, and restore point rollback.

## Requirements

### Windows Edition (`.bat`)
- Windows 10 / 11 (Administrator privileges — auto-elevates via UAC)
- No Python, Npcap/WinPcap, or external binaries required

### Android Edition (`.apk`)
- Android 8.0 (API 26) or newer — no root required.
- **Google Play Protect Warning:** Because this APK is sideloaded directly from GitHub (not published on the Google Play Store), **Google Play Protect will block the installation by default**. When the Play Protect prompt appears, tap **More details** / **More options** → **Install anyway**.
- **Android Sandbox Limitations (Non-Root):**
  - `[9]` Per-process GPU VRAM monitoring, `[B]`/`[C]` OS firewall rule editing & rollback, and `[D]` raw `AF_PACKET` packet sniffing require root on Android and are omitted in the non-root build.
  - Android 10+ restricts reading hardware MAC addresses and `/proc/net/arp`, so device discovery relies on active ICMP/TCP reachability, NBNS (`UDP 137`), mDNS (`UDP 5353`), and service banner fingerprinting.
  - `[B]` TCP Port Listener binds unprivileged ports (`1025–65535`).

### Linux Edition (`.sh`)
- Works out of the box on **most mainstream Linux distributions** (Kali, Ubuntu, Debian, Linux Mint, Fedora, Arch, Manjaro, Pop!_OS, Raspberry Pi OS, etc.) with Bash 4+, Python 3 (stdlib only), `iproute2` (`ip`/`ss`), `ping`, and `curl`.
- Run with `sudo bash "NovaNET_linux_stable - 2.5.3.sh"` for full privileges (`[B]` firewall changes & `[D]` `AF_PACKET` raw sniffing), or plain `bash` for unprivileged tools.
- **Known Exceptions / Distro Caveats:**
  - **Firewall `[B]` & Restore `[C]`:** Targets `ufw` with an `iptables` fallback. Distros using `firewalld` (Fedora/RHEL/openSUSE) or pure `nftables` without `iptables-nft` may not have full firewall rule management.
  - **Troubleshooter `[4]` Quick Repairs:** DNS flush (`[F]`) requires `systemd-resolved` (`resolvectl`), service restart (`[R]`) requires `NetworkManager` (not `systemd-networkd`), and Wi-Fi power-save (`[W]`) requires `iw` and a supported wireless NIC.
  - **GPU / VRAM Monitor `[9]`:** Live VRAM telemetry supports AMD (`amdgpu` sysfs) and NVIDIA (`nvidia-smi`); Intel iGPUs and VMs fall back to basic `lspci` adapter detection.
  - **Minimal / Embedded Distros (Alpine, OpenWrt):** Do not bundle `bash`, `python3`, `iproute2`, or `curl` by default; these must be installed first.
  - **Android (Termux):** Standard/AI modules (`[1]`–`[8]`, `[A]`) work after `pkg install python curl iproute2`, while root-only modules (`[B]` firewall, `[D]` `AF_PACKET` sniffing) require root.
