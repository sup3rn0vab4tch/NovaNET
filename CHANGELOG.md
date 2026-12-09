# NovaNET Changelog & Patch Notes

All notable changes for each stable release of **NovaNET - Network & Diagnostic Tool** (developed by **SuperNova**).

---

## v2.5.3-android (Android Edition — Stable APK)
- **Pushed / Released:** `2026-12-09T22:29:00Z` (UTC)
- **Asset:** `NovaNET_android_stable - 2.5.3.apk` (Android 8.0+ / API 26+, no root required)

### Highlights & Native Android Modules
- **Native Kotlin + Jetpack Compose Neon UI:** Authentic dark NovaNET TrueColor palette, monospace terminal layout, custom launcher icon, and **SuperNova** credits.
- **`[1]` IP / Wi-Fi Adapter Info:** Active transport, IPv4/CIDR, IPv6, default gateway, DNS servers, Wi-Fi link speed, frequency, and RSSI dBm.
- **`[2]` Device Specs & Storage:** SoC/hardware, Android version/API, CPU cores/ABIs, RAM & Storage progress bars, and battery level/temp/voltage telemetry.
- **`[3]` Active `/24` Network Devices Sweeper:** Concurrent LAN sweeper with **`[V]` Visual Network Topology Map** (tap any node to rename/tag & pin), **`[D]` Deep Host Fingerprinter** (NetBIOS `UDP 137`, mDNS `UDP 5353`, 19-port async service & SSH/HTTP banner grabs), and **`[W]` Wake-on-LAN** (`UDP 9/7`).
- **`[4]`–`[6]` Diagnostics, Bandwidth & Live Graphs:** Connectivity audit (gateway/DNS/HTTPS), Cloudflare 25 MB DL / 10 MB UL speed test, and a real-time 24-column Compose Canvas dual graph for ICMP/TCP latency + live device `TrafficStats` Mbps.
- **`[7]` Local AI API Probe & `[A]` LAN AI Agent Sweep:** Probes 10 standard AI ports (`Ollama/Qwen`, `ComfyUI/Flux`, `LM Studio`, `vLLM`, `llama.cpp`, `HALO`, `Forge/A1111`, `Open WebUI`, `KoboldCPP`) with live `/v1/chat/completions` TTFT & `tok/s` benchmarking.
- **`[8]` LAN Peer Throughput (`TCP 52010`) & Jitter Burst:** Wire-compatible `[S]` 64 MB Sender and `[L]` 45s Receiver for direct Android ↔ Windows ↔ Linux NovaNET LAN benchmarks, plus 20-packet jitter/loss testing.
- **`[B]` Port Sweeper & TCP Listener + `[F]` Favorites Vault:** Async 32-port quick / custom-range port scanner, live TCP listener (ports `1025–65535`), and persistent Favorites target chips across all modules.

### Sideloading & Android Limitations
- **Google Play Protect Notice:** Because this APK is sideloaded directly from GitHub rather than the Google Play Store, **Google Play Protect will block the install**. Tap **More details** / **More options** → **Install anyway**.
- **Android Sandbox Limits (Non-Root):** OS firewall management (`[B]`/`[C]`), per-process GPU VRAM (`[9]`), hardware MAC/`/proc/net/arp` reads (Android 10+), and raw `AF_PACKET` packet sniffing (`[D]`) are restricted by Android without root.

---

## v2.5.3-linux (Linux Edition — Stable)
- **Pushed / Released:** `2026-12-09T22:02:00Z` (UTC)
- **Asset:** `NovaNET_linux_stable - 2.5.3.sh`

