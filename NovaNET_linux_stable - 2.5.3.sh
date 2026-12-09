#!/usr/bin/env bash
# Welcome to NovaNET (Linux Edition), a cross-platform port of NovaNET
# This tool was coded by SuperNova - with the help of Gemini for colouring and debugging
# Feel free to edit and explore all the code, and make changes - always include credits to SuperNova ofc

set -u
export LC_ALL=C.UTF-8 2>/dev/null || true

VERSION="V2.5.3 LINUX STABLE"
if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
  REAL_HOME="$(getent passwd "$SUDO_USER" 2>/dev/null | cut -d: -f6 || true)"
  REAL_HOME="${REAL_HOME:-$HOME}"
else
  REAL_HOME="$HOME"
fi
BACKUP_DIR="${REAL_HOME}/NovaNET_Backups"
FAV_FILE="${BACKUP_DIR}/favorites.txt"
SWEEP_CACHE="/tmp/novanet_lan_hosts.txt"
mkdir -p "$BACKUP_DIR" 2>/dev/null || true

ADV_UNLOCKED=0

# ANSI TrueColor Palette (Identical to Windows NovaNET)
ESC=$'\033'
C_PINK="${ESC}[38;2;255;20;147m"
C_HEADER="${ESC}[38;2;255;115;205m"
C_SUBHDR="${ESC}[38;2;215;145;255m"
C_PURPLE="${ESC}[38;2;170;80;245m"
C_RED_DARK="${ESC}[38;2;185;25;45m"
C_INPUT="${C_RED_DARK}"
C_RED_BRIGHT="${ESC}[38;2;255;65;85m"
C_GREEN="${ESC}[38;2;75;235;130m"
C_YELLOW="${ESC}[38;2;255;215;70m"
C_ORANGE="${ESC}[38;2;255;145;45m"
C_CYAN="${ESC}[38;2;85;225;255m"
C_DARK_GREY="${ESC}[38;2;110;110;110m"
C_RESET="${ESC}[0m"

# Set terminal title
printf '\033]0;NovaNET %s\007' "$VERSION"

# ============================================================================
# CORE UI, PROGRESS & VALIDATION HELPERS
# ============================================================================
print_err() {
  printf '%s[!] %s%s\n' "$C_RED_BRIGHT" "$1" "$C_RESET"
}

pause_any() {
  local msg="${1:-Press any key to return to Main Menu...}"
  printf '\n%s%s%s' "$C_PINK" "$msg" "$C_RESET"
  read -rsn1 _
  printf '\n'
}

dot_anim() {
  local msg="$1"
  local cycles="${2:-2}"
  local mode="${3:-done}"
  local steps=$((cycles * 5))
  local max_pct=100
  [[ "$mode" == "no_done" ]] && max_pct=90
  for ((i=0; i<=steps; i++)); do
    local pct=$(( (i * max_pct) / steps ))
    local col="$C_RED_BRIGHT"
    (( pct >= 34 )) && col="$C_ORANGE"
    (( pct >= 91 )) && col="$C_GREEN"
    printf '\r\033[2K%s%s %s[%d%%]%s' "$C_PURPLE" "$msg" "$col" "$pct" "$C_RESET"
    sleep 0.035
  done
  if [[ "$mode" != "no_done" ]]; then
    printf '\r\033[2K%s%s %s[100%%]%s\n\n' "$C_PURPLE" "$msg" "$C_GREEN" "$C_RESET"
  fi
}

dot_anim_finish() {
  printf '\r\033[2K%s%s %s[100%%]%s\n\n' "$C_PURPLE" "$1" "$C_GREEN" "$C_RESET"
}

dot_anim_fail() {
  printf '\r\033[2K%s%s %s[FAILED]%s\n\n' "$C_PURPLE" "$1" "$C_RED_BRIGHT" "$C_RESET"
}

validate_port() {
  local raw="$1"
  [[ "$raw" =~ ^[0-9]{1,5}$ ]] || return 1
  local num=$((10#$raw))
  (( num >= 1 && num <= 65535 )) || return 1
  printf '%d' "$num"
  return 0
}

need_root_hint() {
  if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    printf '%s[i] Tip: Re-run with "sudo bash %s" for full root privileges (raw sniffing, firewall, DHCP renew).%s\n' "$C_ORANGE" "$0" "$C_RESET"
    return 1
  fi
  return 0
}

# ============================================================================
# PERSISTENT FAVORITES & TARGET SELECTOR (SAME FORMAT AS WINDOWS NOVANET)
# Format: TARGET|LABEL|MAC|PIN
# ============================================================================
fav_upsert() {
  local tgt="${1//|/}"
  local lbl="${2:-Recent}"; lbl="${lbl//|/}"
  local mac="${3:--}"; mac="${mac//|/}"
  local pin="${4:-0}"
  [[ -z "$tgt" ]] && return 1
  mkdir -p "$BACKUP_DIR" 2>/dev/null || true
  touch "$FAV_FILE"

  if [[ "$pin" == "0" ]] && grep -iq "^${tgt}|" "$FAV_FILE" 2>/dev/null; then
    return 0
  fi

  local tmp="${FAV_FILE}.tmp"
  : > "$tmp"
  [[ "$pin" == "1" ]] && printf '%s|%s|%s|1\n' "$tgt" "$lbl" "$mac" >> "$tmp"

  local rec_cnt=0
  while IFS='|' read -r f_ip f_lb f_mc f_pn; do
    [[ -z "$f_ip" ]] && continue
    [[ "${f_ip,,}" == "${tgt,,}" ]] && continue
    if [[ "$f_pn" == "1" ]]; then
      printf '%s|%s|%s|1\n' "$f_ip" "$f_lb" "$f_mc" >> "$tmp"
    else
      if (( rec_cnt < 7 )); then
        ((rec_cnt++))
        printf '%s|%s|%s|0\n' "$f_ip" "$f_lb" "$f_mc" >> "$tmp"
      fi
    fi
  done < "$FAV_FILE"

  [[ "$pin" == "0" ]] && printf '%s|%s|%s|0\n' "$tgt" "$lbl" "$mac" >> "$tmp"
  mv -f "$tmp" "$FAV_FILE"
}

fav_manager() {
  while true; do
    printf '\n%s=== NovaNET FAVORITES MANAGER ===%s\n' "$C_HEADER" "$C_RESET"
    printf '%sVault: %s%s\n\n' "$C_DARK_GREY" "$FAV_FILE" "$C_RESET"
    local -a f_ips=() f_lbs=() f_mcs=() f_pns=()
    local cnt=0
    if [[ -f "$FAV_FILE" ]]; then
      while IFS='|' read -r ip lb mc pn; do
        [[ -z "$ip" ]] && continue
        ((cnt++))
        f_ips+=("$ip"); f_lbs+=("$lb"); f_mcs+=("$mc"); f_pns+=("$pn")
        local tag="Recent" col="$C_DARK_GREY"
        [[ "$pn" == "1" ]] && tag="PINNED" && col="$C_YELLOW"
        printf '  %s[%d] %s%-18s %s%-18s %sMAC:%-17s %s[%s]%s\n' \
          "$C_SUBHDR" "$cnt" "$C_CYAN" "$ip" "$C_PURPLE" "$lb" "$C_DARK_GREY" "$mc" "$col" "$tag" "$C_RESET"
      done < "$FAV_FILE"
    fi
    (( cnt == 0 )) && printf '%s  No saved favorites or recents yet.%s\n' "$C_PURPLE" "$C_RESET"
    printf '\n%s[A] %sAdd & Pin New Target   %s[P] %sEdit/Rename #   %s[D] %sDelete #   %s[C] %sClear Recents   %s[B] Back%s\n\n' \
      "$C_SUBHDR" "$C_PURPLE" "$C_SUBHDR" "$C_PURPLE" "$C_SUBHDR" "$C_PURPLE" "$C_SUBHDR" "$C_PURPLE" "$C_PINK" "$C_RESET"
    printf '%sPress [A/P/D/C/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 key; printf '\n'
    case "${key^^}" in
      B) return 0 ;;
      A)
        printf '%sEnter IP or hostname to pin (or B to cancel): %s' "$C_INPUT" "$C_RESET"
        read -r fa_ip
        [[ "${fa_ip^^}" == "B" || -z "$fa_ip" ]] && continue
        [[ "$fa_ip" =~ [[:space:]] ]] && { print_err "Target cannot contain spaces."; continue; }
        printf '%sEnter friendly label (e.g. AX-01 Desktop, HALO Rig): %s' "$C_INPUT" "$C_RESET"
        read -r fa_lb; [[ -z "$fa_lb" ]] && fa_lb="Pinned Host"
        printf '%sOptional MAC for WoL (AA-BB-CC-DD-EE-FF, Enter to skip): %s' "$C_INPUT" "$C_RESET"
        read -r fa_mc; [[ -z "$fa_mc" ]] && fa_mc="-"
        fav_upsert "$fa_ip" "$fa_lb" "$fa_mc" "1"
        printf '%s[:D] Pinned %s (%s) to Favorites.%s\n' "$C_GREEN" "$fa_ip" "$fa_lb" "$C_RESET"
        ;;
      P)
        (( cnt == 0 )) && continue
        printf '%sEnter # to edit/rename (1-%d, or B to cancel): %s' "$C_INPUT" "$cnt" "$C_RESET"
        read -r fp_id
        [[ "${fp_id^^}" == "B" ]] && continue
        if ! [[ "$fp_id" =~ ^[0-9]+$ ]] || (( fp_id < 1 || fp_id > cnt )); then
          print_err "Invalid entry number."; continue
        fi
        local idx=$((fp_id - 1))
        local old_ip="${f_ips[$idx]}" old_lb="${f_lbs[$idx]}" old_mc="${f_mcs[$idx]}"
        printf '%sNew friendly name/hostname for %s (Enter to keep "%s", B=Cancel): %s' "$C_INPUT" "$old_ip" "$old_lb" "$C_RESET"
        read -r new_lb
        [[ "${new_lb^^}" == "B" ]] && continue
        [[ -z "$new_lb" ]] && new_lb="$old_lb"
        printf '%sNew IP/target (Enter to keep "%s", B=Cancel): %s' "$C_INPUT" "$old_ip" "$C_RESET"
        read -r new_ip
        [[ "${new_ip^^}" == "B" ]] && continue
        [[ -z "$new_ip" ]] && new_ip="$old_ip"
        [[ "$new_ip" =~ [[:space:]] ]] && { print_err "Target cannot contain spaces."; continue; }
        if [[ "${new_ip,,}" != "${old_ip,,}" ]]; then
          grep -iv "^${old_ip}|" "$FAV_FILE" > "${FAV_FILE}.tmp" 2>/dev/null || true
          mv -f "${FAV_FILE}.tmp" "$FAV_FILE"
        fi
        fav_upsert "$new_ip" "$new_lb" "$old_mc" "1"
        printf '%s[:D] Updated Favorite: %s (%s).%s\n' "$C_GREEN" "$new_ip" "$new_lb" "$C_RESET"
        ;;
      D)
        (( cnt == 0 )) && continue
        printf '%sEnter # to delete (1-%d, or B to cancel): %s' "$C_INPUT" "$cnt" "$C_RESET"
        read -r fd_id
        [[ "${fd_id^^}" == "B" ]] && continue
        if ! [[ "$fd_id" =~ ^[0-9]+$ ]] || (( fd_id < 1 || fd_id > cnt )); then
          print_err "Invalid entry number."; continue
        fi
        local del_ip="${f_ips[$((fd_id - 1))]}"
        grep -iv "^${del_ip}|" "$FAV_FILE" > "${FAV_FILE}.tmp" 2>/dev/null || true
        mv -f "${FAV_FILE}.tmp" "$FAV_FILE"
        printf '%s[:D] Removed %s from Favorites.%s\n' "$C_GREEN" "$del_ip" "$C_RESET"
        ;;
      C)
        if [[ -f "$FAV_FILE" ]]; then
          awk -F'|' '$4 == "1"' "$FAV_FILE" > "${FAV_FILE}.tmp" 2>/dev/null || true
          mv -f "${FAV_FILE}.tmp" "$FAV_FILE"
        fi
        printf '%s[:D] Cleared unpinned recent targets.%s\n' "$C_GREEN" "$C_RESET"
        ;;
    esac
  done
}

