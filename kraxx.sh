#!/usr/bin/env bash
# ============================================================
#  KraxxCrack v0.0.1
#  WiFi password cracker (100% simulated, 0% real)
#  Usage: ./kraxx.sh [--auto] [--fast] [--help] [--version]
# ============================================================

VERSION="0.0.1"
AUTO=0
FAST=0
TICK=0.02
BAR_W=24

# ------------------------------------------------------------
# ARGS
# ------------------------------------------------------------
for arg in "$@"; do
    case "$arg" in
        --auto|-a)    AUTO=1 ;;
        --fast|-f)    FAST=1; TICK=0 ;;
        --help|-h)
            echo "KraxxCrack v$VERSION"
            echo "  -a, --auto     no prompts, full demo run"
            echo "  -f, --fast     disable animation delays"
            echo "  -v, --version  print version"
            exit 0 ;;
        --version|-v) echo "KraxxCrack v$VERSION"; exit 0 ;;
        *) echo "Unknown option: $arg (try --help)"; exit 2 ;;
    esac
done

# ------------------------------------------------------------
# COLORS
# ------------------------------------------------------------
if [ -t 1 ]; then
    GREEN=$'\033[0;32m';  BGREEN=$'\033[1;92m'
    RED=$'\033[0;31m';    BRED=$'\033[1;91m'
    CYAN=$'\033[0;36m';   BCYAN=$'\033[1;96m'
    YELLOW=$'\033[1;33m'; BYELLOW=$'\033[1;93m'
    WHITE=$'\033[1;37m';  BWHITE=$'\033[1;97m'
    GRAY=$'\033[0;90m'
    MAGENTA=$'\033[0;35m'; BMAGENTA=$'\033[1;95m'
    NC=$'\033[0m'
    CURSOR_HIDE=$'\033[?25l'
    CURSOR_SHOW=$'\033[?25h'
else
    GREEN=; BGREEN=; RED=; BRED=; CYAN=; BCYAN=; YELLOW=; BYELLOW=
    WHITE=; BWHITE=; GRAY=; MAGENTA=; BMAGENTA=; NC=
    CURSOR_HIDE=; CURSOR_SHOW=
fi

# ------------------------------------------------------------
# TRAPS / CLEANUP
# ------------------------------------------------------------
cleanup() { printf '%b' "$CURSOR_SHOW"; }
trap cleanup EXIT
trap 'printf "\n${RED}[!] Interrupted.${NC}\n"; exit 130' INT TERM

nap() { [ "$FAST" -eq 1 ] && return 0; sleep "$1" 2>/dev/null || sleep 1; }

clear_screen() {
    if command -v tput >/dev/null 2>&1 && [ -t 1 ]; then tput clear; else printf '\033[2J\033[H'; fi
}

# ------------------------------------------------------------
# HELPERS
# ------------------------------------------------------------
rand_hex() {  # $1 = number of hex chars
    local n="$1" out="" i
    for ((i = 0; i < n; i++)); do out+=$(printf '%x' $((RANDOM % 16))); done
    printf '%s' "$out"
}

rand_mac() {
    printf '%02x:%02x:%02x:%02x:%02x:%02x' \
        $((RANDOM % 256)) $((RANDOM % 256)) $((RANDOM % 256)) \
        $((RANDOM % 256)) $((RANDOM % 256)) $((RANDOM % 256))
}

read_line() {  # $1 = varname
    local __v="$1" __in=""
    IFS= read -r __in || __in=""
    printf -v "$__v" '%s' "$__in"
}

