# NovaNET - Network & Diagnostic Tool

Zero-dependency Windows 10/11 network configuration, diagnostics, local AI endpoint probing, and hardware/VRAM monitoring toolbox written in Windows Batch & PowerShell.

Developed by **SuperNova**

## Releases & Patch Notes
Download the latest stable `.bat` release from the **[Releases](../../releases)** page, or view full version history and timestamps in **[CHANGELOG.md](CHANGELOG.md)**:
- **v2.4.1 (Latest Stable):** Replaces passive ARP with the Active `/24` Network Devices Sweeper (OUI lookup + Wake-on-LAN), adds persistent Favorites across target prompts, upgrades `[A]` into a Cloud + LAN AI Agent Watchdog, fixes stale GPU registry detection, standardizes submenu colors, and delivers major WMI/CIM/firewall speedups.
- **v2.3.0 (Stable):** Adds Local AI API/TTFT/Tok/s probe, LAN peer throughput & jitter tester, AMD GPU VRAM contention monitor, AI socket watchdog, and raw IPv4 packet sniffer (`SIO_RCVALL`).
- **v2.1.0 (Stable):** Core IP/MAC, hardware specs, ARP scanner, network troubleshooter, bandwidth test, live latency monitor, firewall console, and restore point rollback.

## Requirements
- Windows 10 / 11 (Administrator privileges — auto-elevates via UAC)
- No Python, Npcap/WinPcap, or external binaries required