# Sets global PT_RESULT; returns 0 on selection, 1 on cancel (B)
prompt_target() {
  local title="$1"
  local def="${2:-}"
  PT_RESULT=""
  while true; do
    local -a p_ips=() p_lbs=() p_pns=()
    local cnt=0
    if [[ -f "$FAV_FILE" ]]; then
      while IFS='|' read -r ip lb mc pn; do
        [[ -z "$ip" || "$pn" != "1" ]] && continue
        (( cnt >= 15 )) && break
        ((cnt++)); p_ips+=("$ip"); p_lbs+=("$lb"); p_pns+=("1")
      done < "$FAV_FILE"
      while IFS='|' read -r ip lb mc pn; do
        [[ -z "$ip" || "$pn" == "1" ]] && continue
        (( cnt >= 15 )) && break
        ((cnt++)); p_ips+=("$ip"); p_lbs+=("$lb"); p_pns+=("0")
      done < "$FAV_FILE"
    fi
    if (( cnt > 0 )); then
      printf '%s--- Saved Favorites & Recent Targets ---%s\n\n' "$C_SUBHDR" "$C_RESET"
      for ((i=0; i<cnt; i++)); do
        local lb="${p_lbs[$i]}"; [[ "$lb" == "-" ]] && lb="Recent"
        if [[ "${p_pns[$i]}" == "1" ]]; then
          printf '  %s[%d] %s%-20s %s%s %s[PIN]%s\n' "$C_SUBHDR" "$((i+1))" "$C_CYAN" "${p_ips[$i]}" "$C_PURPLE" "$lb" "$C_YELLOW" "$C_RESET"
        else
          printf '  %s[%d] %s%-20s %s(%s)%s\n' "$C_SUBHDR" "$((i+1))" "$C_PURPLE" "${p_ips[$i]}" "$C_DARK_GREY" "$lb" "$C_RESET"
        fi
      done
      printf '\n'
    else
      printf '%s[i] No saved targets yet - entered IPs/hosts are auto-remembered in Favorites.%s\n\n' "$C_DARK_GREY" "$C_RESET"
    fi

    if [[ -n "$def" ]]; then
      printf '%s%s (1-%d, custom IP/host, [M] Manage, Enter=%s, B=Cancel): %s' "$C_INPUT" "$title" "$cnt" "$def" "$C_RESET"
    else
      printf '%s%s (1-%d, custom IP/host, [M] Manage, B=Cancel): %s' "$C_INPUT" "$title" "$cnt" "$C_RESET"
    fi
    read -r pt_in
    pt_in="${pt_in//\"/}"
    [[ "${pt_in^^}" == "B" ]] && return 1
    if [[ "${pt_in^^}" == "M" ]]; then fav_manager; printf '\n'; continue; fi
    if [[ -z "$pt_in" ]]; then
      if [[ -n "$def" ]]; then PT_RESULT="$def"; return 0; fi
      print_err "Target cannot be empty."
      continue
    fi
    if [[ "$pt_in" =~ ^[0-9]+$ ]] && (( cnt > 0 && pt_in >= 1 && pt_in <= cnt )); then
      PT_RESULT="${p_ips[$((pt_in-1))]}"
      printf '%s[i] Selected Favorite: %s%s %s(%s)%s\n' "$C_GREEN" "$C_CYAN" "$PT_RESULT" "$C_PURPLE" "${p_lbs[$((pt_in-1))]}" "$C_RESET"
      return 0
    fi
    if [[ "$pt_in" =~ [[:space:]|] ]]; then
      print_err "Target cannot contain spaces or pipe characters."
      continue
    fi
    fav_upsert "$pt_in" "Recent" "-" "0"
    PT_RESULT="$pt_in"
    return 0
  done
}