### Highlights & Cross-Platform Parity
- **Native Bash + Python 3 (Stdlib Only) Linux Port:** Full `[1]`–`[D]` module parity with Windows NovaNET `v2.5.3` using the identical ANSI TrueColor palette, single-key navigation, and persistent `~/NovaNET_Backups/favorites.txt` vault (with `$SUDO_USER` path resolution so favorites stay unified with or without `sudo`).
- **Complete Module Suite:**
  - `[1]` IP/MAC Adapter Info, `[2]` Hardware Specs & Storage (`lscpu`, `/proc/meminfo`, `lspci`, `lsblk`, thermal zones), `[3]` Active `/24` Network Devices Sweeper + `[V]` Visual ASCII Topology Map + `[D]` Deep Host Fingerprinter (NBNS/mDNS/TTL/17-port banner grab) + `[W]` Wake-on-LAN.
  - `[4]` Network Troubleshooter with auto-detected Wi-Fi power-save toggle (`iw`), DNS flush (`resolvectl`), and `NetworkManager` restart.
  - `[5]` Cloudflare Bandwidth Test, `[6]` Live 24-Col Dual ASCII Latency & NIC Throughput Monitor (direct `/dev/tty` non-blocking controls).
  - `[7]` Local AI API / TTFT / Tok/s Probe, `[8]` LAN Link Speed & `TCP 52010` Peer Throughput Benchmark (**wire-compatible with Windows NovaNET**), `[9]` GPU & VRAM Monitor (`amdgpu` sysfs / `nvidia-smi` / `lspci`), `[A]` AI Agent & Socket Watchdog + LAN AI Sweep.
  - `[B]` Advanced Firewall & Port Console (`ufw` / `iptables`, async Port Sweeper & TCP/UDP Listener), `[C]` Linux Network & `iptables-save` Restore Points, `[D]` `AF_PACKET` Raw IPv4 Packet Sniffer with bright-purple IP→Hostname resolution and direct `/dev/tty` live controls.

### Linux Compatibility & Exceptions
- **Works on most mainstream Linux distros:** Tested on Kali Linux and compatible with Ubuntu, Debian, Linux Mint, Fedora, Arch, Manjaro, Pop!_OS, and Raspberry Pi OS (requires Bash 4+, Python 3 stdlib, `iproute2`, `ping`, `curl`).
- **Known Exceptions:**
  - **Firewall `[B]` & Restore `[C]`:** Targets `ufw` with an `iptables` fallback; distros using `firewalld` (Fedora/RHEL/openSUSE) or pure `nftables` without `iptables-nft` may have limited firewall management.
  - **Troubleshooter `[4]` Quick Repairs:** `[F]` DNS flush requires `systemd-resolved` (`resolvectl`), `[R]` requires `NetworkManager` (not `systemd-networkd`), and `[W]` Wi-Fi power-save requires `iw` + a supported wireless NIC.
  - **GPU / VRAM Monitor `[9]`:** Full VRAM metrics require AMD (`amdgpu` sysfs) or NVIDIA (`nvidia-smi`); Intel iGPUs and VMs fall back to `lspci`.
  - **Minimal / Embedded Distros (Alpine, OpenWrt):** Require installing `bash`, `python3`, `iproute2`, and `curl` first.
  - **Android (Termux):** Standard and AI modules (`[1]`–`[8]`, `[A]`) run with `pkg install python curl iproute2`; root-only modules (`[B]` firewall, `[D]` `AF_PACKET` sniffing) require root.

---

## v2.5.3 (Latest Stable)
- **Pushed / Released:** `2026-12-09T21:24:50Z` (UTC)
- **Asset:** `NovaNET_stable - 2.5.3.bat`

### New Features (Since v2.4.1)
- **`[3]` → `[V]` Visual ASCII Network Topology Map:** Renders a hub-and-spoke ASCII network diagram right inside the Network Devices Sweeper using pure UTF-8 box-drawing icons (`PC`, `Laptop`, `Phone`, `Router [GW]`, `Server / AI Rig`, and orange `? Unknown`), up to 4 cards per row (84 columns max, fits non-fullscreen terminals). Includes **`[T]` Live Device Tagging** to assign names/icon keywords and immediately pin them to Favorites + redraw the map.
- **`[3]` → `[D]` Deep Host Fingerprint (Nmap-Style, Zero-Dependency `.NET`):** Deep-scans a single host ID or all discovered `/24` hosts using:
  - **NetBIOS Name Service (`UDP 137` NBSTAT):** Extracts Windows/Samba computer names even without router PTR records.
  - **mDNS / Bonjour (`UDP 5353` PTR):** Extracts `.local` hostnames from Android, iOS, macOS, and Linux/Avahi devices.
  - **ICMP TTL OS Heuristics (`PingReply.Options.Ttl`):** Classifies `128` (Windows), `64` (Linux/iOS/Android/macOS/Router), and `255` (Network Appliance).
  - **17-Port Async Service & Banner Grabbing:** Probes high-signal ports (`22` SSH banner, `53` DNS, `80`/`8080` HTTP `<title>` & `Server:` header, `135`/`445`/`3389` Windows SMB/RPC/RDP, `548`/`7000` macOS/AirPlay, `631`/`9100` Printers, `5555`/`8008` Android/Cast, `62078` Apple iOS `lockdownd`, `8188`/`11434` Local AI) and auto-enriches the sweep cache for `[V]` Visual Map.
