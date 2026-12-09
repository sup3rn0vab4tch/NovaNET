# NovaNET Changelog & Patch Notes

All notable changes for each stable release of **NovaNET - Network & Diagnostic Tool** (developed by **SuperNova**).

---

## v2.3.0 (Latest Stable)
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