# ============================================================================
# [1] SHOW IP/MAC INFO
# ============================================================================
mod_ip_info() {
  clear
  printf '%s=== [1] NETWORK ADAPTER ADDRESS VIEW (LINUX) ===%s\n\n' "$C_HEADER" "$C_RESET"
  dot_anim "Reading Linux network interfaces" 1
  printf '%s--- Interfaces on %s ---%s\n\n' "$C_SUBHDR" "$(hostname)" "$C_RESET"

  local dns_list
  dns_list=$(awk '/^nameserver/{print $2}' /etc/resolv.conf 2>/dev/null | paste -sd', ' -)
  [[ -z "$dns_list" ]] && dns_list="None"

  for dev_path in /sys/class/net/*; do
    local dev; dev=$(basename "$dev_path")
    [[ "$dev" == "lo" ]] && continue
    local state mac ipv4 gw wifi_info=""
    state=$(cat "$dev_path/operstate" 2>/dev/null || echo "unknown")
    mac=$(tr '[:lower:]' '[:upper:]' < "$dev_path/address" 2>/dev/null || echo "N/A")
    ipv4=$(ip -4 -o addr show dev "$dev" 2>/dev/null | awk '{print $4}' | paste -sd', ' -)
    [[ -z "$ipv4" ]] && ipv4="None"
    gw=$(ip -4 route show default dev "$dev" 2>/dev/null | awk '{print $3; exit}')
    [[ -z "$gw" ]] && gw="None"
    if command -v iw >/dev/null 2>&1 && [[ -d "$dev_path/wireless" ]]; then
      local ssid; ssid=$(iw dev "$dev" link 2>/dev/null | awk -F'SSID: ' '/SSID:/{print $2}')
      local psave; psave=$(iw dev "$dev" get power_save 2>/dev/null | awk '{print $3}')
      [[ -n "$ssid" ]] && wifi_info="   SSID: ${ssid} (PowerSave: ${psave:-?})"
    fi
    local st_col="$C_ORANGE"; [[ "$state" == "up" ]] && st_col="$C_GREEN"
    printf '%s[%s] %s(%s)%s  MAC: %s%s\n' "$C_SUBHDR" "$dev" "$st_col" "$state" "$C_PURPLE" "$mac" "$C_RESET"
    printf '%s   IPv4: %s%s%s   Gateway: %s   DNS: %s%s%s\n\n' \
      "$C_PURPLE" "$C_CYAN" "$ipv4" "$C_PURPLE" "$gw" "$dns_list" "$wifi_info" "$C_RESET"
  done

  printf '%s--- Options ---%s\n\n' "$C_SUBHDR" "$C_RESET"
  printf '%s[M] %sMore Info (Full ip addr + ip route)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[B] Back to main menu%s\n\n' "$C_PINK" "$C_RESET"
  printf '%sPress [M] or [B]: %s' "$C_INPUT" "$C_RESET"
  read -rsn1 k; printf '\n'
  if [[ "${k^^}" == "M" ]]; then
    clear
    printf '%s=== [1] FULL IP & ROUTING CONFIGURATION ===%s\n\n' "$C_HEADER" "$C_RESET"
    printf '%s' "$C_PURPLE"
    ip addr show
    printf '\n--- Routing Table ---\n'
    ip route show
    printf '%s' "$C_RESET"
    pause_any
  fi
}

# ============================================================================
# [2] SHOW COMPUTER SPECIFICATIONS
# ============================================================================
mod_comp_specs() {
  clear
  printf '%s=== [2] COMPUTER SPECIFICATIONS & STORAGE (LINUX) ===%s\n\n' "$C_HEADER" "$C_RESET"
  dot_anim "Querying CPU, RAM, GPU, thermals, and mounts" 1

  local distro cpu ram_gb gpu board
  distro=$(awk -F= '/^PRETTY_NAME=/{gsub(/"/,"",$2); print $2}' /etc/os-release 2>/dev/null || uname -o)
  cpu=$(awk -F': ' '/^model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null || lscpu | awk -F': +' '/Model name/{print $2; exit}')
  ram_gb=$(awk '/^MemTotal:/{printf "%.2f GB", $2/1048576}' /proc/meminfo 2>/dev/null || echo "Unknown")
  board=$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo "Unknown")
  gpu=$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n 1 | sed 's/^[^:]*:[^:]*: //')
  [[ -z "$gpu" ]] && gpu="Unknown GPU"

  printf '%s--- Hardware Overview ---%s\n\n' "$C_SUBHDR" "$C_RESET"
  printf '%sHostname    : %s%s%s\n' "$C_SUBHDR" "$C_PURPLE" "$(hostname)" "$C_RESET"
  printf '%sSystem/Board: %s%s%s\n' "$C_SUBHDR" "$C_PURPLE" "$board" "$C_RESET"
  printf '%sCPU         : %s%s%s\n' "$C_SUBHDR" "$C_PURPLE" "$cpu" "$C_RESET"
  printf '%sRAM         : %s%s%s\n' "$C_SUBHDR" "$C_PURPLE" "$ram_gb" "$C_RESET"
  printf '%sGPU         : %s%s%s\n' "$C_SUBHDR" "$C_PURPLE" "$gpu" "$C_RESET"
  printf '%sOS / Kernel : %s%s (%s)%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$distro" "$(uname -r)" "$C_RESET"

  printf '%s--- Thermal Sensors (/sys/class/thermal) ---%s\n\n' "$C_SUBHDR" "$C_RESET"
  local found_t=0
  for tz in /sys/class/thermal/thermal_zone*; do
    [[ -r "$tz/temp" ]] || continue
    local ttype tval
    ttype=$(cat "$tz/type" 2>/dev/null || basename "$tz")
    tval=$(cat "$tz/temp" 2>/dev/null || echo 0)
    if (( tval > 1000 )); then
      awk -v s="$C_SUBHDR" -v p="$C_PURPLE" -v r="$C_RESET" -v n="$ttype" -v t="$tval" \
        'BEGIN{printf "%s%-20s : %s%.1f C%s\n", s, n, p, t/1000.0, r}'
      found_t=1
    fi
  done
  (( found_t == 0 )) && printf '%sNo thermal zones exposed.%s\n' "$C_PURPLE" "$C_RESET"

  printf '\n%s--- Storage Mounts & Available Space ---%s\n\n' "$C_SUBHDR" "$C_RESET"
  df -B1 -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | awk -v s="$C_SUBHDR" -v p="$C_PURPLE" -v r="$C_RESET" '
    NR>1 && $2>0 {
      free=$4/$2; filled=int(free*20+0.5); used=20-filled;
      bar=""; for(i=0;i<used;i++) bar=bar "#"; for(i=0;i<filled;i++) bar=bar "-";
      printf "%s%-14s : %s[%s] %.1f GB / %.1f GB free (%d%%)%s\n", s, $6, p, bar, $4/1073741824, $2/1073741824, int(free*100+0.5), r
    }'
  pause_any
}

# ============================================================================
# [3] NETWORK DEVICES SWEEPER, VISUAL ASCII MAP, DEEP FINGERPRINT & WoL
# ============================================================================
run_kali_sweep() {
  local custom_base="${1:-}"
  clear
  printf '%s=== [3] NETWORK DEVICES SWEEPER (OUI, VISUAL MAP, DEEP SCAN & WoL) ===%s\n\n' "$C_HEADER" "$C_RESET"
  NOVANET_SUBNET_BASE="$custom_base" NOVANET_SWEEP_CACHE="$SWEEP_CACHE" NOVANET_FAV_FILE="$FAV_FILE" \
  C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_YEL="$C_YELLOW" C_ORG="$C_ORANGE" C_RED="$C_RED_BRIGHT" C_GRY="$C_DARK_GREY" C_RST="$C_RESET" \
  python3 - <<'PY'
import os, re, socket, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

cSub, cPur, cCyn, cGrn = os.environ['C_SUB'], os.environ['C_PUR'], os.environ['C_CYN'], os.environ['C_GRN']
cYel, cOrg, cRed, cGry, cRst = os.environ['C_YEL'], os.environ['C_ORG'], os.environ['C_RED'], os.environ['C_GRY'], os.environ['C_RST']
custom_base = os.environ.get('NOVANET_SUBNET_BASE', '').strip()
cache_file  = os.environ['NOVANET_SWEEP_CACHE']
fav_file    = os.environ.get('NOVANET_FAV_FILE', '')

fav_labels = {}
if fav_file and os.path.isfile(fav_file):
    for ln in open(fav_file, encoding='utf-8', errors='ignore'):
        p = ln.strip().split('|')
        if len(p) >= 2 and p[0] and p[1] not in ('', '-', 'Recent'):
            fav_labels[p[0]] = p[1]

def get_default_iface():
    out = subprocess.check_output(['ip', '-4', 'route', 'show', 'default'], text=True, stderr=subprocess.DEVNULL)
    m = re.search(r'default via (\S+) dev (\S+)', out)
    if not m: return '', '', '', ''
    gw, dev = m.group(1), m.group(2)
    aout = subprocess.check_output(['ip', '-4', '-o', 'addr', 'show', 'dev', dev], text=True, stderr=subprocess.DEVNULL)
    im = re.search(r'inet (\d+\.\d+\.\d+\.\d+)/', aout)
    lip = im.group(1) if im else ''
    try: lmac = open(f'/sys/class/net/{dev}/address').read().strip().upper().replace(':', '-')
    except Exception: lmac = 'LOCAL-NIC'
    return dev, lip, lmac, gw

dev, local_ip, local_mac, gw_ip = get_default_iface()
base = ''
m = re.match(r'^(\d{1,3}\.\d{1,3}\.\d{1,3})', custom_base) if custom_base else re.match(r'^(\d+\.\d+\.\d+)\.\d+$', local_ip)
if m: base = m.group(1)
if not base:
    print(f"{cRed}[!] Could not detect active IPv4 /24 subnet.{cRst}")
    sys.exit(1)

t0 = time.time()
sys.stdout.write(f"\r\033[2K{cPur}Sweeping {base}.0/24 on {dev or 'iface'} {cOrg}[35%]{cRst}")
sys.stdout.flush()

def ping_one(ip):
    try:
        r = subprocess.run(['ping', '-c', '1', '-W', '1', ip], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=1.3)
        if r.returncode == 0:
            tm = re.search(r'time=([\d.]+)', r.stdout)
            return ip, int(round(float(tm.group(1)))) if tm else 1
    except Exception:
        pass
    return ip, -1

rtt_map = {}
ips_254 = [f"{base}.{i}" for i in range(1, 255)]
with ThreadPoolExecutor(max_workers=96) as ex:
    for ip, ms in ex.map(ping_one, ips_254):
        if ms >= 0: rtt_map[ip] = ms

sys.stdout.write(f"\r\033[2K{cPur}Harvesting kernel neighbor table & resolving hostnames {cOrg}[85%]{cRst}")
sys.stdout.flush()

oui = {
  '00-1A-92':'ASUS','04-D4-C4':'ASUS','10-7B-44':'ASUS','38-D5-47':'ASUS','70-8B-CD':'ASUS','B0-6E-BF':'ASUS','F0-2F-74':'ASUS',
  '70-85-C2':'ASRock','A8-A1-59':'ASRock','BC-5F-F4':'ASRock','18-C0-4D':'Gigabyte','74-D4-35':'Gigabyte','B4-2E-99':'Gigabyte',
  'D8-BB-C1':'MSI','2C-F0-5D':'MSI','4C-CC-6A':'MSI','00-1B-21':'Intel','34-13-E8':'Intel','48-51-B7':'Intel','80-86-F2':'Intel',
  '00-E0-4C':'Realtek','00-0C-29':'VMware','00-50-56':'VMware','00-15-5D':'Hyper-V','08-00-27':'VirtualBox','52-54-00':'QEMU/KVM',
  '10-E7-C6':'HP Inc.','3C-D9-2B':'HP Inc.','94-57-A5':'HP Inc.','F4-39-09':'HP Inc.','8C-EC-4B':'Dell','D4-BE-D9':'Dell',
  'B8-27-EB':'Raspberry Pi','DC-A6-32':'Raspberry Pi','E4-5F-01':'Raspberry Pi','28-CD-C1':'Raspberry Pi','D8-3A-DD':'Raspberry Pi',
  '00-03-93':'Apple','A4-83-E7':'Apple','F0-18-98':'Apple','00-11-32':'Synology','24-5E-BE':'QNAP','24-A4-3C':'Ubiquiti',
  '14-CC-20':'TP-Link','50-C7-BF':'TP-Link','C0-25-E9':'TP-Link','00-1F-33':'Netgear','00-0C-42':'MikroTik','24-0A-C4':'Espressif',
  '00-04-4B':'NVIDIA','48-B0-2D':'NVIDIA','B8-59-9F':'Mellanox','00-25-90':'Supermicro','3C-28-6D':'Google','00-12-FB':'Samsung'
}
def get_vendor(mac):
    if not mac or len(mac) < 8: return 'Unknown'
    p = mac[:8].upper()
    if p in oui: return oui[p]
    try:
        if int(mac[:2], 16) & 2: return 'Private (Random)'
    except Exception: pass
    return 'Unknown'

hosts = {}
if local_ip.startswith(base + '.'):
    hosts[local_ip] = {'ip': local_ip, 'mac': local_mac, 'rtt': 0, 'tag': 'THIS PC'}

try:
    nout = subprocess.check_output(['ip', '-4', 'neigh', 'show'], text=True, stderr=subprocess.DEVNULL)
    for ln in nout.splitlines():
        m = re.match(r'^(\d+\.\d+\.\d+\.\d+)\s+dev\s+\S+\s+lladdr\s+([0-9a-fA-F:]{17})\s+(\S+)', ln)
        if not m: continue
        ip, mac, st = m.group(1), m.group(2).upper().replace(':', '-'), m.group(3)
        if not ip.startswith(base + '.') or st in ('FAILED', 'INCOMPLETE') or mac == 'FF-FF-FF-FF-FF-FF': continue
        if ip.endswith('.0') or ip.endswith('.255'): continue
        tag = 'GW' if ip == gw_ip else ('THIS PC' if ip == local_ip else '')
        if ip not in hosts:
            hosts[ip] = {'ip': ip, 'mac': mac, 'rtt': rtt_map.get(ip, -1), 'tag': tag}
except Exception:
    pass

for ip, ms in rtt_map.items():
    if ip not in hosts:
        hosts[ip] = {'ip': ip, 'mac': 'N/A (Routed)', 'rtt': ms, 'tag': 'GW' if ip == gw_ip else ''}

def rdns(ip):
    try:
        socket.setdefaulttimeout(0.35)
        return ip, socket.gethostbyaddr(ip)[0]
    except Exception:
        return ip, ''

names = {}
with ThreadPoolExecutor(max_workers=32) as ex:
    for ip, nm in ex.map(rdns, list(hosts.keys())):
        if nm: names[ip] = nm

elapsed = time.time() - t0
sys.stdout.write(f"\r\033[2K{cPur}Sweeping {base}.0/24 on {dev or 'iface'} {cGrn}[100%]{cRst}\n\n")
print(f"{cSub}--- Active Hosts on {cCyn}{base}.0/24{cSub} ({len(hosts)} discovered in {elapsed:.2f}s) ---{cRst}\n")
print(f"{cSub}{'ID':<5} {'IPAddress':<16} {'MAC':<19} {'RTT':<8} {'Vendor':<20} Hostname{cRst}")

sorted_ips = sorted(hosts.keys(), key=lambda x: tuple(int(o) for o in x.split('.')))
cache_lines = []
my_host = socket.gethostname()
for idx, ip in enumerate(sorted_ips, 1):
    h = hosts[ip]
    vnd = get_vendor(h['mac'])
    if ip in fav_labels:
        hname, resolved = fav_labels[ip], True
    elif h['tag'] == 'THIS PC':
        hname, resolved = my_host, True
    elif ip in names:
        hname, resolved = names[ip], True
    else:
        hname, resolved = 'Unknown', False
    disp = f"{hname} [{h['tag']}]" if h['tag'] else hname
    rtt_s = 'ARP' if h['rtt'] < 0 else ('<1 ms' if h['rtt'] == 0 else f"{h['rtt']} ms")
    rtt_c = cYel if h['rtt'] < 0 else (cGrn if h['rtt'] < 50 else cOrg)
    vnd_c = cYel if vnd == 'Private (Random)' else (cGry if vnd == 'Unknown' else cCyn)
    h_c   = cGrn if resolved else cRed
    print(f"{cSub}{('['+str(idx)+']'):<5} {cPur}{ip:<16} {h['mac']:<19} {rtt_c}{rtt_s:<8} {vnd_c}{vnd[:19]:<20} {h_c}{disp}{cRst}")
    clean_lbl = hname if resolved else (h['tag'] or vnd)
    cache_lines.append(f"{idx}|{ip}|{h['mac']}|{clean_lbl}|{base}.255|{rtt_s}|{vnd}|{h['tag'] or '-'}")

open(cache_file, 'w', encoding='utf-8').write('\n'.join(cache_lines) + ('\n' if cache_lines else ''))
PY
}

run_kali_map() {
  if [[ ! -f "$SWEEP_CACHE" ]]; then print_err "No sweep data cached yet."; return; fi
  while true; do
    clear
    printf '%s=== [3] VISUAL ASCII NETWORK TOPOLOGY MAP ===%s\n\n' "$C_HEADER" "$C_RESET"
    NOVANET_SWEEP_CACHE="$SWEEP_CACHE" NOVANET_FAV_FILE="$FAV_FILE" \
    C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_YEL="$C_YELLOW" C_ORG="$C_ORANGE" C_GRY="$C_DARK_GREY" C_RST="$C_RESET" \
    python3 - <<'PY'
import os, re
cSub, cPur, cCyn, cGrn = os.environ['C_SUB'], os.environ['C_PUR'], os.environ['C_CYN'], os.environ['C_GRN']
cYel, cOrg, cGry, cRst = os.environ['C_YEL'], os.environ['C_ORG'], os.environ['C_GRY'], os.environ['C_RST']
favs = {}
ff = os.environ.get('NOVANET_FAV_FILE', '')
if ff and os.path.isfile(ff):
    for ln in open(ff, encoding='utf-8', errors='ignore'):
        p = ln.strip().split('|')
        if len(p) >= 2 and p[0] and p[1] not in ('', '-', 'Recent'): favs[p[0]] = p[1]

nodes = []
for ln in open(os.environ['NOVANET_SWEEP_CACHE'], encoding='utf-8', errors='ignore'):
    p = ln.strip().split('|')
    if len(p) < 5: continue
    nid, ip, mac, lbl = p[0], p[1], p[2], p[3]
    rtt = p[5] if len(p) >= 6 else 'ARP'
    vnd = p[6] if len(p) >= 7 else 'Unknown'
    tag = p[7] if len(p) >= 8 and p[7] != '-' else ''
    if ip in favs: lbl = favs[ip]
    low = f"{lbl} {vnd}".lower()
    kind = 'UNKNOWN'
    if tag == 'GW': kind = 'ROUTER'
    elif tag == 'THIS PC' or re.search(r'desktop|tower|workstation|ax-01|\bpc\b', low): kind = 'PC'
    elif re.search(r'laptop|probook|thinkpad|macbook|notebook|ax-03|hp inc|lenovo|dell|kali', low): kind = 'LAPTOP'
    elif re.search(r'phone|iphone|android|pixel|galaxy|mobile|ax-02|private \(random\)|apple|samsung|google', low): kind = 'PHONE'
    elif re.search(r'halo|rig|server|nas|raspberry|synology|qnap|supermicro|nvidia|mellanox|vmware|hyper-v|qemu|linux', low): kind = 'SERVER'
    elif re.search(r'asus|asrock|gigabyte|msi|intel|realtek', low): kind = 'PC'
    elif lbl not in ('Unknown', 'Private (Random)'): kind = 'PC'
    nodes.append({'id': nid, 'ip': ip, 'lbl': lbl, 'rtt': rtt, 'tag': tag, 'kind': kind})

icons = {
  'ROUTER': ['   │  │   ',' ┌─┴──┴─┐ ',' │ •••• │ ',' └──────┘ '],
  'PC':     ['  ┌────┐  ','  │ °° │  ','  │    │  ','  └────┘  '],
  'LAPTOP': ['  ┌────┐  ','  │    │  ',' ┌┴────┴┐ ',' └──────┘ '],
  'PHONE':  ['  ┌────┐  ','  │ ── │  ','  │    │  ','  └─()─┘  '],
  'SERVER': [' ┌──────┐ ',' │ ══ • │ ',' │ ══ • │ ',' └──────┘ '],
  'UNKNOWN':['   ┌──┐   ','   │ ?│   ','    ──    ','    •     '],
}
kcol = lambda k: cCyn if k in ('ROUTER','SERVER') else (cOrg if k == 'UNKNOWN' else cGrn)
ctr  = lambda s, w: s[:w] if len(s) >= w else s.center(w)

hub = next((n for n in nodes if n['tag'] == 'THIS PC'), None) or next((n for n in nodes if n['tag'] == 'GW'), None) or nodes[0]
peers = [n for n in nodes if n['ip'] != hub['ip']]
cardW, perRow = 21, 4
cols = min(max(len(peers), 1), perRow)
totalW = max(cols * cardW, 42)
hc = kcol(hub['kind'])
for il in icons[hub['kind']]: print(f"{hc}{ctr(il, totalW)}{cRst}")
htag = f"[{hub['id']}] {hub['lbl']} ({hub['tag']})" if hub['tag'] else f"[{hub['id']}] {hub['lbl']}"
print(f"{hc}{ctr(htag, totalW)}{cRst}")
print(f"{cCyn}{ctr(hub['ip'] + '  [' + hub['rtt'] + ']', totalW)}{cRst}")

if peers:
    mid = totalW // 2
    print(f"{cYel}{' '*mid}│{cRst}")
    for start in range(0, len(peers), perRow):
        sl = peers[start:start+perRow]
        n = len(sl); offL = (totalW - n * cardW) // 2
        centers = [offL + k * cardW + cardW // 2 for k in range(n)]
        if n == 1:
            print(f"{cYel}{' '*centers[0]}│{cRst}")
        else:
            bus = [' '] * totalW
            for x in range(centers[0], centers[-1] + 1): bus[x] = '─'
            for cx in centers: bus[cx] = '┬'
            bus[centers[0]], bus[centers[-1]] = '┌', '┐'
            if centers[0] <= mid <= centers[-1]:
                bus[mid] = '┼' if bus[mid] == '┬' else '┴'
            print(f"{cYel}{''.join(bus)}{cRst}")
            drop = [' '] * totalW
            for cx in centers: drop[cx] = '│'
            print(f"{cYel}{''.join(drop)}{cRst}")
        for r in range(4):
            print(' '*offL + ''.join(f"{kcol(nd['kind'])}{ctr(icons[nd['kind']][r], cardW)}{cRst}" for nd in sl))
        lrow = ' '*offL; irow = ' '*offL; mrow = ' '*offL
        for nd in sl:
            col = kcol(nd['kind'])
            if nd['tag'] == 'GW':
                gl = nd['lbl'] if nd['lbl'] not in ('', 'GW', 'Unknown') else 'Router'
                ns = f"[{nd['id']}] {gl} [GW]"
            else:
                ns = f"[{nd['id']}] {nd['lbl']}"
            lrow += f"{col}{ctr(ns, cardW)}{cRst}"
            irow += f"{cPur}{ctr(nd['ip'], cardW)}{cRst}"
            rc = cYel if nd['rtt'] == 'ARP' else cGrn
            mrow += f"{rc}{ctr(nd['rtt'] + ' · ' + nd['kind'], cardW)}{cRst}"
        print(lrow); print(irow); print(mrow)
        if start + perRow < len(peers):
            print(f"\n{cYel}{' '*mid}│{cRst}")
print(f"\n{cSub}Legend: {cGrn}PC / Laptop / Phone   {cCyn}Router / Server-AI   {cOrg}? Unknown{cGry}   (Use [T] to tag any device){cRst}")
PY
    printf '\n%s--- Visual Map Controls ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%s[T] %sTag / Set Device Name & Icon (e.g. AX-02 Phone, AX-01 PC, HALO Rig)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[R] %sRe-sweep LAN & Refresh Map%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[B] Back to Sweeper Actions%s\n\n' "$C_PINK" "$C_RESET"
    printf '%sPress [T/R/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 mk; printf '\n'
    case "${mk^^}" in
      B) return 0 ;;
      R) run_kali_sweep "" ;;
      T)
        printf '%sEnter device ID # to tag (or B to cancel): %s' "$C_INPUT" "$C_RESET"
        read -r mt_id; [[ "${mt_id^^}" == "B" || -z "$mt_id" ]] && continue
        local line; line=$(awk -F'|' -v id="$mt_id" '$1==id{print; exit}' "$SWEEP_CACHE")
        [[ -z "$line" ]] && { print_err "Host ID not found."; sleep 0.8; continue; }
        local mt_ip mt_mac
        mt_ip=$(echo "$line" | cut -d'|' -f2); mt_mac=$(echo "$line" | cut -d'|' -f3)
        printf '%sEnter name + type keyword for %s (e.g. AX-02 Phone, HALO Rig): %s' "$C_INPUT" "$mt_ip" "$C_RESET"
        read -r mt_lbl; [[ "${mt_lbl^^}" == "B" || -z "$mt_lbl" ]] && continue
        fav_upsert "$mt_ip" "$mt_lbl" "$mt_mac" "1"
        ;;
    esac
  done
}

run_kali_deep() {
  if [[ ! -f "$SWEEP_CACHE" ]]; then print_err "No sweep data cached yet."; return; fi
  printf '\n%sEnter Host ID # to deep-fingerprint (Enter for ALL, B to cancel): %s' "$C_INPUT" "$C_RESET"
  read -r dp_id
  [[ "${dp_id^^}" == "B" ]] && return
  printf '\n'
  NOVANET_DEEP_ID="$dp_id" NOVANET_SWEEP_CACHE="$SWEEP_CACHE" \
  C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_YEL="$C_YELLOW" C_ORG="$C_ORANGE" C_RED="$C_RED_BRIGHT" C_GRY="$C_DARK_GREY" C_RST="$C_RESET" \
  python3 - <<'PY'
import os, re, socket, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

cSub, cPur, cCyn, cGrn = os.environ['C_SUB'], os.environ['C_PUR'], os.environ['C_CYN'], os.environ['C_GRN']
cYel, cOrg, cRed, cGry, cRst = os.environ['C_YEL'], os.environ['C_ORG'], os.environ['C_RED'], os.environ['C_GRY'], os.environ['C_RST']
tid = os.environ.get('NOVANET_DEEP_ID', '').strip()
cf  = os.environ['NOVANET_SWEEP_CACHE']
all_lines = [l.strip() for l in open(cf, encoding='utf-8', errors='ignore') if l.strip()]

def nbns(ip):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(0.3)
    try:
        q = bytes([0xA1,0xB2,0,0,0,1,0,0,0,0,0,0,0x20,0x43,0x4B]) + b'A'*30 + bytes([0,0,0x21,0,1])
        s.sendto(q, (ip, 137))
        d, _ = s.recvfrom(1024)
        if len(d) > 57:
            for i in range(d[56]):
                off = 57 + i * 18
                if off + 18 <= len(d) and d[off+15] == 0 and (d[off+16] & 0x80) == 0:
                    nm = d[off:off+15].decode('ascii', 'ignore').strip()
                    if nm: return nm
    except Exception: pass
    finally: s.close()
    return ''

def mdns(ip):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(0.3)
    try:
        labels = list(reversed(ip.split('.'))) + ['in-addr', 'arpa']
        pkt = bytearray([0,0,0,0,0,1,0,0,0,0,0,0])
        for lb in labels:
            b = lb.encode('ascii'); pkt.append(len(b)); pkt.extend(b)
        pkt.extend([0,0,0x0C,0,1])
        s.sendto(pkt, (ip, 5353))
        d, _ = s.recvfrom(1024)
        m = re.findall(rb'([A-Za-z0-9_-]+\x05local)', d)
        if m: return m[0].replace(b'\x05', b'.').decode('ascii', 'ignore')
    except Exception: pass
    finally: s.close()
    return ''

def get_ttl(ip):
    try:
        r = subprocess.run(['ping', '-c', '1', '-W', '1', ip], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=1.2)
        m = re.search(r'ttl=(\d+)', r.stdout, re.I)
        if m: return int(m.group(1))
    except Exception: pass
    return -1

def probe_port(ip, port):
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.25)
    try:
        s.connect((ip, port)); return port
    except Exception: return None
    finally: s.close()

def ssh_ban(ip):
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.4)
    try:
        s.connect((ip, 22)); return s.recv(256).decode('ascii', 'ignore').splitlines()[0].strip()
    except Exception: return ''
    finally: s.close()

def http_hint(ip, port):
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.45)
    try:
        s.connect((ip, port))
        s.sendall(f"GET / HTTP/1.0\r\nHost: {ip}\r\nConnection: close\r\n\r\n".encode())
        txt = s.recv(2048).decode('utf-8', 'ignore')
        mt = re.search(r'(?is)<title[^>]*>([^<]+)</title>', txt)
        if mt: return re.sub(r'\s+', ' ', mt.group(1)).strip()[:28]
        ms = re.search(r'(?im)^Server:\s*([^\r\n]+)', txt)
        if ms: return ms.group(1).strip()[:28]
    except Exception: pass
    finally: s.close()
    return ''

ports = [22,53,80,135,443,445,548,631,3389,5555,7000,8008,8080,8188,9100,11434,62078]
targets = [l.split('|') for l in all_lines if len(l.split('|')) >= 5 and (not tid or l.split('|')[0] == tid)]
if not targets:
    print(f"{cRed}[!] Host ID not found.{cRst}"); sys.exit(1)

print(f"{cSub}--- Deep Host Fingerprint Results (NBNS / mDNS / TTL / Service Banners) ---{cRst}\n")
print(f"{cSub}{'ID':<5} {'IPAddress':<16} {'DiscoveredName':<20} {'TTL':<5} {'OS / Device Guess':<24} OpenPorts{cRst}")
enriched = {}
for p in targets:
    nid, ip, lbl = p[0], p[1], p[3]
    vnd = p[6] if len(p) >= 7 else 'Unknown'
    ttl = get_ttl(ip)
    nb, md = nbns(ip), mdns(ip)
    with ThreadPoolExecutor(max_workers=17) as ex:
        op = sorted([x for x in ex.map(lambda pt: probe_port(ip, pt), ports) if x])
    sb = ssh_ban(ip) if 22 in op else ''
    hh = http_hint(ip, 80) if 80 in op else (http_hint(ip, 8080) if 8080 in op else '')
    osg = 'Unknown OS'
    if 62078 in op: osg = 'Apple iOS (iPhone/iPad)'
    elif any(x in op for x in (445,135,3389)) or (100 <= ttl <= 128): osg = 'Windows PC'
    elif 548 in op or 7000 in op: osg = 'Apple macOS / AirPlay'
    elif 8008 in op or 5555 in op: osg = 'Android / Google Cast'
    elif 9100 in op or 631 in op: osg = 'Network Printer'
    elif 11434 in op or 8188 in op: osg = 'Local AI Server / Rig'
    elif re.search(r'Ubuntu|Debian|Kali|Raspbian', sb): osg = 'Linux (' + re.search(r'Ubuntu|Debian|Kali|Raspbian', sb).group(0) + ')'
    elif 53 in op and (80 in op or 443 in op): osg = 'Router / Gateway'
    elif 40 <= ttl <= 64: osg = 'Mobile (iOS / Android)' if vnd == 'Private (Random)' else 'Linux / Embedded'
    elif ttl >= 200: osg = 'Network Appliance'
    elif vnd == 'Private (Random)': osg = 'Mobile (Randomized MAC)'
    bn = lbl if lbl not in ('Unknown', 'Private (Random)') else (nb or md or hh or lbl)
    enriched[ip] = (bn, osg)
    nc = cRed if bn in ('Unknown', 'Private (Random)') else cGrn
    oc = cOrg if osg == 'Unknown OS' else cCyn
    ps = ','.join(map(str, op)) if op else 'None / Filtered'
    print(f"{cSub}{('['+nid+']'):<5} {cPur}{ip:<16} {nc}{bn[:19]:<20} {cYel}{(str(ttl) if ttl>0 else '-'):<5} {oc}{osg[:23]:<24} {cGrn}{ps}{cRst}")
    ex_info = [x for x in [f"NBNS:{nb}" if nb else '', f"mDNS:{md}" if md else '', sb, f"HTTP:{hh}" if hh else ''] if x]
    if ex_info: print(f"{cGry}      +-- {' | '.join(ex_info)}{cRst}")

new_cache = []
for ln in all_lines:
    parts = ln.split('|')
    if len(parts) >= 8 and parts[1] in enriched:
        bn, osg = enriched[parts[1]]
        if bn and bn != 'Unknown': parts[3] = bn
        if parts[6] == 'Unknown' and osg != 'Unknown OS': parts[6] = osg
        new_cache.append('|'.join(parts))
    else: new_cache.append(ln)
open(cf, 'w', encoding='utf-8').write('\n'.join(new_cache) + '\n')
print(f"\n{cGry}[i] Sweep cache enriched! Press [V] to view updated icons on Visual Map.{cRst}")
PY
}

mod_net_devices() {
  local custom_base=""
  while true; do
    run_kali_sweep "$custom_base"
    while true; do
      printf '\n%s--- Subnet Sweeper Actions ---%s\n\n' "$C_SUBHDR" "$C_RESET"
      printf '%s[V] %sVisual ASCII Network Map (Topology View with Device Icons)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
      printf '%s[D] %sDeep Host Fingerprint (Nmap-Style: NBNS, mDNS, OS TTL, Ports & Banners)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
      printf '%s[F] %sSave Discovered Host to Favorites (Pins IP + Label + MAC)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
      printf '%s[W] %sSend Wake-on-LAN (WoL) Magic Packet (By ID, Favorite, or MAC)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
      printf '%s[R] %sRe-run Active /24 Subnet Sweep%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
      printf '%s[S] %sSweep Custom /24 Subnet (e.g. 192.168.1 or 10.0.0)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
      printf '%s[B] Back to main menu%s\n\n' "$C_PINK" "$C_RESET"
      printf '%sPress [V/D/F/W/R/S/B]: %s' "$C_INPUT" "$C_RESET"
      read -rsn1 nd_k; printf '\n'
      case "${nd_k^^}" in
        B) return 0 ;;
        V) run_kali_map ;;
        D) run_kali_deep ;;
        R) break ;;
        S)
          printf '%sEnter /24 prefix (e.g. 192.168.1, Enter for auto, B=Cancel): %s' "$C_INPUT" "$C_RESET"
          read -r cs_in; [[ "${cs_in^^}" == "B" ]] && continue
          custom_base="$cs_in"; break
          ;;
        F)
          printf '%sEnter discovered host ID # to save to Favorites (B=Cancel): %s' "$C_INPUT" "$C_RESET"
          read -r sf_id; [[ "${sf_id^^}" == "B" || -z "$sf_id" ]] && continue
          local row; row=$(awk -F'|' -v id="$sf_id" '$1==id{print; exit}' "$SWEEP_CACHE" 2>/dev/null)
          [[ -z "$row" ]] && { print_err "Host ID not found."; continue; }
          local sip smac slbl
          sip=$(echo "$row" | cut -d'|' -f2); smac=$(echo "$row" | cut -d'|' -f3); slbl=$(echo "$row" | cut -d'|' -f4)
          printf '%sFriendly label for %s (Enter for "%s", B=Cancel): %s' "$C_INPUT" "$sip" "$slbl" "$C_RESET"
          read -r in_lbl; [[ "${in_lbl^^}" == "B" ]] && continue
          [[ -z "$in_lbl" ]] && in_lbl="$slbl"
          fav_upsert "$sip" "$in_lbl" "$smac" "1"
          printf '%s[:D] Saved %s (%s, MAC: %s) to Pinned Favorites.%s\n' "$C_GREEN" "$sip" "$in_lbl" "$smac" "$C_RESET"
          ;;
        W)
          printf '%sEnter sweep ID # or raw MAC (AA-BB-CC-DD-EE-FF, B=Cancel): %s' "$C_INPUT" "$C_RESET"
          read -r wol_in; [[ "${wol_in^^}" == "B" || -z "$wol_in" ]] && continue
          local wmac="$wol_in" wbc="255.255.255.255"
          local row; row=$(awk -F'|' -v id="$wol_in" '$1==id{print; exit}' "$SWEEP_CACHE" 2>/dev/null)
          if [[ -n "$row" ]]; then
            wmac=$(echo "$row" | cut -d'|' -f3); wbc=$(echo "$row" | cut -d'|' -f5)
          fi
          python3 - "$wmac" "$wbc" "$C_GREEN" "$C_CYAN" "$C_RED_BRIGHT" "$C_RESET" <<'PY'
import re, socket, sys
mac = re.sub(r'[^0-9A-Fa-f]', '', sys.argv[1]).upper()
bcast, cGrn, cCyn, cRed, cRst = sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6]
if len(mac) != 12:
    print(f"{cRed}[!] Invalid MAC: {sys.argv[1]}{cRst}"); sys.exit(1)
pkt = b'\xff'*6 + bytes.fromhex(mac)*16
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
for tgt in sorted({'255.255.255.255', bcast}):
    s.sendto(pkt, (tgt, 9)); s.sendto(pkt, (tgt, 7))
s.close()
fmt = '-'.join(mac[i:i+2] for i in range(0, 12, 2))
print(f"{cGrn}[:D] Sent 102-byte Wake-on-LAN Magic Packet to {cCyn}{fmt}{cGrn} via {bcast} [UDP 9/7]{cRst}")
PY
          ;;
      esac
    done
  done
}

# ============================================================================
# [4] NETWORK TROUBLESHOOTER & DIAGNOSTIC
# ============================================================================
mod_troubleshoot() {
  while true; do
    clear
    printf '%s=== [4] NETWORK TROUBLESHOOTING & DIAGNOSTIC (LINUX) ===%s\n\n' "$C_HEADER" "$C_RESET"
    dot_anim "Inspecting interfaces, default gateway, DNS, and Wi-Fi power-save" 1
    local gw; gw=$(ip -4 route show default 2>/dev/null | awk '{print $3; exit}')
    if [[ -n "$gw" ]]; then
      if ping -c 1 -W 1 "$gw" >/dev/null 2>&1; then
        printf '%sDefault Gateway (%s) Reachable : %sYES%s\n' "$C_PURPLE" "$gw" "$C_GREEN" "$C_RESET"
      else
        printf '%sDefault Gateway (%s) Reachable : %sNO%s\n' "$C_PURPLE" "$gw" "$C_RED_BRIGHT" "$C_RESET"
      fi
    else
      printf '%sDefault Gateway Reachable : %sNONE (No default route)%s\n' "$C_PURPLE" "$C_RED_BRIGHT" "$C_RESET"
    fi
    if getent hosts dns.google >/dev/null 2>&1; then
      printf '%sDNS Resolution (dns.google) : %sOK%s\n' "$C_PURPLE" "$C_GREEN" "$C_RESET"
    else
      printf '%sDNS Resolution (dns.google) : %sFAILED%s\n' "$C_PURPLE" "$C_RED_BRIGHT" "$C_RESET"
    fi
    local wifi_if=""
    if command -v iw >/dev/null 2>&1; then
      wifi_if=$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2; exit}')
    fi
    if [[ -n "$wifi_if" ]]; then
      local ps; ps=$(iw dev "$wifi_if" get power_save 2>/dev/null | awk '{print $3}')
      local col="$C_GREEN"; [[ "$ps" == "on" ]] && col="$C_ORANGE"
      printf '%s%-6s Wi-Fi Power-Save     : %s%s%s\n' "$C_PURPLE" "$wifi_if" "$col" "${ps:-unknown}" "$C_RESET"
    fi

    printf '\n%s--- Quick Repair Actions ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%s[F] %sFlush DNS Cache (resolvectl / systemd-resolved)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[W] %sDisable Wi-Fi Power-Save (%s)%s\n' "$C_SUBHDR" "$C_PURPLE" "${wifi_if:-auto}" "$C_RESET"
    printf '%s[R] %sRestart NetworkManager (Requires sudo)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[S] %sRe-run Troubleshooter Scan%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[B] Back to main menu%s\n\n' "$C_PINK" "$C_RESET"
    printf '%sPress [F/W/R/S/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 tk; printf '\n'
    case "${tk^^}" in
      B) return 0 ;;
      S) continue ;;
      F) (resolvectl flush-caches 2>/dev/null || sudo resolvectl flush-caches 2>/dev/null) && printf '%s[:D] DNS cache flushed.%s\n' "$C_GREEN" "$C_RESET" || print_err "resolvectl unavailable or needs sudo."; pause_any "Press any key to re-scan..." ;;
      W) [[ -n "$wifi_if" ]] && sudo iw dev "$wifi_if" set power_save off 2>/dev/null && printf '%s[:D] %s power_save disabled.%s\n' "$C_GREEN" "$wifi_if" "$C_RESET" || print_err "Failed (needs sudo / iw / wireless NIC)."; pause_any "Press any key to re-scan..." ;;
      R) sudo systemctl restart NetworkManager 2>/dev/null && printf '%s[:D] NetworkManager restarted.%s\n' "$C_GREEN" "$C_RESET" || print_err "Failed (needs sudo)."; pause_any "Press any key to re-scan..." ;;
    esac
  done
}

# ============================================================================
# [5] NETWORK BANDWIDTH TEST (CLOUDFLARE ENDPOINT)
# ============================================================================
mod_speed_test() {
  while true; do
    clear
    printf '%s=== [5] NETWORK SPEED TEST ===%s\n\n' "$C_HEADER" "$C_RESET"
    dot_anim "Running ICMP ping, 25 MB download, and 10 MB upload (Cloudflare)" 1 "no_done"
    local ping_ms dl_mbps ul_mbps
    ping_ms=$(ping -c 4 -W 2 8.8.8.8 2>/dev/null | awk -F'/' '/rtt|round-trip/{printf "%.1f ms", $5}')
    [[ -z "$ping_ms" ]] && ping_ms="N/A"
    dl_mbps=$(curl -sS -o /dev/null -w '%{speed_download}' --max-time 20 -A "NovaNET/2.5" 'https://speed.cloudflare.com/__down?bytes=25000000' 2>/dev/null | awk '{if($1>0) printf "%.2f Mbps", ($1*8)/1e6; else print "N/A"}')
    ul_mbps=$(dd if=/dev/zero bs=1M count=10 2>/dev/null | curl -sS -o /dev/null -w '%{speed_upload}' --max-time 20 -A "NovaNET/2.5" -X POST --data-binary @- 'https://speed.cloudflare.com/__up' 2>/dev/null | awk '{if($1>0) printf "%.2f Mbps", ($1*8)/1e6; else print "N/A"}')
    dot_anim_finish "Running ICMP ping, 25 MB download, and 10 MB upload (Cloudflare)"
    printf '%s--- Speed Test Results (Target: 8.8.8.8 / Cloudflare) ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%sPing     : %s%s%s\n' "$C_SUBHDR" "$C_GREEN" "${ping_ms:-N/A}" "$C_RESET"
    printf '%sDownload : %s%s%s\n' "$C_SUBHDR" "$C_GREEN" "${dl_mbps:-N/A}" "$C_RESET"
    printf '%sUpload   : %s%s%s\n\n' "$C_SUBHDR" "$C_GREEN" "${ul_mbps:-N/A}" "$C_RESET"
    printf '%s[T] %sRe-run speed test%s\n%s[B] Back to main menu%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET" "$C_PINK" "$C_RESET"
    printf '%sPress [T/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 sk; printf '\n'
    [[ "${sk^^}" != "T" ]] && return 0
  done
}

# ============================================================================
# [6] LIVE NETWORK LATENCY MONITOR (24-COL DUAL ASCII GRAPH)
# ============================================================================
mod_live_monitor() {
  clear
  printf '%s=== [6] LIVE NETWORK LATENCY & THROUGHPUT MONITOR ===%s\n\n' "$C_HEADER" "$C_RESET"
  prompt_target "Target IP/Host" "1.1.1.1" || return 0
  local tgt="$PT_RESULT"
  printf '%sEnter TCP Port to probe (Enter for ICMP Ping, 1-65535, B=Cancel): %s' "$C_INPUT" "$C_RESET"
  read -r port_in
  [[ "${port_in^^}" == "B" ]] && return 0
  local mode="ICMP"
  if [[ -n "$port_in" ]]; then
    mode=$(validate_port "$port_in") || { print_err "Invalid port."; pause_any; return 0; }
  fi
  C_HDR="$C_HEADER" C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_ORG="$C_ORANGE" C_RED="$C_RED_BRIGHT" C_YEL="$C_YELLOW" C_GRY="$C_DARK_GREY" C_PINK="$C_PINK" C_RST="$C_RESET" \
  python3 - "$tgt" "$mode" <<'PY'
import os, re, select, socket, subprocess, sys, termios, time, tty

tgt, mode = sys.argv[1], sys.argv[2]
use_tcp = (mode != 'ICMP')
port = int(mode) if use_tcp else 0
cHdr, cSub, cPur, cCyn = os.environ['C_HDR'], os.environ['C_SUB'], os.environ['C_PUR'], os.environ['C_CYN']
cGrn, cOrg, cRed, cYel, cGry, cPink, cRst = os.environ['C_GRN'], os.environ['C_ORG'], os.environ['C_RED'], os.environ['C_YEL'], os.environ['C_GRY'], os.environ['C_PINK'], os.environ['C_RST']

def delay_col(ms):
    if ms < 0 or ms >= 100: return cRed
    if ms >= 75: return cOrg
    if ms >= 50: return cYel
    return cGrn

iface = 'eth0'
try:
    out = subprocess.check_output(['ip', '-4', 'route', 'show', 'default'], text=True, stderr=subprocess.DEVNULL)
    m = re.search(r'dev (\S+)', out)
    if m: iface = m.group(1)
except Exception: pass

def nic_bytes():
    try:
        rx = int(open(f'/sys/class/net/{iface}/statistics/rx_bytes').read())
        tx = int(open(f'/sys/class/net/{iface}/statistics/tx_bytes').read())
        return rx + tx
    except Exception: return 0

width, rows = 24, 6
lat_h, spd_h = [], []
sent = lost = 0; peak = 0.0
prev_b = nic_bytes(); prev_t = time.time()
tty_f = open('/dev/tty', 'rb', buffering=0)
fd = tty_f.fileno(); old_term = termios.tcgetattr(fd)
try:
    tty.setcbreak(fd)
    sys.stdout.write('\033[?25l\033[2J')
    while True:
        t0 = time.time(); sent += 1; cur_ms = -1.0
        if use_tcp:
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.85)
            try:
                ts = time.time(); s.connect((tgt, port)); cur_ms = round((time.time() - ts) * 1000, 1)
            except Exception: lost += 1
            finally: s.close()
        else:
            try:
                r = subprocess.run(['ping', '-c', '1', '-W', '1', tgt], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=1.1)
                m = re.search(r'time=([\d.]+)', r.stdout)
                if r.returncode == 0 and m: cur_ms = round(float(m.group(1)), 1)
                else: lost += 1
            except Exception: lost += 1
        now_b = nic_bytes(); dt = max(time.time() - prev_t, 0.05)
        cur_mbps = round(((max(now_b - prev_b, 0) * 8) / 1e6) / dt, 2)
        prev_b, prev_t = now_b, time.time()
        peak = max(peak, cur_mbps)
        lat_h = (lat_h + [cur_ms])[-width:]; spd_h = (spd_h + [cur_mbps])[-width:]
        val = [x for x in lat_h if x >= 0]
        avg_ms = round(sum(val)/len(val), 1) if val else 0.0
        max_ms = max(val) if val else 0.0
        l_pct  = round((lost / max(sent, 1)) * 100, 1)
        l_ceil = max(50.0, ((int(max_ms)//10) + 1) * 10.0)
        s_ceil = max(20.0, ((int(peak)//10) + 1) * 10.0)

        out = ['\033[H']
        out.append(f"{cHdr}=== [6] LIVE NETWORK LATENCY & THROUGHPUT MONITOR ==={cRst}          \n\n")
        out.append(f"{cSub}Target: {cCyn}{tgt}{':'+str(port)+' (TCP)' if use_tcp else ' (ICMP)'}{cSub}  |  NIC: {cPur}{iface}{cSub}  |  Samples: {cYel}{sent}{cRst}          \n\n")
        lstr = f"{cur_ms:.1f} ms" if cur_ms >= 0 else "TIMEOUT"
        out.append(f"{cSub}Delay (ms)   {cPur}Last: {delay_col(cur_ms)}{lstr}{cPur}  |  Avg: {cCyn}{avg_ms:.1f} ms{cPur}  |  Max: {cYel}{max_ms:.1f} ms{cPur}  |  Loss: {cRed}{l_pct}%{cRst}          \n")
        for r in range(rows, 0, -1):
            tv = int(round((l_ceil / rows) * r))
            ln = f"{cGry}{tv:4d}ms {cSub}| "
            for c in range(width):
                idx = c - (width - len(lat_h))
                if idx < 0: ln += f"{cGry}░ "
                else:
                    v = lat_h[idx]
                    if v < 0: ln += (f"{cRed}X " if r == 1 else f"{cGry}░ ")
                    else:
                        h = max(1, int(round((v / l_ceil) * rows)))
                        ln += (f"{delay_col(v)}█ " if h >= r else f"{cGry}░ ")
            out.append(ln + cRst + "\n")
        out.append(f"{cSub}       +{'-'*(width*2)}> time{cRst}\n\n")
        out.append(f"{cSub}Speed (Mbps) {cPur}Live NIC: {cGrn}{cur_mbps:.2f} Mbps{cPur}  |  Peak: {cCyn}{peak:.2f} Mbps{cRst}          \n")
        for r in range(rows, 0, -1):
            tv = int(round((s_ceil / rows) * r))
            ln = f"{cGry}{tv:4d}M  {cSub}| "
            for c in range(width):
                idx = c - (width - len(spd_h))
                if idx < 0: ln += f"{cGry}░ "
                else:
                    sv = spd_h[idx]
                    h = max(1, int(round((sv / s_ceil) * rows))) if sv > 0 else 0
                    sc = cGrn if sv >= s_ceil*0.7 else (cCyn if sv >= s_ceil*0.3 else cPur)
                    ln += (f"{sc}█ " if h >= r else f"{cGry}░ ")
            out.append(ln + cRst + "\n")
        out.append(f"{cSub}       +{'-'*(width*2)}> time{cRst}\n\n")
        out.append(f"{cSub}[R] {cPur}Reset History    {cPink}[Q / B] Stop & Return to Main Menu{cRst}          \n")
        sys.stdout.write(''.join(out)); sys.stdout.flush()

        stop = False
        while time.time() - t0 < 1.0:
            if select.select([fd], [], [], 0.05)[0]:
                ch = os.read(fd, 1).decode('ascii', 'ignore').upper()
                if ch in ('Q', 'B', '\x1b'): stop = True; break
                if ch == 'R': lat_h.clear(); spd_h.clear(); sent = lost = 0; peak = 0.0; break
        if stop: break
except KeyboardInterrupt:
    pass
finally:
    termios.tcsetattr(fd, termios.TCSADRAIN, old_term)
    tty_f.close()
    sys.stdout.write('\033[?25h')
    sys.stdout.flush()
PY
}

# ============================================================================
# [7] LOCAL AI API LATENCY, TTFT & TOK/S PROBE (LLM + FLUX / COMFYUI)
# ============================================================================
mod_ai_latency() {
  clear
  printf '%s=== [7] LOCAL AI API LATENCY, TTFT & TOK/S PROBE ===%s\n\n' "$C_HEADER" "$C_RESET"
  prompt_target "Local AI Host" "127.0.0.1" || return 0
  local host="$PT_RESULT"
  printf '%sEnter API Port (Enter for AUTO-SCAN, 1-65535, B=Cancel): %s' "$C_INPUT" "$C_RESET"
  read -r p_in
  [[ "${p_in^^}" == "B" ]] && return 0
  local port="AUTO"
  if [[ -n "$p_in" ]]; then port=$(validate_port "$p_in") || { print_err "Invalid port."; pause_any; return 0; }; fi

  while true; do
    clear
    printf '%s=== [7] LOCAL AI API LATENCY, TTFT & TOK/S PROBE (%s) ===%s\n\n' "$C_HEADER" "$host" "$C_RESET"
    C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_ORG="$C_ORANGE" C_RED="$C_RED_BRIGHT" C_YEL="$C_YELLOW" C_RST="$C_RESET" \
    python3 - "$host" "$port" <<'PY'
import json, os, socket, sys, time, urllib.request
from concurrent.futures import ThreadPoolExecutor

tgt, pin = sys.argv[1], sys.argv[2]
cSub, cPur, cCyn, cGrn, cOrg, cRed, cYel, cRst = [os.environ[k] for k in ('C_SUB','C_PUR','C_CYN','C_GRN','C_ORG','C_RED','C_YEL','C_RST')]
known = [
  (11434,'Ollama (LLM)','LLM'),(1234,'LM Studio','LLM'),(9931,'llama-server','LLM'),
  (8080,'llama.cpp/Web','LLM'),(8000,'vLLM/HALO API','LLM'),(5000,'HALO/Flask','LLM'),
  (5001,'KoboldCPP','LLM'),(3000,'Open WebUI','WEB'),(8188,'ComfyUI (Flux)','COMFY'),(7860,'Forge/A1111','SDWEB')
]
scan = known if pin == 'AUTO' else [(int(pin), 'Custom AI Endpoint', 'AUTO')]

def tcp_probe(item):
    p, eng, kind = item
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.35)
    t0 = time.time()
    try:
        s.connect((tgt, p)); return (p, eng, kind, round((time.time()-t0)*1000, 2))
    except Exception: return None
    finally: s.close()

with ThreadPoolExecutor(max_workers=12) as ex:
    active = [r for r in ex.map(tcp_probe, scan) if r]

print(f"{cSub}--- Local AI Endpoint Audit ({tgt}) ---{cRst}\n")
if not active:
    print(f"{cRed}[!] No active AI API endpoints responded on {tgt}.{cRst}")
    sys.exit(0)

def get_json(url, timeout=3):
    t0 = time.time()
    with urllib.request.urlopen(url, timeout=timeout) as r:
        return json.loads(r.read().decode('utf-8', 'ignore')), round((time.time()-t0)*1000, 1)

for p, eng, kind, tcp_ms in active:
    base = f"http://{tgt}:{p}"
    api_ms = ttft = toks = 'N/A'; details = ''; is_img = False
    if kind in ('COMFY','AUTO'):
        try:
            st, ams = get_json(base + '/system_stats'); api_ms = f"{ams} ms"; is_img = True
            q, _ = get_json(base + '/queue', 2)
            rc, pc = len(q.get('queue_running', [])), len(q.get('queue_pending', []))
            ttft = f"Queue: {rc} running / {pc} pending"; toks = 'BUSY' if rc else 'IDLE (Ready)'
            devs = st.get('devices', [])
            if devs:
                d0 = devs[0]; vf = d0.get('vram_free',0)/1e9; vt = d0.get('vram_total',0)/1e9
                details = f"{d0.get('name','GPU')} ({vt-vf:.2f}/{vt:.2f} GB VRAM)"
        except Exception: pass
    if not is_img:
        models = []
        try:
            resp, ams = get_json(base + '/v1/models'); api_ms = f"{ams} ms"
            models = [m['id'] for m in resp.get('data', []) if 'id' in m]
        except Exception:
            try:
                resp, ams = get_json(base + '/api/tags'); api_ms = f"{ams} ms"
                models = [m['name'] for m in resp.get('models', []) if 'name' in m]
            except Exception: pass
        if models:
            details = ', '.join(models[:3])
            try:
                req1 = urllib.request.Request(base + '/v1/chat/completions',
                    data=json.dumps({'model': models[0], 'messages': [{'role':'user','content':'hi'}], 'max_tokens': 1, 'stream': False}).encode(),
                    headers={'Content-Type':'application/json'})
                t1 = time.time(); urllib.request.urlopen(req1, timeout=12).read(); t1_ms = (time.time()-t1)*1000
                ttft = f"{t1_ms:.1f} ms"
                req2 = urllib.request.Request(base + '/v1/chat/completions',
                    data=json.dumps({'model': models[0], 'messages': [{'role':'user','content':'Count 1 to 15.'}], 'max_tokens': 24, 'stream': False}).encode(),
                    headers={'Content-Type':'application/json'})
                t2 = time.time(); r2 = json.loads(urllib.request.urlopen(req2, timeout=15).read().decode('utf-8','ignore')); t2_ms = (time.time()-t2)*1000
                gt = float(r2.get('usage',{}).get('completion_tokens', 24))
                gsec = max((t2_ms - t1_ms)/1000.0, 0.05)
                toks = f"{(max(gt-1,1)/gsec):.1f} tok/s"
            except Exception: ttft = 'Busy/Unsupported'
        else: details = 'No models loaded'
    print(f"{cSub}Service      : {cCyn}{eng} (Port {p}){cRst}")
    print(f"{cSub}TCP Handshake: {cGrn}{tcp_ms} ms{cSub}  |  API: {cGrn}{api_ms}{cSub}  |  TTFT/Queue: {cYel}{ttft}{cSub}  |  Speed: {cGrn}{toks}{cRst}")
    print(f"{cSub}Details      : {cPur}{details}{cRst}\n")
PY
    printf '%s[R] %sRe-run Probe   %s[C] %sChange Target   %s[B] Back to main menu%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$C_SUBHDR" "$C_PURPLE" "$C_PINK" "$C_RESET"
    printf '%sPress [R/C/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 ak; printf '\n'
    case "${ak^^}" in
      R) continue ;;
      C) mod_ai_latency; return 0 ;;
      *) return 0 ;;
    esac
  done
}

# ============================================================================
# [8] LAN LINK SPEED & NOVANET PEER THROUGHPUT (PORT 52010 - WIN COMPATIBLE!)
# ============================================================================
mod_lan_speed() {
  while true; do
    clear
    printf '%s=== [8] LAN LINK SPEED & NOVANET THROUGHPUT (PORT 52010) ===%s\n\n' "$C_HEADER" "$C_RESET"
    printf '%s--- Negotiated NIC Link Speeds ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%s%-16s %-10s %-18s %s%s\n' "$C_SUBHDR" "Interface" "State" "LinkSpeed" "Type" "$C_RESET"
    for dp in /sys/class/net/*; do
      local dev; dev=$(basename "$dp"); [[ "$dev" == "lo" ]] && continue
      local st spd kind="Ethernet"
      st=$(cat "$dp/operstate" 2>/dev/null || echo "?")
      spd=$(cat "$dp/speed" 2>/dev/null || echo "")
      [[ -n "$spd" && "$spd" != "-1" ]] && spd="${spd} Mbps" || spd="N/A"
      if [[ -d "$dp/wireless" ]]; then
        kind="Wi-Fi"
        if command -v iw >/dev/null 2>&1; then
          local wbr; wbr=$(iw dev "$dev" link 2>/dev/null | awk -F'tx bitrate: ' '/tx bitrate:/{print $2}' | awk '{print $1" "$2}')
          [[ -n "$wbr" ]] && spd="$wbr"
        fi
      fi
      local scol="$C_ORANGE"; [[ "$st" == "up" ]] && scol="$C_GREEN"
      printf '%s%-16s %s%-10s %s%-18s %s%s%s\n' "$C_CYAN" "$dev" "$scol" "$st" "$C_GREEN" "$spd" "$C_PURPLE" "$kind" "$C_RESET"
    done

    printf '\n%s--- LAN Throughput & Jitter Tools (100%% Compatible with Windows NovaNET!) ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%s[S] %sPeer-to-Peer LAN Speed Test - SENDER   (Stream 64 MB to Peer NovaNET)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[L] %sPeer-to-Peer LAN Speed Test - RECEIVER (Listen on TCP 52010 for Peer)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[J] %sQuick LAN Jitter & Ping Burst (20 packets)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[R] %sRefresh NIC Link Speeds%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[B] Back to main menu%s\n\n' "$C_PINK" "$C_RESET"
    printf '%sPress [S/L/J/R/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 lk; printf '\n'
    case "${lk^^}" in
      B) return 0 ;;
      R) continue ;;
      L)
        printf '\n%sWaiting up to 45s on TCP 52010 for peer stream...%s\n' "$C_PURPLE" "$C_RESET"
        python3 - "$C_GREEN" "$C_CYAN" "$C_RED_BRIGHT" "$C_ORANGE" "$C_RESET" <<'PY'
import socket, sys, time
cGrn, cCyn, cRed, cOrg, cRst = sys.argv[1:]
srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.settimeout(45)
try:
    srv.bind(('0.0.0.0', 52010)); srv.listen(1)
    conn, addr = srv.accept()
    t0 = time.time(); tot = 0
    while True:
        chunk = conn.recv(65536)
        if not chunk: break
        tot += len(chunk)
    dt = max(time.time() - t0, 0.001); conn.close()
    mbps = ((tot * 8) / 1e6) / dt; mbs = (tot / 1048576) / dt
    print(f"{cGrn}[:D] Received {tot/1048576:.1f} MB from {cCyn}{addr[0]}{cGrn} in {dt:.2f}s -> {mbps:.2f} Mbps ({mbs:.2f} MB/s){cRst}")
except socket.timeout:
    print(f"{cOrg}[i] No peer connected within 45s.{cRst}")
except Exception as e:
    print(f"{cRed}[!] Receiver error: {e}{cRst}")
finally: srv.close()
PY
        pause_any "Press any key to continue..."
        ;;
      S)
        printf '\n'
        prompt_target "Peer Receiver IP" "" || continue
        local peer="$PT_RESULT"
        python3 - "$peer" "$C_GREEN" "$C_CYAN" "$C_RED_BRIGHT" "$C_RESET" <<'PY'
import socket, sys, time
peer, cGrn, cCyn, cRed, cRst = sys.argv[1:]
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(5)
try:
    s.connect((peer, 52010))
    buf = b'\x00' * 65536; t0 = time.time()
    for _ in range(1024): s.sendall(buf)
    s.shutdown(socket.SHUT_WR); dt = max(time.time() - t0, 0.001)
    mbps = ((67108864 * 8) / 1e6) / dt; mbs = 64.0 / dt
    print(f"{cGrn}[:D] Streamed 64 MB to {cCyn}{peer}{cGrn} in {dt:.2f}s -> {mbps:.2f} Mbps ({mbs:.2f} MB/s){cRst}")
except Exception as e:
    print(f"{cRed}[!] Sender error: {e}{cRst}")
finally: s.close()
PY
        pause_any "Press any key to continue..."
        ;;
      J)
        printf '\n'
        prompt_target "LAN Jitter Target" "" || continue
        local jtgt="$PT_RESULT"
        printf '%sRunning 20-packet LAN jitter burst against %s%s%s...\n' "$C_PURPLE" "$C_CYAN" "$jtgt" "$C_RESET"
        ping -c 20 -i 0.05 "$jtgt" 2>/dev/null | awk -v s="$C_SUBHDR" -v g="$C_GREEN" -v c="$C_CYAN" -v r="$C_RESET" '
          /packet loss/{print s "Loss  : " c $0 r}
          /rtt|round-trip/{print s "Stats : " g $0 r}'
        pause_any "Press any key to continue..."
        ;;
    esac
  done
}

# ============================================================================
# [9] GPU & VRAM MONITOR (LINUX DRM / AMD SYSFS / NVIDIA-SMI)
# ============================================================================
mod_vram_monitor() {
  clear
  printf '%s=== [9] LINUX GPU & VRAM MONITOR ===%s\n\n' "$C_HEADER" "$C_RESET"
  local gpu_desc; gpu_desc=$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n 1 | sed 's/^[^:]*:[^:]*: //')
  printf '%sActive GPU : %s%s%s\n\n' "$C_SUBHDR" "$C_CYAN" "${gpu_desc:-Unknown}" "$C_RESET"
  local found=0
  for card in /sys/class/drm/card*/device; do
    if [[ -r "$card/mem_info_vram_total" && -r "$card/mem_info_vram_used" ]]; then
      local tot used pct
      tot=$(cat "$card/mem_info_vram_total"); used=$(cat "$card/mem_info_vram_used")
      pct=$(( tot > 0 ? (used * 100) / tot : 0 ))
      awk -v s="$C_SUBHDR" -v g="$C_GREEN" -v p="$C_PURPLE" -v r="$C_RESET" -v u="$used" -v t="$tot" -v pc="$pct" \
        'BEGIN{printf "%sDedicated VRAM : %s%.2f GB%s / %.2f GB (%d%%)%s\n", s, g, u/1073741824, p, t/1073741824, pc, r}'
      found=1
    fi
  done
  if (( found == 0 )) && command -v nvidia-smi >/dev/null 2>&1; then
    nvidia-smi --query-gpu=name,memory.used,memory.total,utilization.gpu --format=csv,noheader
    found=1
  fi
  (( found == 0 )) && printf '%s[i] Integrated/non-AMD-DRM GPU detected (per-process VRAM counters require AMD DRM or nvidia-smi).%s\n' "$C_ORANGE" "$C_RESET"
  pause_any
}