- **`[D]` Raw IPv4 Packet Sniffer — Live Hostname Resolution:** Replaces known IPs in Source/Destination columns with their hostnames highlighted in **bright purple (`%C_SUBHDR%`)** (preserving `:port` alignment), sourced with zero per-packet lag from local `$env:COMPUTERNAME`, saved Favorites, the `[3]` sweep cache, and Windows' DNS resolver cache (`Get-DnsClientCache`). The optional traffic filter now matches both raw `IP:port` and resolved `Hostname:port`.

### Fixes & Improvements
- **Favorites Hostname Sync & Editing:** `[3]` Network Devices Sweeper now overlays your saved `favorites.txt` labels directly into the Hostname column, `[V]` Visual Map preserves custom gateway names (e.g., `Virgin Hub [GW]`), and Favorites Manager (`[M]` → `[P] Edit/Rename #`) now lets you edit both friendly names and target IPs with hardened batch validation guards.

---

## v2.4.1 (Stable)
- **Pushed / Released:** `2026-12-09T19:35:40Z` (UTC)
- **Asset:** `NovaNET_stable - 2.4.1.bat`

### New Features & Major Upgrades (Since v2.3.0)
- **`[3]` Network Devices Sweeper (Replaces Passive ARP Scan):** Fires 254 concurrent async `.NET` `Ping.SendPingAsync` probes across the active (or custom) `/24` subnet to populate the kernel ARP table even for ICMP-blocked Windows hosts, runs parallel reverse-DNS (`Task.WaitAll`), performs built-in OUI hardware vendor lookup + Locally Administered Bit (`0x02`) randomized MAC detection (`Private (Random)`), and adds one-key **`[F]` Save to Favorites** and **`[W]` Wake-on-LAN (`WoL`)** 102-byte UDP `9/7` Magic Packet broadcasting (by sweep ID, saved Favorite, or raw MAC).
- **Persistent Favorites System (`%USERPROFILE%\NovaNET_Backups\favorites.txt`):** Integrated into every target IP/hostname prompt (`[6]` Live Monitor, `[7]` Local AI Probe, `[8]` LAN Sender & Jitter Burst, `[B]` Port Sweeper). Displays pinned Favorites (`[PIN]`) on top and auto-remembers recent custom targets in `<5ms` pure batch, with an inline **`[M]` Favorites Manager** (Add/Pin, Rename, Delete, Clear Recents).
- **`[A]` NovaNET x HALO - AI Agent Watchdog (Cloud + LAN Upgrade):**
  - **Live Cloud & Agent Connection Detector:** Correlates active TCP sockets against Windows' DNS resolver cache (`Get-DnsClientCache`) and process signatures to flag live connections for **Gemini / Antigravity**, **ChatGPT / OpenAI**, **Claude / Anthropic**, **Qwen / Alibaba**, **Flux / Diffusion Hubs** (`bfl.ai`, `huggingface`, `civitai`, `replicate`), **DeepSeek / Grok / Perplexity / Cursor / Copilot**, and local/LAN nodes.
  - **On-Demand `[N]` LAN Network AI Agent Sweep:** Scans active `/24` LAN neighbors + local host + saved Favorites across 10 AI ports (`11434`, `1234`, `9931`, `8080`, `8000`, `5000`, `5001`, `3000`, `8188`, `7860`) in parallel and fingerprints `/api/ps`, `/api/tags`, `/v1/models`, `/system_stats`, and `/sdapi/v1/options` to report loaded models on the network.
  - Added port `5001` (KoboldCPP) and expanded AI runtime process tracking (`antigravity`, `language_server`, `claude`, `chatgpt`, `kobold`, `cursor`).