type_out() {  # $1 = text, $2 = color
    local s="$1" c="${2:-$NC}" i
    if [ "$FAST" -eq 1 ] || [ ! -t 1 ]; then printf '%b%s%b\n' "$c" "$s" "$NC"; return; fi
    for ((i = 0; i < ${#s}; i++)); do
        printf '%s%s' "$c" "${s:$i:1}"
        sleep 0.008 2>/dev/null || true
    done
    printf '%b\n' "$NC"
}

# ------------------------------------------------------------
# UI PRIMITIVES
# ------------------------------------------------------------
line() { printf '%b\n' "${GRAY}  ├────────────────────────────────────────────────────┤${NC}"; }

bar() {  # $1 label  $2 color  $3 ticks
    local label="$1" color="$2" ticks="${3:-30}"
    local i pct filled empty bstr pad

    for ((i = 1; i <= ticks; i++)); do
        pct=$(( i * 100 / ticks ))
        filled=$(( i * BAR_W / ticks ))
        empty=$(( BAR_W - filled ))
        printf -v bstr '%*s' "$filled" ''
        bstr=${bstr// /#}
        printf -v pad '%*s' "$empty" ''
        printf '\r  %b%s%b %s[%s%s]%s %3d%%%b' \
            "$color" "$label" "$NC" "$GRAY" "$bstr" "$pad" "$NC" "$pct" "$NC"
        nap "$TICK"
    done

    printf -v bstr '%*s' "$BAR_W" ''
    bstr=${bstr// /#}
    printf '\r  %b%s%b %s[%s]%s 100%% %b[OK]%b   \n' \
        "$GREEN" "$label" "$NC" "$GRAY" "$bstr" "$NC" "$GREEN" "$NC"
}

spin() {  # $1 text  $2 seconds  $3 color
    local txt="$1" secs="$2" color="${3:-$CYAN}"
    local frames=('|' '/' '-' '\') i=0 ticks n
    [ "$FAST" -eq 1 ] && { printf '  %b[+]%b %s\n' "$GREEN" "$NC" "$txt"; return; }
    n=$(( secs * 25 ))
    for ((i = 0; i < n; i++)); do
        printf '\r  %b%s%b %s  ' "$color" "${frames[$((i % 4))]}" "$NC" "$txt"
        sleep 0.04 2>/dev/null || true
    done
    printf '\r  %b[+]%b %s%b\n' "$GREEN" "$NC" "$txt" "$NC"
}

kv() {  # $1 key  $2 value  $3 value color
    printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "$1" "${3:-$WHITE}" "$2" "$NC"
}

# ------------------------------------------------------------
# BANNER
# ------------------------------------------------------------
clear_screen
printf '%b' "$CURSOR_HIDE"

printf '%b' "$BCYAN"
cat <<'EOF'
   █  █ ███   ██  █  █ █  █  ███ ███   ██   ███ █  █
   █ █  █  █ █  █ █  █ █  █ █    █  █ █  █ █    █ █
   ██   ███  ████  ██   ██  █    ███  ████ █    ██
   █ █  █ █  █  █ █  █ █  █ █    █ █  █  █ █    █ █
   █  █ █  █ █  █ █  █ █  █  ███ █  █ █  █  ███ █  █
EOF
printf '%b' "$NC"
printf '%b\n' "${GRAY}                 v0.0.1${NC}"
printf '\n'
printf '%b\n' "${GRAY}      WiFi Security Emulation Terminal${NC}"
printf '%b\n\n' "${GRAY}      wlan0mon // monitor // injection ready${NC}"

# ------------------------------------------------------------
# START
# ------------------------------------------------------------
if [ "$AUTO" -eq 0 ] && [ -t 0 ]; then
    printf '%b' "${BYELLOW}[?] Start WiFi emulation? (Y/n): ${NC}"
    read_line choice
    case "$choice" in
        n|N) printf '%b\n' "${RED}[!] Aborted.${NC}"; exit 0 ;;
    esac
    printf '\n'
fi

# ------------------------------------------------------------
# STAGE 1 - ENGINE + ADAPTER
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[1/8] ENGINE INIT${NC}"
bar "loading core   " "$YELLOW" 26
bar "kernel modules " "$CYAN" 20
bar "aircrack suite " "$CYAN" 18
printf '\n'

CHIPSET="RTL8812AU"
DRIVER="rtl88xxau"
IFACE="wlan0mon"
MAC_ADDR=$(rand_mac)

printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "adapter" "$WHITE" "USB Realtek $CHIPSET" "$NC"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "driver" "$WHITE" "$DRIVER" "$NC"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "interface" "$WHITE" "$IFACE" "$NC"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "hw addr" "$WHITE" "$MAC_ADDR" "$NC"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "mode" "$BGREEN" "MONITOR" "$NC"
printf '\n'

spin "enabling monitor mode" 0.6 "$CYAN"
spin "spoofing MAC address" 0.5 "$CYAN"
spin "verifying injection" 0.5 "$CYAN"
printf '\n'

# ------------------------------------------------------------
# STAGE 2 - SCAN
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[2/8] NEIGHBORHOOD SCAN${NC}"
printf '  %b%-3s %-20s %-18s %-4s %-6s %s%b\n' \
    "$GRAY" "#" "ESSID" "BSSID" "CH" "PWR" "ENC" "$NC"
printf '  %b%s%b\n' "$GRAY" "────────────────────────────────────────────────────────────" "$NC"

ESSIDS=(
    "FritzBox_7590" "TP-LINK_A4C2" "HomeNet-5G" "Vodafone-1B9E"
    "SkyQ_Hub_2.4" "Orange-7F3A" "NETGEAR-58" "Unitymedia-4C1D"
    "KabelBox-9912" "ASUS_RT_AX88"
)
ENCS=("WPA2" "WPA2" "WPA2/WPA3" "WPA2" "WPA3" "WPA2" "WPA2" "WPA2")

AP_ESSID=(); AP_BSSID=(); AP_CH=(); AP_SIG=(); AP_ENC=()

for ((i = 0; i < 8; i++)); do
    idx=$((RANDOM % ${#ESSIDS[@]}))
    e="${ESSIDS[$idx]}"
    for ((j = 0; j < i; j++)); do
        [ "${AP_ESSID[$j]}" = "$e" ] && e="${e}_$((RANDOM % 90 + 10))"
    done
    AP_ESSID[$i]="$e"
    AP_BSSID[$i]=$(rand_mac)
    AP_CH[$i]=$(( (RANDOM % 13) + 1 ))
    AP_SIG[$i]=$(( -( (RANDOM % 55) + 32 ) ))
    AP_ENC[$i]="${ENCS[$((RANDOM % ${#ENCS[@]}))]}"

    sleep 0.06 2>/dev/null || true
    sigc="$GREEN"; [ "${AP_SIG[$i]}" -lt -70 ] && sigc="$YELLOW"
    [ "${AP_SIG[$i]}" -lt -82 ] && sigc="$RED"
    printf '  %b%-3s%b %-20s %b%s%b %-4s %b%4s%b %s\n' \
        "$GRAY" "$((i + 1))" "$NC" "$e" "$GRAY" "${AP_BSSID[$i]}" "$NC" \
        "${AP_CH[$i]}" "$sigc" "${AP_SIG[$i]}" "$NC" "${AP_ENC[$i]}"
done
printf '\n'

# ------------------------------------------------------------
# STAGE 3 - TARGET
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[3/8] TARGET SELECTION${NC}"

BEST=0
for ((i = 1; i < 8; i++)); do
    [ "${AP_SIG[$i]}" -gt "${AP_SIG[$BEST]}" ] && BEST=$i
done

if [ "$AUTO" -eq 0 ] && [ -t 0 ]; then
    printf '%b' "  ${BWHITE}select target [1-8, ENTER = $((BEST + 1))]: ${NC}"
    read_line sel
    if [[ "$sel" =~ ^[1-8]$ ]]; then BEST=$((sel - 1)); fi
fi

TARGET="${AP_ESSID[$BEST]}"
TBSSID="${AP_BSSID[$BEST]}"
TCH="${AP_CH[$BEST]}"
TSIG="${AP_SIG[$BEST]}"
TENC="${AP_ENC[$BEST]}"

printf '  %b[+]%b locked on %b%s%b (%s, ch %s, %s dBm)\n\n' \
    "$GREEN" "$NC" "$BYELLOW" "$TARGET" "$NC" "$TBSSID" "$TCH" "$TSIG"

spin "channel hopping to ch $TCH" 0.5 "$MAGENTA"

# ------------------------------------------------------------
# STAGE 4 - HANDSHAKE
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[4/8] HANDSHAKE CAPTURE${NC}"
spin "deauthing one client" 0.5 "$YELLOW"
spin "waiting for 4-way handshake" 0.6 "$YELLOW"

EAPOL=0
printf '  %b│%b %-13s ' "$CYAN" "$NC" "EAPOL frames"
for ((i = 0; i < 4; i++)); do
    printf '%bM%d%b ' "$GREEN" "$((i + 1))" "$NC"
    EAPOL=$((EAPOL + 1))
    nap 0.18
done
printf ' %b[CAPTURED]%b\n' "$BGREEN" "$NC"

HANDSHAKE_QUAL=$(( 72 + RANDOM % 28 ))
printf '  %b│%b %-13s %b%s%%%b %s\n' "$CYAN" "$NC" "quality" "$BGREEN" "$HANDSHAKE_QUAL" "$NC" \
    "$( [ "$HANDSHAKE_QUAL" -gt 90 ] && printf 'clean' || printf 'usable' )"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "saved" "$WHITE" "hs_${TARGET//[^A-Za-z0-9]/_}.cap" "$NC"
printf '\n'

# ------------------------------------------------------------
# STAGE 5 - PMKID + PIXIE DUST
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[5/8] KEY RECOVERY PATHS${NC}"

printf '  %b[PMKID]%b requesting association frame ...\n' "$BMAGENTA" "$NC"
spin "reading RSN information element" 0.5 "$MAGENTA"

PMKID=$(rand_hex 32)
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "pmkid" "$GRAY" "${PMKID:0:16}…${PMKID:24}" "$NC"
PMKID_OK=0
if [ $((RANDOM % 10)) -lt 7 ]; then
    PMKID_OK=1
    printf '  %b│%b %-13s %b[+] received%b\n' "$CYAN" "$NC" "status" "$GREEN" "$NC"
else
    printf '  %b│%b %-13s %b[-] no response (MFP)%b\n' "$CYAN" "$NC" "status" "$YELLOW" "$NC"
fi
printf '\n'

printf '  %b[PIXIE DUST]%b WPS 1.0 registration protocol\n' "$BMAGENTA" "$NC"
WPS_LOCKED=$((RANDOM % 2))
if [ "$WPS_LOCKED" -eq 1 ]; then
    printf '  %b│%b %-13s %b[-] locked, continuing anyway%b\n' "$CYAN" "$NC" "wps state" "$YELLOW" "$NC"
else
    printf '  %b│%b %-13s %b[+] unlocked%b\n' "$CYAN" "$NC" "wps state" "$GREEN" "$NC"
fi

spin "capturing M1 message" 0.4 "$MAGENTA"
spin "brute-forcing E-Hash1 / E-Hash2" 0.7 "$MAGENTA"
spin "reversing M3 checksum" 0.5 "$MAGENTA"

WPS_PIN=$(printf '%08d' $((RANDOM % 100000000)))
WPS_OK=$((RANDOM % 2))
if [ "$WPS_OK" -eq 1 ]; then
    printf '  %b│%b %-13s %b%s%b %b[RECOVERED]%b\n' "$CYAN" "$NC" "wps pin" "$BGREEN" "$WPS_PIN" "$NC" "$GREEN" "$NC"
else
    printf '  %b│%b %-13s %s %b[partial]%b\n' "$CYAN" "$NC" "wps pin" "$WPS_PIN" "$YELLOW" "$NC"
fi
printf '\n'

# ------------------------------------------------------------
# STAGE 6 - KRAXXPASS
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[6/8] KRAXXPASS WORDLIST GENERATOR${NC}"
printf '  %b│%b %-13s %s\n' "$CYAN" "$NC" "engine" "kraxxpass 0.4 (by KraxxCrack)"
printf '  %b│%b %-13s %s\n' "$CYAN" "$NC" "rules" "best64 + leet + append-digits"

spin "harvesting ISP default patterns" 0.5 "$CYAN"
spin "expanding masks" 0.5 "$CYAN"

KEYSIZE=$(( 420000 + RANDOM % 900000 ))
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "candidates" "$WHITE" "$(printf "%'d" "$KEYSIZE" 2>/dev/null || printf '%d' "$KEYSIZE")" "$NC"
printf '  %b│%b %-13s %s\n' "$CYAN" "$NC" "sample" "Home2024!, Fiber77#, Link1988\$"
printf '\n'

# ------------------------------------------------------------
# STAGE 7 - DICTIONARY ATTACK
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[7/8] DICTIONARY ATTACK${NC}"

CANDIDATES=(
    "admin123" "password1" "Home2023!" "Fritz!7490" "Vodafone2022"
    "SkyBroadband1" "welcome123" "TpLink@2021" "NETGEAR88" "Kabel12!"
    "Summer2024" "Router#123" "unitymedia1" "internet2020" "gast1234"
)
for ((i = 0; i < 6; i++)); do
    w="${ESSIDS[$((RANDOM % ${#ESSIDS[@]}))]}"
    CANDIDATES+=("${w}$((RANDOM % 9000 + 1000))")
done

TRIES=0
HIT=$(( 6 + RANDOM % 8 ))
DICT_HIT=0

for ((i = 0; i < ${#CANDIDATES[@]}; i++)); do
    TRIES=$((TRIES + 1240 + RANDOM % 4200))
    kps=$(( 2400 + RANDOM % 7600 ))
    printf '\r  %b%s%b  %b│%b tried %b%d%b  %b│%b %b%d k/s%b      ' \
        "$GRAY" "candidate" "$NC" "$CYAN" "$NC" "$WHITE" "$TRIES" "$NC" \
        "$CYAN" "$NC" "$YELLOW" "$kps" "$NC"
    nap 0.16

    if [ "$i" -eq "$HIT" ]; then
        printf '\n  %b[+]%b %bMATCH%b on %b%s%b\n\n' "$GREEN" "$NC" "$BGREEN" "$NC" "$BWHITE" "${CANDIDATES[$i]}" "$NC"
        DICT_HIT=1
        break
    fi
done

if [ "$DICT_HIT" -eq 0 ]; then
    printf '\n  %b[-]%b no hit in dictionary\n\n' "$YELLOW" "$NC"
fi

# ------------------------------------------------------------
# STAGE 8 - RECOVERY
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[8/8] KEY RECOVERY${NC}"

WORDS=(
    "Nova" "Fiber" "Orion" "Atlas" "Vertex" "Zenith" "Comet" "Pulse"
    "Rocket" "Cobalt" "Ember" "Luna" "Nexus" "Onyx" "Quartz" "Rift"
    "Sable" "Tide" "Vault" "Wisp" "Zephyr" "Delta" "Helix" "Lumen"
)
SYMBOLS=("!" "@" "#" "\$" "%" "&" "*" "?")

leet() {
    local s="$1"
    s=${s//a/@}; s=${s//e/3}; s=${s//i/1}
    s=${s//o/0}; s=${s//s/\$}; s=${s//t/7}
    printf '%s' "$s"
}

W1="${WORDS[$((RANDOM % ${#WORDS[@]}))]}"
W2=$(leet "${WORDS[$((RANDOM % ${#WORDS[@]}))]}")
NUM=$((RANDOM % 90 + 10))
SYM="${SYMBOLS[$((RANDOM % ${#SYMBOLS[@]}))]}"
PASS="${W1}${W2}${SYM}${NUM}"

bar "resolving PSK   " "$MAGENTA" 30
bar "validating MIC  " "$GREEN" 26
printf '\n'

# ------------------------------------------------------------
# VERIFY
# ------------------------------------------------------------
printf '%b\n' "${BCYAN}[*] VERIFICATION${NC}"

if command -v md5sum >/dev/null 2>&1; then
    H=$(printf '%s' "$PASS" | md5sum | cut -d' ' -f1)
elif command -v md5 >/dev/null 2>&1; then
    H=$(printf '%s' "$PASS" | md5 -q)
else
    H=$(printf '%04x%04x%04x%04x%04x%04x%04x%04x' \
        $RANDOM $RANDOM $RANDOM $RANDOM $RANDOM $RANDOM $RANDOM $RANDOM)
fi

printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "pmk" "$GRAY" "${H:0:16}…${H:24}" "$NC"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "eapol mic" "$GRAY" "${H:8:16}" "$NC"
printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "ptk" "$GRAY" "${H:0:8}…${H:16:8}" "$NC"

if [ "${PMKID_OK:-0}" -eq 1 ]; then
    printf '  %b│%b %-13s %b%s%b\n' "$CYAN" "$NC" "pmkid cmp" "$GRAY" "${PMKID:0:16}…${PMKID:24}" "$NC"
    printf '  %b│%b %-13s %b[IDENTICAL]%b\n' "$CYAN" "$NC" "pmkid result" "$BGREEN" "$NC"
fi
printf '  %b│%b %-13s %b[IDENTICAL]%b\n' "$CYAN" "$NC" "mic result" "$BGREEN" "$NC"
printf '\n'

# ------------------------------------------------------------
# RESULT
# ------------------------------------------------------------
CONF_INT=$(( 8700 + RANDOM % 1300 ))
CONF="${CONF_INT:0:2}.${CONF_INT:2}"
REAL_TRIES=$(( TRIES + 3000 + RANDOM % 40000 ))
ELAPSED=$(printf '%02d:%02d' $((RANDOM % 4 + 1)) $((RANDOM % 60)))

sleep 0.4 2>/dev/null || true

printf '%b' "$BGREEN"
cat <<'EOF'
   ╔════════════════════════════════════════════════════╗
   ║                 KEY  RECOVERED                     ║
   ╚════════════════════════════════════════════════════╝
EOF
printf '%b\n' "$NC"

printf '  %b┌──────────────────────────────────────────────────┐%b\n' "$CYAN" "$NC"
kv "ESSID"       "$TARGET"  "$BYELLOW"
kv "BSSID"       "$TBSSID"  "$WHITE"
kv "channel"     "$TCH"     "$WHITE"
kv "encryption"  "$TENC"    "$WHITE"
kv "method"      "PMKID > PixieDust > KraxxPass" "$GRAY"
kv "candidates"  "$REAL_TRIES" "$WHITE"
kv "elapsed"     "$ELAPSED" "$WHITE"
kv "confidence"  "$CONF%"   "$BGREEN"
line
kv "PASSWORD"    "$PASS"    "$BGREEN"
printf '  %b└──────────────────────────────────────────────────┘%b\n\n' "$CYAN" "$NC"

type_out "  [+] target compromised — key verified against captured MIC" "$GREEN"
printf '\n'

printf '%b\n' "${GRAY}  Simulated output. Nothing was actually cracked.${NC}"
printf '%b\n' "${GRAY}  KraxxCrack v$VERSION — PMKID / PixieDust / KraxxPass${NC}"
printf '\n'
printf '%b' "${BCYAN}~/kraxx.sh \$ ${NC}"
[ "$AUTO" -eq 1 ] && printf '\n'