# ============================================================================
# [A] AI AGENT WATCHDOG (LOCAL, CLOUD & LAN SWEEP)
# ============================================================================
mod_ai_watchdog() {
  while true; do
    clear
    printf '%s=== [A] NovaNET x HALO - AI AGENT WATCHDOG (LINUX) ===%s\n\n' "$C_HEADER" "$C_RESET"
    printf '%s--- Active Local AI Port Listeners (ss -tulnp) ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    local listeners
    listeners=$(ss -tulnp 2>/dev/null | grep -E ':(11434|1234|9931|8080|8000|5000|5001|3000|8188|7860)\b' || true)
    if [[ -z "$listeners" ]]; then
      printf '%s[i] No local AI services listening on watched ports.%s\n' "$C_ORANGE" "$C_RESET"
    else
      printf '%s%s%s\n' "$C_CYAN" "$listeners" "$C_RESET"
    fi

    printf '\n%s--- Active Local AI & Agent Processes ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    local procs
    procs=$(ps -eo pid,comm,rss,pcpu --sort=-rss 2>/dev/null | grep -iE 'python|ollama|llama|lmstudio|comfy|halo|uvicorn|node|antigravity|claude|chatgpt|kobold|cursor' | head -n 12 || true)
    if [[ -z "$procs" ]]; then
      printf '%sNo AI runtime or agent processes currently running.%s\n' "$C_PURPLE" "$C_RESET"
    else
      printf '%s%-8s %-22s %-12s %s%s\n' "$C_SUBHDR" "PID" "Process" "RAM(MB)" "CPU%" "$C_RESET"
      echo "$procs" | awk -v p="$C_PURPLE" -v c="$C_CYAN" -v g="$C_GREEN" -v r="$C_RESET" \
        '{printf "%s%-8s %s%-22s %s%-12.1f %s%s%%%s\n", p, $1, c, $2, g, $3/1024.0, p, $4, r}'
    fi

    printf '\n%s--- Options ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%s[N] %sLAN Network AI Agent Sweep (Scan /24 LAN for Ollama/Qwen, Flux/ComfyUI, vLLM, HALO)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[R] %sRe-scan Local AI Watchdog%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[B] Back to main menu%s\n\n' "$C_PINK" "$C_RESET"
    printf '%sPress [N/R/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 wk; printf '\n'
    case "${wk^^}" in
      B) return 0 ;;
      R) continue ;;
      N)
        NOVANET_FAV_FILE="$FAV_FILE" C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_YEL="$C_YELLOW" C_ORG="$C_ORANGE" C_RST="$C_RESET" \
        python3 - <<'PY'