### Performance Optimizations
- **Bulk CIM Adapter Queries (`[1]`, `[4]`, `:CREATE_SNAPSHOT`):** Replaced N+1 per-adapter `Get-NetIPAddress`/`Get-NetRoute`/`Get-DnsClientServerAddress` loops with bulk queries filtered in memory (~45x faster).
- **Projected Hardware WMI Queries (`[2]`):** Added `-Property` projections to all `Get-CimInstance` calls (eliminating `Win32_Processor`'s ~1.4s `LoadPercentage` stall).
- **Targeted Firewall Queries (`[B]`):** Replaced unfiltered `Get-NetFirewallRule | Where-Object` scans with server-side `-Name` / `-DisplayName` filters (~11x faster) and cached `Get-Process` lookups.
- **Parallel Async Scans (`[7]` & `[B]`):** Parallelized `[7]` AI port discovery into a single 350ms batch and added early-exit batch completion polling in `[B]` Port Sweeper.
- **Lighter Batch Helpers:** Shared `%TEMP%\novanet_sleep.vbs`, faster `:DOT_ANIM` tick (`65ms` → `40ms`), and in-process `:PRINT_ERR` & `:VALIDATE_PORT` subroutines (eliminating `cmd /v:off` subprocess spawns).

### Bug Fixes & UI Polish
- **`[9]` Active GPU Detection Fix:** Fixed stale Windows display-class registry ghost keys (e.g., previously installed GPUs at `0000`) by cross-checking live `Win32_VideoController` `PNPDeviceID` against `CurrentControlSet` registry entries, safely decoding `qwMemorySize` as both `int64` and `byte[]`, and tuning the shared-RAM spillover alert threshold.
- **Batch Delayed Expansion & Metachar Safety:** Wrapped all 30 generated `.ps1` blocks in `setlocal DisableDelayedExpansion` / `endlocal` (preventing `!` stripping), fixed an unescaped `|` in `[7]`'s Ollama `$ctxTag`, ensured `network_state.json` always serializes as an array, and disposed `Ping`/`WebClient` instances in `finally` blocks.
- **UI, Window & Color Consistency:** Removed forced fullscreen maximization at startup, aligned the **NovaNET** ASCII banner to exact 76-column symmetry with the title headers, standardized all submenu option keys (`C_SUBHDR` + `C_PURPLE`), return/pause prompts (`C_PINK`), `[5]` Speed Test result colors, `[C]` Restore Point columns, and polished main menu labels (`[2]`, `[3]`, `[6]`, `[8]`, `[A]`).

---

## v2.3.0 (Stable)
- **Pushed / Released:** `2026-12-09T18:52:23Z` (UTC)
- **Asset:** `NovaNET_stable - 2.3.0.bat`

### New Features & Modules
- **`[9]` AMD GPU & VRAM Contention Monitor:** Reads GPU name and true VRAM capacity from Windows display class registry (`qwMemorySize`), samples WDDM `\GPU Adapter Memory` and `\GPU Process Memory` counters (filtering invalid WDDM overflow values), alerts on shared system RAM spillover, and lists top VRAM-consuming processes in `1.5s` Live or Snapshot mode.
- **`[A]` Local AI Socket & Process Watchdog:** Audits listening AI ports and LAN bind scope (`0.0.0.0` vs `127.0.0.1`), tracks `ESTABLISHED` / `CLOSE_WAIT` (leaked socket) / `TIME_WAIT` counts, and lists active AI runtime processes (`python`, `ollama`, `llama`, `comfy`, `halo`, `uvicorn`, `node`).
- **`[D]` Raw IPv4 Packet Sniffer & Header Inspector (Advanced, Zero-Npcap):** Binds a promiscuous raw IPv4 socket (`SIO_RCVALL`) with protocol (`ALL`, `TCP`, `UDP`, `ICMP`) and IP/port filters, live TCP flag (`SYN`, `ACK`, `FIN`, `RST`, `PSH`, `URG`) and ICMP decoding, `[P]` pause, `[C]` clear, and `[S]` export to `Sniff_*.txt`.
- **`[B]` Interactive Port Listener (in Firewall Console):** Binds local `0.0.0.0` TCP or UDP sockets, optionally creates and cleans up temporary inbound Windows Firewall rules (`NovaNET_Temp_Listen_*`), and logs incoming connections with ASCII payloads.

### Improvements & Rebranding
- **`[7]` Local AI Probe Upgrades:** Added ComfyUI (`/system_stats`, `/queue`), Forge/A1111 (`/sdapi/v1/progress`, `/sdapi/v1/options`), Ollama `/api/ps` GPU/CPU split reporting, `tok/s` throughput calculation, and `127.0.0.1` LAN bind warnings.
- **`[6]` Live Monitor:** Added percentage progress initialization and custom latency color thresholds (`<50ms` green, `50–74ms` yellow, `75–99ms` orange, `100ms+` red).
- **UI & Startup:** Added Win32 `ShowWindow` console auto-maximization (avoiding `mode con:` buffer locks), reusable percentage progress bar (`:DOT_ANIM`), and rebranded to **NovaNET** with the new ASCII banner and **SuperNova** credits.
- **Menu Layout:** Shifted Advanced Firewall Console from `[9]` to `[B]` and Restore Points from `[A]` to `[C]`.

---

## v2.1.0 (Stable)
- **Pushed / Released:** `2026-12-09T18:52:20Z` (UTC)
- **Asset:** `NovaNET_stable - 2.1.0.bat`

### Initial Public Stable Baseline
- **Architecture:** Zero-dependency Windows Batch + PowerShell toolbox for Windows 10/11 with automatic UAC elevation and ANSI TrueColor UI.
- **`[1]` Show IP/MAC Info:** Non-loopback adapter summary (MAC, IPv4/prefix, gateway, DNS) plus `[M]` full `ipconfig /all`.
- **`[2]` Computer Specifications:** OS, CPU, RAM, active physical GPU + 64-bit registry VRAM, ACPI thermal sensors, and ASCII storage usage bars.
- **`[3]` ARP Scanning Module:** Parses `arp -a` with async reverse-DNS hostname lookups.
- **`[4]` Network Troubleshooter & Diagnostic:** Audits adapter states, APIPA (`169.254.x.x`), missing gateways, and `dns.google` resolution; includes `[F]` DNS Flush, `[R]` DHCP Renew, and `[A]` Full Network Refresh (with auto-snapshot).
- **`[5]` Network Bandwidth Test:** Adapter selection, temporary `/32` host route pinning, 4x ICMP latency checks to `8.8.8.8`, and Cloudflare HTTP download/upload throughput test.
- **`[6]` Live Latency & Throughput Monitor:** Real-time 24-column dual ASCII bar graph for ICMP/TCP latency and live NIC Mbps.
- **`[7]` Local AI API Latency & TTFT Probe:** Scans common LLM ports (`11434`, `1234`, `9931`, `8080`, `8000`, `5000`, `3000`) and measures TTFT.
- **`[8]` LAN Link Speed & Peer-to-Peer Throughput Test:** Displays negotiated NIC link speeds and includes a built-in TCP port `52010` 64 MB sender/receiver benchmark plus 20-packet jitter burst.
- **`[9]` Firewall & Port Console (Advanced):** Active socket viewer, 64-thread async TCP port sweeper, and inbound `netsh advfirewall` open/close/delete rule management.
- **`[A]` Restore Points & Rollback System (Advanced):** Saves/restores timestamped `NovaNET_Backups` snapshots (`firewall.wfw`, `network_state.json`, `ipconfig_report.txt`) and Windows OS System Restore checkpoints.