import json, os, re, socket, subprocess, time, urllib.request
from concurrent.futures import ThreadPoolExecutor

cSub, cPur, cCyn, cGrn, cYel, cOrg, cRst = [os.environ[k] for k in ('C_SUB','C_PUR','C_CYN','C_GRN','C_YEL','C_ORG','C_RST')]
ips = {'127.0.0.1'}
try:
    for ln in subprocess.check_output(['ip','-4','neigh','show'], text=True).splitlines():
        m = re.match(r'^(\d+\.\d+\.\d+\.\d+)', ln)
        if m and not m.group(1).endswith(('.0','.255')): ips.add(m.group(1))
except Exception: pass
ff = os.environ.get('NOVANET_FAV_FILE','')
if ff and os.path.isfile(ff):
    for ln in open(ff, encoding='utf-8', errors='ignore'):
        p = ln.strip().split('|')
        if p and re.match(r'^\d+\.\d+\.\d+\.\d+$', p[0]): ips.add(p[0])

ai_ports = [(11434,'Ollama (Qwen/LLM)'),(1234,'LM Studio'),(9931,'llama-server'),(8080,'llama.cpp/Web'),(8000,'vLLM/HALO'),(5000,'HALO/Flask'),(5001,'KoboldCPP'),(3000,'Open WebUI'),(8188,'ComfyUI (Flux)'),(7860,'Forge/A1111')]
tasks = [(ip, pt, sv) for ip in sorted(ips) for pt, sv in ai_ports]

def chk(t):
    ip, pt, sv = t
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.3)
    t0 = time.time()
    try:
        s.connect((ip, pt)); return (ip, pt, round((time.time()-t0)*1000,1), sv)
    except Exception: return None
    finally: s.close()

with ThreadPoolExecutor(max_workers=64) as ex:
    hits = [x for x in ex.map(chk, tasks) if x]

print(f"\n{cSub}--- LAN-Wide AI Agent Discovery ({len(ips)} Hosts Scanned) ---{cRst}\n")
if not hits:
    print(f"{cOrg}[i] No open LAN AI endpoints found (Run [3] Sweeper first to populate idle hosts).{cRst}")
else:
    print(f"{cSub}{'HostIP':<16} {'Port':<7} {'Latency':<9} {'AI Service':<20} Loaded Models / Info{cRst}")
    for ip, pt, ms, sv in hits:
        info = 'Service Active'
        try:
            if pt == 11434:
                d = json.loads(urllib.request.urlopen(f"http://{ip}:{pt}/api/ps", timeout=1.5).read())
                if d.get('models'): info = 'Loaded: ' + ', '.join(m['name'] for m in d['models'])
            elif pt == 8188:
                d = json.loads(urllib.request.urlopen(f"http://{ip}:{pt}/system_stats", timeout=1.5).read())
                if d.get('devices'): info = 'GPU: ' + d['devices'][0].get('name','Active')
            elif pt in (1234,9931,8080,8000,5000,5001):
                d = json.loads(urllib.request.urlopen(f"http://{ip}:{pt}/v1/models", timeout=1.5).read())
                if d.get('data'): info = 'Models: ' + ', '.join(m['id'] for m in d['data'][:3])
        except Exception: pass
        print(f"{cCyn}{ip:<16} {cYel}{pt:<7} {cGrn}{str(ms)+' ms':<9} {cPur}{sv:<20} {cGrn}{info}{cRst}")
PY
        pause_any "Press any key to continue..."
        ;;
    esac
  done
}

# ============================================================================
# [B] ADVANCED: FIREWALL & PORT CONSOLE (SS + ASYNC SWEEPER + LISTENER + UFW)
# ============================================================================
mod_port_console() {
  while true; do
    clear
    printf '%s=== [B] NovaNET FIREWALL & PORT CONSOLE (LINUX) ===%s\n\n' "$C_RED_DARK" "$C_RESET"
    printf '%s--- Active Listening TCP Sockets ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    ss -tlnp 2>/dev/null | head -n 25 | awk -v p="$C_PURPLE" -v r="$C_RESET" '{print p $0 r}'
    printf '\n%s--- Firewall & Port Actions ---%s\n\n' "$C_SUBHDR" "$C_RESET"
    printf '%s[S] %sAsync TCP Port Sweeper (Quick 33-port or Custom Range)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[L] %sInteractive Port Listener (TCP/UDP)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[O] %sOpen Port in UFW/iptables (Inbound)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[C] %sClose/Deny Port in UFW/iptables (Inbound)%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[R] %sRefresh%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[B] Back to main menu%s\n\n' "$C_PINK" "$C_RESET"
    printf '%sPress [S/L/O/C/R/B]: %s' "$C_INPUT" "$C_RESET"
    read -rsn1 pk; printf '\n'
    case "${pk^^}" in
      B) return 0 ;;
      R) continue ;;
      S)
        printf '\n'
        prompt_target "Sweep Target" "127.0.0.1" || continue
        local stgt="$PT_RESULT"
        printf '%s[1] %sQuick Service Sweep (33 common + AI ports)\n%s[2] %sCustom Port Range (e.g. 1-1024)\n%s[B] Cancel%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$C_SUBHDR" "$C_PURPLE" "$C_PINK" "$C_RESET"
        printf '%sPress [1/2/B]: %s' "$C_INPUT" "$C_RESET"; read -rsn1 sm; printf '\n'
        [[ "${sm^^}" == "B" ]] && continue
        local rng="QUICK"
        if [[ "$sm" == "2" ]]; then
          printf '%sEnter range START-END (default 1-1024): %s' "$C_INPUT" "$C_RESET"
          read -r rng; [[ -z "$rng" ]] && rng="1-1024"
        fi
        C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_RED="$C_RED_BRIGHT" C_ORG="$C_ORANGE" C_RST="$C_RESET" \
        python3 - "$stgt" "$rng" <<'PY'
import os, re, socket, sys, time
from concurrent.futures import ThreadPoolExecutor
tgt, rng = sys.argv[1], sys.argv[2]
cSub, cPur, cCyn, cGrn, cRed, cOrg, cRst = [os.environ[k] for k in ('C_SUB','C_PUR','C_CYN','C_GRN','C_RED','C_ORG','C_RST')]
svcs = {21:'FTP',22:'SSH',23:'Telnet',25:'SMTP',53:'DNS',80:'HTTP',110:'POP3',135:'MS-RPC',139:'NetBIOS',143:'IMAP',443:'HTTPS',445:'SMB',587:'SMTP-TLS',993:'IMAPS',995:'POP3S',1234:'LM Studio',1433:'MSSQL',3000:'Open WebUI',3306:'MySQL',3389:'RDP',5000:'HALO/Flask',5432:'PostgreSQL',5900:'VNC',7860:'Forge/A1111',8000:'vLLM',8080:'HTTP-Alt/llama',8188:'ComfyUI',8443:'HTTPS-Alt',9931:'llama-server',11434:'Ollama',25565:'Minecraft',27015:'Steam',27017:'MongoDB'}
if rng == 'QUICK': ports = sorted(svcs.keys())
else:
    m = re.match(r'^(\d+)-(\d+)$', rng)
    if not m: print(f"{cRed}[!] Invalid range.{cRst}"); sys.exit(1)
    a, b = int(m.group(1)), int(m.group(2))
    ports = list(range(max(1,a), min(65535,b)+1))[:2000]
def chk(p):
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(0.25); t0 = time.time()
    try: s.connect((tgt, p)); return (p, True, round((time.time()-t0)*1000, 1))
    except Exception: return (p, False, 0)
    finally: s.close()
with ThreadPoolExecutor(max_workers=64) as ex: res = list(ex.map(chk, ports))
hits = [r for r in res if r[1] or rng == 'QUICK']
print(f"\n{cSub}{'Port':<10} {'State':<10} {'Service':<18} ConnectTime{cRst}")
for p, ok, ms in hits:
    sc = cGrn if ok else cRed
    print(f"{cPur}{p:<10} {sc}{('OPEN' if ok else 'CLOSED'):<10} {cCyn}{svcs.get(p,'Custom'):<18} {cPur}{(str(ms)+' ms' if ok else '-')}{cRst}")
PY
        pause_any "Press any key to continue..."
        ;;
      L)
        printf '%sPort to listen on (default 4444): %s' "$C_INPUT" "$C_RESET"; read -r lp; [[ -z "$lp" ]] && lp="4444"
        lp=$(validate_port "$lp") || { print_err "Invalid port."; pause_any; continue; }
        printf '%sListening on 0.0.0.0:%s (TCP) - press Ctrl+C to stop...%s\n' "$C_SUBHDR" "$lp" "$C_RESET"
        nc -lvnp "$lp" 2>&1 || python3 -c "import socket; s=socket.socket(); s.setsockopt(1,2,1); s.bind(('0.0.0.0',$lp)); s.listen(5); print('Listening...'); c,a=s.accept(); print('Conn:',a,c.recv(512)); c.close(); s.close()"
        pause_any "Press any key to continue..."
        ;;
      O|C)
        printf '%sEnter port number (1-65535): %s' "$C_INPUT" "$C_RESET"; read -r fp
        fp=$(validate_port "$fp") || { print_err "Invalid port."; pause_any; continue; }
        local act="allow"; [[ "${pk^^}" == "C" ]] && act="deny"
        if command -v ufw >/dev/null 2>&1; then
          sudo ufw "$act" "$fp" && printf '%s[:D] UFW %s %s applied.%s\n' "$C_GREEN" "$act" "$fp" "$C_RESET" || print_err "UFW command failed."
        else
          local j="ACCEPT"; [[ "$act" == "deny" ]] && j="DROP"
          sudo iptables -I INPUT -p tcp --dport "$fp" -j "$j" && printf '%s[:D] iptables %s TCP %s applied.%s\n' "$C_GREEN" "$j" "$fp" "$C_RESET" || print_err "iptables failed."
        fi
        pause_any "Press any key to refresh..."
        ;;
    esac
  done
}

# ============================================================================
# [C] ADVANCED: RESTORE POINTS & ROLLBACK SECTOR
# ============================================================================
mod_restore_points() {
  clear
  printf '%s=== [C] NovaNET BACKUPS & SYSTEM RESTORATION (KALI) ===%s\n' "$C_RED_DARK" "$C_RESET"
  printf '%sVault: %s%s\n\n' "$C_PURPLE" "$BACKUP_DIR" "$C_RESET"
  ls -1d "$BACKUP_DIR"/RP_* 2>/dev/null | sort -r | nl -w2 -s') ' || printf '%sNo restore points yet.%s\n' "$C_PURPLE" "$C_RESET"
  printf '\n%s[C] %sCreate Snapshot (iptables + ip route + resolv.conf)\n%s[B] Back to main menu%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$C_PINK" "$C_RESET"
  printf '%sPress [C/B]: %s' "$C_INPUT" "$C_RESET"; read -rsn1 rk; printf '\n'
  if [[ "${rk^^}" == "C" ]]; then
    local rp="${BACKUP_DIR}/RP_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$rp"
    ip addr show > "$rp/ip_addr.txt" 2>/dev/null || true
    ip route show > "$rp/ip_route.txt" 2>/dev/null || true
    cp /etc/resolv.conf "$rp/resolv.conf" 2>/dev/null || true
    sudo iptables-save > "$rp/iptables.rules" 2>/dev/null || true
    printf '%s[:D] Saved Linux restore point to %s%s\n' "$C_GREEN" "$rp" "$C_RESET"
    pause_any
  fi
}

# ============================================================================
# [D] ADVANCED: RAW IPv4 PACKET SNIFFER (AF_PACKET / HOSTNAME RESOLUTION)
# ============================================================================
mod_packet_sniffer() {
  clear
  printf '%s=== [D] NovaNET RAW IPv4 PACKET SNIFFER (LINUX) ===%s\n\n' "$C_RED_DARK" "$C_RESET"
  if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    print_err "Raw socket capture on Linux requires root. Re-run with: sudo bash \"$0\""
    pause_any
    return 0
  fi
  printf '%sProtocol filter - [A] ALL, [T] TCP, [U] UDP, [I] ICMP, [B] Cancel: %s' "$C_INPUT" "$C_RESET"
  read -rsn1 pf; printf '\n'
  local proto="ALL"
  case "${pf^^}" in B) return 0 ;; T) proto="TCP" ;; U) proto="UDP" ;; I) proto="ICMP" ;; esac
  printf '%sFilter by IP, Hostname, or Port (Enter for all, B=Cancel): %s' "$C_INPUT" "$C_RESET"
  read -r hfilt; [[ "${hfilt^^}" == "B" ]] && return 0

  NOVANET_FAV_FILE="$FAV_FILE" NOVANET_SWEEP_CACHE="$SWEEP_CACHE" BACKUP_DIR="$BACKUP_DIR" \
  C_HDR="$C_RED_DARK" C_SUB="$C_SUBHDR" C_PUR="$C_PURPLE" C_CYN="$C_CYAN" C_GRN="$C_GREEN" C_ORG="$C_ORANGE" C_YEL="$C_YELLOW" C_PINK="$C_PINK" C_RST="$C_RESET" \
  python3 - "$proto" "$hfilt" <<'PY'
import datetime, os, select, socket, struct, subprocess, sys, termios, tty

pfilt, hfilt = sys.argv[1], sys.argv[2].lower()
cHdr, cSub, cPur, cCyn, cGrn, cOrg, cYel, cPink, cRst = [os.environ[k] for k in ('C_HDR','C_SUB','C_PUR','C_CYN','C_GRN','C_ORG','C_YEL','C_PINK','C_RST')]
nmap = {'127.0.0.1': 'localhost'}
try:
    for ln in subprocess.check_output(['ip','-4','-o','addr','show'], text=True).splitlines():
        import re
        m = re.search(r'inet (\d+\.\d+\.\d+\.\d+)/', ln)
        if m and m.group(1) != '127.0.0.1': nmap[m.group(1)] = socket.gethostname()
except Exception: pass
for path, idx_ip, idx_nm in [(os.environ.get('NOVANET_SWEEP_CACHE',''), 1, 3), (os.environ.get('NOVANET_FAV_FILE',''), 0, 1)]:
    if path and os.path.isfile(path):
        for ln in open(path, encoding='utf-8', errors='ignore'):
            p = ln.strip().split('|')
            if len(p) > max(idx_ip, idx_nm) and p[idx_ip] and p[idx_nm] not in ('','-','Recent','Unknown','Private (Random)'):
                nmap[p[idx_ip]] = p[idx_nm]

def fmt_ep(ip, port):
    known = ip in nmap
    hp = nmap[ip] if known else ip
    sfx = f":{port}" if port >= 0 else ""
    mx = 22 - len(sfx)
    if len(hp) > mx and mx > 3: hp = hp[:mx-1] + '~'
    return hp + sfx, known

s = socket.socket(socket.AF_PACKET, socket.SOCK_RAW, socket.ntohs(0x0003))
s.settimeout(0.2)
tty_f = open('/dev/tty', 'rb', buffering=0)
fd = tty_f.fileno(); old_t = termios.tcgetattr(fd)
paused = False; cap = 0; logs = []
def header():
    sys.stdout.write('\033[2J\033[H')
    print(f"{cHdr}=== [D] NovaNET LIVE PACKET SNIFFER (AF_PACKET) ==={cRst}")
    print(f"{cSub}Filter: {cCyn}{pfilt} {hfilt}{cSub}  |  Controls: [P] {cPur}Pause  {cSub}[C] {cPur}Clear  {cSub}[S] {cPur}Save  {cPink}[Q/B] Stop{cRst}\n")
    print(f"{cSub}{'Time':<10} {'Proto':<7} {'Source':<22} {'Destination':<22} {'Bytes':<7} Flags / Info{cRst}")
try:
    tty.setcbreak(fd); header()
    while True:
        if select.select([fd], [], [], 0)[0]:
            k = os.read(fd, 1).decode('ascii', 'ignore').upper()
            if k in ('Q','B','\x1b'): break
            if k == 'P': paused = not paused; print(f"{cYel}[*] {'PAUSED' if paused else 'RESUMED'}{cRst}")
            if k == 'C': header()
            if k == 'S':
                of = os.path.join(os.environ['BACKUP_DIR'], 'Sniff_' + datetime.datetime.now().strftime('%Y%m%d_%H%M%S') + '.txt')
                open(of, 'w').write('\n'.join(logs) + '\n')
                print(f"{cGrn}[:D] Saved {len(logs)} packets to {of}{cRst}")
        if paused: continue
        try: raw, _ = s.recvfrom(65535)
        except socket.timeout: continue
        if len(raw) < 34 or struct.unpack('!H', raw[12:14])[0] != 0x0800: continue
        ip_pkt = raw[14:]
        ihl = (ip_pkt[0] & 0x0F) * 4
        if len(ip_pkt) < ihl: continue
        ttl, pnum = ip_pkt[8], ip_pkt[9]
        pname = {6:'TCP', 17:'UDP', 1:'ICMP'}.get(pnum, f'IP:{pnum}')
        if pfilt != 'ALL' and pname != pfilt: continue
        sip, dip = socket.inet_ntoa(ip_pkt[12:16]), socket.inet_ntoa(ip_pkt[16:20])
        sp = dp = -1; info = f"TTL={ttl}"
        if pnum in (6, 17) and len(ip_pkt) >= ihl + 4:
            sp, dp = struct.unpack('!HH', ip_pkt[ihl:ihl+4])
            if pnum == 6 and len(ip_pkt) >= ihl + 14:
                fb = ip_pkt[ihl+13]
                fl = [n for b,n in [(2,'SYN'),(16,'ACK'),(1,'FIN'),(4,'RST'),(8,'PSH'),(32,'URG')] if fb & b]
                info = (f"[{','.join(fl)}] " if fl else "") + f"TTL={ttl}"
        elif pnum == 1 and len(ip_pkt) >= ihl + 2:
            info = f"{ {8:'Echo-Req',0:'Echo-Reply',3:'Unreach',11:'TTL-Exp'}.get(ip_pkt[ihl],'Type '+str(ip_pkt[ihl])) } (TTL={ttl})"
        sd, sk = fmt_ep(sip, sp); dd, dk = fmt_ep(dip, dp)
        if hfilt and not any(hfilt in x.lower() for x in (f"{sip}:{sp}", f"{dip}:{dp}", sd, dd)): continue
        cap += 1; ts = datetime.datetime.now().strftime('%H:%M:%S')
        pc = {'TCP':cCyn,'UDP':cGrn,'ICMP':cYel}.get(pname, cOrg)
        sc = cSub if sk else cPur; dc = cSub if dk else cPur
        if len(logs) < 5000: logs.append(f"{ts:<10} {pname:<7} {sd:<22} {dd:<22} {len(ip_pkt):<7} {info}")
        print(f"{cPur}{ts:<10} {pc}{pname:<7} {sc}{sd:<22} {dc}{dd:<22} {cOrg}{len(ip_pkt):<7} {cGrn}{info}{cRst}")
except KeyboardInterrupt:
    pass
finally:
    termios.tcsetattr(fd, termios.TCSADRAIN, old_t)
    tty_f.close(); s.close()
    print(f"\n{cOrg}[i] Sniffer stopped. Total packets captured: {cap}{cRst}")
PY
  pause_any
}

# ============================================================================
# MAIN MENU LOOP
# ============================================================================
while true; do
  clear
  printf '%s ███╗   ██╗   ██████╗   ██╗   ██╗   █████╗   ███╗   ██╗  ███████╗  ████████╗%s\n' "$C_PINK" "$C_RESET"
  printf '%s ████╗  ██║  ██╔═══██╗  ██║   ██║  ██╔══██╗  ████╗  ██║  ██╔════╝  ╚══██╔══╝%s\n' "$C_PINK" "$C_RESET"
  printf '%s ██╔██╗ ██║  ██║   ██║  ██║   ██║  ███████║  ██╔██╗ ██║  █████╗       ██║   %s\n' "$C_PINK" "$C_RESET"
  printf '%s ██║╚██╗██║  ██║   ██║  ╚██╗ ██╔╝  ██╔══██║  ██║╚██╗██║  ██╔══╝       ██║   %s\n' "$C_PINK" "$C_RESET"
  printf '%s ██║ ╚████║  ╚██████╔╝   ╚████╔╝   ██║  ██║  ██║ ╚████║  ███████╗     ██║   %s\n' "$C_PINK" "$C_RESET"
  printf '%s ╚═╝  ╚═══╝   ╚═════╝     ╚═══╝    ╚═╝  ╚═╝  ╚═╝  ╚═══╝  ╚══════╝     ╚═╝   %s\n' "$C_PINK" "$C_RESET"
  printf '%s --------------- Network Configuration / Diagnostic Toolbox ----------------%s\n\n' "$C_PINK" "$C_RESET"
  # DO NOT REMOVE THE LINE BELOW - CREDITS TO SUPERNOVA
  printf '%s - - - - - - - - - - - - - Developed by %sSuperNova%s - - - - - - - - - - - - -%s\n\n' "$C_PURPLE" "$C_RED_DARK" "$C_PURPLE" "$C_RESET"
  printf '%s %s%s\n\n' "$C_GREEN" "$VERSION" "$C_RESET"

  printf '%s----- Standard Options -----%s\n\n' "$C_SUBHDR" "$C_RESET"
  printf '%s[1] %sShow IP/MAC Info%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[2] %sShow Computer Specifications%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[3] %sNetwork Devices Sweeper%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[4] %sNetwork Troubleshooter & Diagnostic%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[5] %sNetwork Bandwidth Test%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[6] %sLive Network Latency Monitor%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"

  printf "%s----- Local AI Tools (V's HALO / LLM / Diffusion) -----%s\n\n" "$C_SUBHDR" "$C_RESET"
  printf '%s[7] %sAPI Latency, TTFT & Tok/s Probe%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[8] %sLAN Link Speed & NovaNET Throughput Checker%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[9] %sLinux GPU & VRAM Monitor%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  printf '%s[A] %sNovaNET x HALO - AI Agent Watchdog%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"

  if (( ADV_UNLOCKED == 1 )); then
    printf '\n%s--- Advanced Options (%sUSE AT YOUR OWN RISK%s) ---%s\n\n' "$C_SUBHDR" "$C_RED_BRIGHT" "$C_SUBHDR" "$C_RESET"
    printf '%s[B] %sNovaNET x Linux - Firewall & Port Configuration%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[C] %sNovaNET x Linux - Restoration & Rollback Sector%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
    printf '%s[D] %sNovaNET Packet Sniffer & IPv4 Header Inspector%s\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"
  fi
  printf '\n%s[0] %sExit%s\n\n' "$C_SUBHDR" "$C_PURPLE" "$C_RESET"

  if (( ADV_UNLOCKED == 0 )); then
    printf '%sPress a key to select: %s\n\n%s[i] TIP: Press H to enable advanced mode (run with sudo for [B]/[D])%s\033[2A\033[24G%s' \
      "$C_INPUT" "$C_RESET" "$C_DARK_GREY" "$C_RESET" "$C_INPUT"
  else
    printf '%sPress a key to select: ' "$C_INPUT"
  fi
  read -rsn1 mkey
  printf '%s\n' "$C_RESET"

  case "${mkey^^}" in
    0) clear; printf '%sExiting NovaNET...%s\n' "$C_PINK" "$C_RESET"; exit 0 ;;
    1) mod_ip_info ;;
    2) mod_comp_specs ;;
    3) mod_net_devices ;;
    4) mod_troubleshoot ;;
    5) mod_speed_test ;;
    6) mod_live_monitor ;;
    7) mod_ai_latency ;;
    8) mod_lan_speed ;;
    9) mod_vram_monitor ;;
    A) mod_ai_watchdog ;;
    H)
      printf '\n%s[!] Advanced mode exposes firewall, rollback, and raw packet capture. Unlock? [Y/N]: %s' "$C_YELLOW" "$C_RESET"
      read -rsn1 ak; printf '\n'
      [[ "${ak^^}" == "Y" ]] && ADV_UNLOCKED=1
      ;;
    B) (( ADV_UNLOCKED == 1 )) && mod_port_console ;;
    C) (( ADV_UNLOCKED == 1 )) && mod_restore_points ;;
    D) (( ADV_UNLOCKED == 1 )) && mod_packet_sniffer ;;
  esac
done
