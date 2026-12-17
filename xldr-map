
#!/usr/bin/env bash
# xldr-map - Cross-platform OSINT and authorized security CLI
# Version 1.4.0

set -u
umask 077

APP="xldr-map"
VERSION="1.4.0"

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/$APP"
STATE_FILE="$CONFIG_DIR/last-target"
REPORT_DIR="$HOME/xldr-map-reports"

mkdir -p "$CONFIG_DIR" "$REPORT_DIR" || exit 1

REPORT="$REPORT_DIR/run_$(date '+%Y%m%d_%H%M%S').log"

export PATH="$HOME/.local/bin:$PATH"

if [[ -n "${PREFIX:-}" ]]; then
    export PATH="$PREFIX/bin:$PATH"
fi

PYTHON_BIN="$(command -v python3 || command -v python || true)"

if [[ -t 1 ]]; then
    C_CYAN='\033[0;36m'
    C_GREEN='\033[0;32m'
    C_YELLOW='\033[1;33m'
    C_RED='\033[0;31m'
    C_RESET='\033[0m'
else
    C_CYAN=''
    C_GREEN=''
    C_YELLOW=''
    C_RED=''
    C_RESET=''
fi

TARGET=""
PORT="22"
USERNAME=""
OSINT_USERNAME=""
EMAIL=""
WORDLIST=""
HASHES_FILE=""
HASH_MODE=""
SERVICE="ssh"
DOMAIN=""
IMPACKET_TOOL=""
IMPACKET_ARGS=()
ACTIONS=()

TARGET_WAS_SET=0
PORT_WAS_SET=0

# --------------------------------------------------
# OUTPUT FUNCTIONS
# --------------------------------------------------

log() {
    printf '%b\n' "$*" | tee -a "$REPORT"
}

fail() {
    log "${C_RED}Error:${C_RESET} $*"
    exit 2
}

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || {
        log "${C_YELLOW}Missing dependency:${C_RESET} $1"
        return 1
    }
}

RULE="------------------------------------------------------------"

section() {
    log ""
    log "${C_CYAN}${RULE}${C_RESET}"
    log "${C_CYAN}  $*${C_RESET}"
    log "${C_CYAN}${RULE}${C_RESET}"
}

subsection() {
    log ""
    log "  $*"
    log "  ${RULE:0:42}"
}

info() {
    log "  [>] $*"
}

ok() {
    log "  [OK] $*"
}

warn() {
    log "  [!] $*"
}

kv() {
    printf '  %-16s %s\n' "$1" "$2" | tee -a "$REPORT"
}

strip_ansi() {
    sed -E $'s/\033\[[0-9;]*[[:alpha:]]//g'
}

expand_path() {
    local value="$1"
    value="${value/#\~/$HOME}"
    printf '%s' "$value"
}

# --------------------------------------------------
# SAVED SESSION
# --------------------------------------------------

load_state() {
    [[ -f "$STATE_FILE" ]] || return 0

    while IFS='=' read -r key value; do
        case "$key" in
            target)
                [[ -n "$TARGET" ]] || TARGET="$value"
                ;;
            port)
                [[ "$PORT_WAS_SET" -eq 0 ]] && PORT="$value"
                ;;
            username)
                [[ -n "$USERNAME" ]] || USERNAME="$value"
                ;;
        esac
    done < "$STATE_FILE"
}

save_state() {
    local tmp="$STATE_FILE.tmp"

    {
        printf 'target=%s\n' "$TARGET"
        printf 'port=%s\n' "$PORT"
        printf 'username=%s\n' "$USERNAME"
    } > "$tmp" && mv "$tmp" "$STATE_FILE"

    chmod 600 "$STATE_FILE" 2>/dev/null || true
}

# --------------------------------------------------
# VALIDATION
# --------------------------------------------------

valid_port() {
    [[ "$1" =~ ^[0-9]{1,5}$ ]] &&
    (( 10#$1 >= 1 && 10#$1 <= 65535 ))
}

valid_user() {
    [[ "$1" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]{0,63}$ ]]
}

valid_host() {
    [[ -n "$1" &&
       "$1" != -* &&
       "$1" != *[!A-Za-z0-9.:%_-]* &&
       "$1" != *..* ]]
}

valid_domain() {
    [[ "$1" =~ ^([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$ ]]
}

valid_osint_username() {
    [[ "$1" =~ ^[A-Za-z0-9_.-]{1,64}$ ]]
}

valid_email() {
    [[ "$1" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,63}$ ]]
}

is_private_ip() {
    [[ -n "$PYTHON_BIN" ]] || return 1

    "$PYTHON_BIN" - "$1" <<'PY' >/dev/null 2>&1
import ipaddress
import sys

try:
    address = ipaddress.ip_address(sys.argv[1])

    networks = [
        ipaddress.ip_network("10.0.0.0/8"),
        ipaddress.ip_network("172.16.0.0/12"),
        ipaddress.ip_network("192.168.0.0/16"),
        ipaddress.ip_network("fc00::/7")
    ]

    raise SystemExit(
        0 if any(address in network for network in networks) else 1
    )
except ValueError:
    raise SystemExit(1)
PY
}

is_global_ip() {
    [[ -n "$PYTHON_BIN" ]] || return 1

    "$PYTHON_BIN" - "$1" <<'PY' >/dev/null 2>&1
import ipaddress
import sys

try:
    raise SystemExit(
        0 if ipaddress.ip_address(sys.argv[1]).is_global else 1
    )
except ValueError:
    raise SystemExit(1)
PY
}

confirm_authorized() {
    local answer

    printf '%b' "${C_YELLOW}Confirm you own this system/network or have explicit permission. Type AUTHORIZED: ${C_RESET}"

    read -r answer

    [[ "$answer" == "AUTHORIZED" ]]
}

# --------------------------------------------------
# HELP
# --------------------------------------------------

usage() {
    cat <<'HELP'
xldr-map - Cross-platform OSINT and authorized security CLI

USAGE
  xldr-map [options] [actions]

TARGET / SESSION
  -i [IP/HOST]       Set target or reuse saved target
  -p [PORT]          Set port or reuse saved port
  -u USERNAME        Username for OSINT, SSH, and lab actions
  -e EMAIL           Email address for public research
  -w USERNAME        Legacy username alias
  -f FILE            Wordlist path

ACTIONS
  --os               Online-footprint investigation
  -ss                Interactive SSH connection
  -hY                Hydra private-lab testing
  -hC                Local Hashcat audit
  -P                 Impacket installation check
  -P TOOL -- ARGS    Run supported Impacket tool
  -sL                Sherlock username search
  -g                 Approximate public IP geolocation
  -n                 Authorized private-network Nmap scan
  -I                 Local network interfaces
  -l                 Local listening ports
  -d DOMAIN          Passive domain investigation

TOOL OPTIONS
  --service NAME     Hydra service (default: ssh)
  --hashes FILE      Local hash file
  --hash-mode MODE   Hashcat mode

OTHER
  --version          Show version
  -h, --help         Show help

EXAMPLES

  Username and email investigation:
  xldr-map -u myusername -e me@example.com --os

  Username investigation:
  xldr-map -u myusername --os

  Save an SSH session:
  xldr-map -i bandit.labs.overthewire.org -p 2220 -u bandit0

  Reuse saved SSH settings:
  xldr-map -ss -i -p

  Direct SSH connection:
  xldr-map -i bandit.labs.overthewire.org -p 2220 -u bandit0 -ss

  Local hash audit:
  xldr-map -hC --hashes ./myhashes.txt --hash-mode 0 -f ~/rockyou.txt

  Private lab Hydra test:
  xldr-map -i 192.168.1.25 -p 22 -u testuser -f ~/rockyou.txt -hY

  Impacket:
  xldr-map -P smbclient -- -h

SESSION MEMORY
  Saved target, port, and username are stored under:
  ~/.config/xldr-map/

ONLINE FOOTPRINT
  Searches publicly indexed pages for supplied usernames and emails.
  Sherlock can be used for additional public profile discovery.
  Have I Been Pwned integration requires an API key.

REPORTS
  Reports are saved in:
  ~/xldr-map-reports/

Optional tools must be installed separately.
HELP
}

show_banner() {
    log "${C_CYAN}xldr-map ${VERSION}${C_RESET}"
    log "OSINT and authorized security toolkit"
    log "$RULE"
    kv "Report" "$REPORT"
}

# --------------------------------------------------
# LOCAL NETWORK
# --------------------------------------------------

local_interfaces() {
    section "LOCAL NETWORK INTERFACES AND ROUTES"

    if command -v ip >/dev/null 2>&1; then
        ip -brief address 2>&1 | tee -a "$REPORT"
        ip route 2>&1 | tee -a "$REPORT"
    else
        log "Install iproute2 using your package manager."
    fi
}

local_listeners() {
    section "LOCAL LISTENING PORTS"

    if command -v ss >/dev/null 2>&1; then
        ss -tuln 2>&1 | tee -a "$REPORT"
    elif command -v netstat >/dev/null 2>&1; then
        netstat -tuln 2>&1 | tee -a "$REPORT"
    else
        log "Install iproute2 or net-tools."
    fi
}

# --------------------------------------------------
# IP GEOLOCATION
# --------------------------------------------------

geo_lookup() {
    local body

    [[ -n "$TARGET" ]] || fail "Set an IP with -i first."

    is_global_ip "$TARGET" ||
        fail "-g requires a globally routable IP address."

    need_cmd curl || return

    section "APPROXIMATE IP LOCATION — $TARGET"

    log "This is network-level location data, not a person's precise location."

    body="$(curl -fsSL --max-time 20 \
        "https://ipwho.is/${TARGET}" 2>>"$REPORT")" ||
    {
        log "Geolocation provider unavailable."
        return
    }

    if command -v jq >/dev/null 2>&1; then
        printf '%s\n' "$body" |
        jq '{
            success,
            ip,
            type,
            continent,
            country,
            region,
            city,
            latitude,
            longitude,
            connection: {
                isp: .connection.isp,
                org: .connection.org,
                asn: .connection.asn
            }
        }' 2>&1 | tee -a "$REPORT"
    else
        printf '%s\n' "$body" | tee -a "$REPORT"
    fi
}

# --------------------------------------------------
# PASSIVE DOMAIN INVESTIGATION
# --------------------------------------------------

passive_domain_lookup() {
    local certs

    [[ -n "$DOMAIN" ]] || fail "Use -d example.com."
    valid_domain "$DOMAIN" || fail "Invalid domain."

    section "PASSIVE DOMAIN RESEARCH — $DOMAIN"

    if command -v whois >/dev/null 2>&1; then
        whois "$DOMAIN" 2>&1 | tee -a "$REPORT"
    else
        log "WHOIS unavailable."
    fi

    if command -v dig >/dev/null 2>&1; then
        for rr in A AAAA MX NS TXT; do
            log "-- DNS $rr --"
            dig +time=3 +tries=1 "$DOMAIN" "$rr" +noall +answer \
                2>&1 | tee -a "$REPORT"
        done
    else
        log "dig unavailable."
    fi

    if command -v curl >/dev/null 2>&1 &&
       command -v jq >/dev/null 2>&1; then

        log "-- Public Certificate Transparency names --"

        certs="$(curl -fsSL --max-time 25 \
            "https://crt.sh/?q=%25.${DOMAIN}&output=json" \
            2>>"$REPORT" || true)"

        if [[ -n "$certs" ]]; then
            printf '%s' "$certs" |
                jq -r '.[].name_value // empty' 2>/dev/null |
                tr '\r' '\n' |
                sort -fu |
                tee -a "$REPORT"
        else
            log "No results returned or provider unavailable."
        fi
    else
        log "Install curl and jq for certificate information."
    fi

    log "Passive public records only; no active web scan was performed."
}

# --------------------------------------------------
# SHERLOCK
# --------------------------------------------------

sherlock_one() {
    local lookup_user="$1"
    local tmp clean matches rc

    tmp="$(mktemp "${TMPDIR:-/tmp}/xldr-map-sherlock.XXXXXX")" ||
    {
        warn "Could not create Sherlock temporary file."
        return
    }

    info "Checking public profile sites for: $lookup_user"

    if sherlock "$lookup_user" --print-found >"$tmp" 2>&1; then
        rc=0
    else
        rc=$?
    fi

    cat "$tmp" >> "$REPORT"

    clean="$(mktemp "${TMPDIR:-/tmp}/xldr-map-clean.XXXXXX")" ||
        clean=""

    if [[ -n "$clean" ]]; then
        strip_ansi < "$tmp" > "$clean"

        matches="$(grep -E '^[[:space:]]*\[\+\]' "$clean" || true)"

        if [[ -n "$matches" ]]; then
            ok "Public profile matches reported by Sherlock:"

            while IFS= read -r line; do
                log "      ${line#"${line%%[![:space:]]*}"}"
            done <<< "$matches"

        elif (( rc == 0 )); then
            ok "Sherlock reported no matching public profiles."

        else
            warn "Sherlock exited with status $rc."
            info "Details are saved in the run report."
        fi

        rm -f "$clean"
    else
        warn "Could not format Sherlock output."
    fi

    rm -f "$tmp"
}

sherlock_lookup() {
    local lookup_user="${OSINT_USERNAME:-$USERNAME}"

    [[ -n "$lookup_user" ]] ||
        read -r -p "Public username: " lookup_user

    need_cmd sherlock ||
    {
        warn "Sherlock is not installed."
        info "Optional install: pipx install sherlock-project"
        return
    }

    section "SHERLOCK — PUBLIC USERNAME SEARCH"

    [[ "$lookup_user" =~ ^[A-Za-z0-9_.-]{1,30}$ ]] ||
        fail "Username must contain 1-30 letters, numbers, dots, underscores, or hyphens."

    sherlock_one "$lookup_user"

    warn "A profile match does not prove identity or account ownership."
}

# --------------------------------------------------
# PUBLIC WEB SEARCH
# --------------------------------------------------

public_web_search() {
    local label="$1"
    local identifier="$2"
    local query encoded html tmp

    query="\"${identifier}\""

    [[ -n "$PYTHON_BIN" ]] ||
    {
        warn "Python 3 is required for URL encoding."
        return
    }

    encoded="$("$PYTHON_BIN" -c \
        'import sys; from urllib.parse import quote_plus; print(quote_plus(sys.argv[1]))' \
        "$query" 2>/dev/null)" ||
    {
        warn "Could not encode search query."
        return
    }

    subsection "PUBLIC WEB SEARCH — $label"
    kv "Search term" "$identifier"

    need_cmd curl || return

    info "Querying DuckDuckGo..."

    html="$(curl -fsSL --compressed --max-time 25 \
        -A 'Mozilla/5.0 (compatible; xldr-map/1.4.0)' \
        "https://html.duckduckgo.com/html/?q=${encoded}" \
        2>>"$REPORT" || true)"

    if [[ -z "$html" ]]; then
        warn "Search results could not be retrieved."
        info "Manual search: https://duckduckgo.com/?q=${encoded}"
        return
    fi

    tmp="$(mktemp "${TMPDIR:-/tmp}/xldr-map-search.XXXXXX")" ||
    {
        warn "Could not create search temporary file."
        return
    }

    printf '%s' "$html" |
    "$PYTHON_BIN" -c '
import sys
from html.parser import HTMLParser
from urllib.parse import urlparse, parse_qs

class Results(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.items = []
        self.active = None
        self.active_tag = None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = a.get("class", "").split()

        if tag == "a" and "result__a" in classes:
            self.items.append({
                "title": "",
                "url": a.get("href", ""),
                "snippet": ""
            })
            self.active = "title"
            self.active_tag = "a"

        elif self.items and "result__snippet" in classes:
            self.active = "snippet"
            self.active_tag = tag

    def handle_data(self, data):
        if self.active and self.items:
            self.items[-1][self.active] += data

    def handle_endtag(self, tag):
        if self.active and tag == self.active_tag:
            self.active = None
            self.active_tag = None

p = Results()
p.feed(sys.stdin.read())

if not p.items:
    print("  No results could be parsed. The provider may have changed its page.")
else:
    print(f"  Results returned: {min(len(p.items), 8)} (up to 8 shown)")

    for i, item in enumerate(p.items[:8], 1):
        url = item["url"]

        if url.startswith("//"):
            url = "https:" + url

        q = parse_qs(urlparse(url).query)
        url = q.get("uddg", [url])[0]

        title = " ".join(item["title"].split()) or "(untitled result)"
        snippet = " ".join(item["snippet"].split())

        print(f"\n  {i:02d}. {title}")
        print(f"      {url}")

        if snippet:
            print(f"      {snippet[:260]}")
' > "$tmp" 2>>"$REPORT"

    cat "$tmp" | tee -a "$REPORT"

    rm -f "$tmp"
}

# --------------------------------------------------
# HAVE I BEEN PWNED
# --------------------------------------------------

hibp_email_check() {
    local encoded tmp status count

    subsection "BREACH DATABASE — HAVE I BEEN PWNED"

    [[ -n "${HIBP_API_KEY:-}" ]] ||
    {
        warn "Skipped: no HIBP_API_KEY is configured."
        return
    }

    need_cmd curl || return

    encoded="$("$PYTHON_BIN" -c \
        'import sys; from urllib.parse import quote; print(quote(sys.argv[1], safe=""))' \
        "$EMAIL" 2>/dev/null)" || return

    tmp="$(mktemp "${TMPDIR:-/tmp}/xldr-map-hibp.XXXXXX")" || return

    info "Checking supplied email against HIBP records..."

    status="$(curl -sS --max-time 25 \
        -o "$tmp" \
        -w '%{http_code}' \
        -H "hibp-api-key: ${HIBP_API_KEY}" \
        -H 'user-agent: xldr-map/1.4.0' \
        "https://haveibeenpwned.com/api/v3/breachedaccount/${encoded}?truncateResponse=false" \
        2>>"$REPORT" || true)"

    case "$status" in
        200)
            count="$(jq 'length' "$tmp" 2>/dev/null || echo '?')"
            ok "HIBP returned ${count} breach record(s)."

            if command -v jq >/dev/null 2>&1; then
                jq -r '.[] |
                    "  - " + (.Name // "Unknown") +
                    " | " + (.BreachDate // "date unknown") +
                    " | " + ((.DataClasses // []) | join(", "))' \
                    "$tmp" 2>/dev/null | tee -a "$REPORT"
            else
                cat "$tmp" >> "$REPORT"
            fi
            ;;
        404)
            ok "HIBP returned no breach records."
            ;;
        401|403)
            warn "HIBP rejected the API key."
            ;;
        429)
            warn "HIBP rate limit reached."
            ;;
        *)
            warn "HIBP lookup unavailable (HTTP ${status:-unknown})."
            ;;
    esac

    rm -f "$tmp"
}

# --------------------------------------------------
# ONLINE FOOTPRINT INVESTIGATION
# --------------------------------------------------

osint_lookup() {
    [[ -n "$OSINT_USERNAME" || -n "$EMAIL" ]] ||
        fail "Use -u USERNAME and/or -e EMAIL with --os."

    if [[ -n "$OSINT_USERNAME" ]]; then
        valid_osint_username "$OSINT_USERNAME" ||
            fail "Invalid username format."
    fi

    if [[ -n "$EMAIL" ]]; then
        valid_email "$EMAIL" ||
            fail "Invalid email format."
    fi

    section "ONLINE FOOTPRINT INVESTIGATION"

    log "  Scope: public search results and optional breach notifications."
    log "  Private accounts and the entire internet cannot be searched."

    subsection "INPUT SUMMARY"

    [[ -z "$OSINT_USERNAME" ]] ||
        kv "Username" "$OSINT_USERNAME"

    [[ -z "$EMAIL" ]] ||
        kv "Email" "$EMAIL"

    if [[ -n "$OSINT_USERNAME" ]]; then
        public_web_search "USERNAME" "$OSINT_USERNAME"

        subsection "USERNAME PROFILE DISCOVERY"

        if command -v sherlock >/dev/null 2>&1; then
            sherlock_one "$OSINT_USERNAME"
        else
            warn "Sherlock is not installed."
        fi
    fi

    if [[ -n "$EMAIL" ]]; then
        public_web_search "EMAIL" "$EMAIL"
        hibp_email_check
    fi

    section "INVESTIGATION SUMMARY"

    [[ -z "$OSINT_USERNAME" ]] ||
        ok "Username checked: $OSINT_USERNAME"

    [[ -z "$EMAIL" ]] ||
        ok "Email checked against public search results"

    if [[ -n "$EMAIL" && -z "${HIBP_API_KEY:-}" ]]; then
        warn "HIBP check skipped because no API key is configured."
    fi

    log "  Review matches manually; similar identifiers may belong to different people."
    kv "Saved report" "$REPORT"
}

# --------------------------------------------------
# SSH
# --------------------------------------------------

ssh_connect() {
    [[ -n "$TARGET" ]] || fail "Set a host/IP with -i."

    valid_host "$TARGET" || fail "Invalid host/IP."
    valid_port "$PORT" || fail "Invalid port."

    [[ -n "$USERNAME" ]] ||
        read -r -p "SSH username: " USERNAME

    valid_user "$USERNAME" || fail "Invalid SSH username."

    need_cmd ssh || return

    save_state

    section "SSH CONNECTION"

    log "Connecting to ${USERNAME}@${TARGET} on port ${PORT}."

    ssh -p "$PORT" \
        -o ConnectTimeout=12 \
        "${USERNAME}@${TARGET}"
}

# --------------------------------------------------
# NMAP — PRIVATE NETWORKS
# --------------------------------------------------

nmap_private_scan() {
    [[ -n "$TARGET" ]] || fail "Set a target with -i."

    is_private_ip "$TARGET" ||
        fail "-n requires a private LAN IP."

    confirm_authorized ||
    {
        log "Cancelled."
        return
    }

    need_cmd nmap || return

    section "AUTHORIZED PRIVATE-LAN SCAN — $TARGET"

    local outfile="$REPORT_DIR/nmap_$(date '+%Y%m%d_%H%M%S').txt"

    nmap -n -sT -sV --version-light -T3 \
        --top-ports 100 \
        -oN "$outfile" \
        "$TARGET" 2>&1 | tee -a "$REPORT"

    log "Nmap output: $outfile"
}

# --------------------------------------------------
# HYDRA — PRIVATE LAB SYSTEMS
# --------------------------------------------------

hydra_lab() {
    [[ -n "$TARGET" ]] || fail "Set a private lab IP with -i."

    is_private_ip "$TARGET" ||
        fail "Hydra mode requires a private lab IP."

    [[ -n "$USERNAME" ]] ||
        fail "Set one lab username with -u USER."

    valid_user "$USERNAME" || fail "Invalid username."

    [[ -n "$WORDLIST" ]] ||
        fail "Set a wordlist with -f FILE."

    [[ -f "$WORDLIST" && -r "$WORDLIST" ]] ||
        fail "Wordlist not readable: $WORDLIST"

    valid_port "$PORT" || fail "Invalid port."

    [[ "$SERVICE" =~ ^[A-Za-z0-9_-]+$ ]] ||
        fail "Invalid service module name."

    need_cmd hydra || return

    confirm_authorized ||
    {
        log "Cancelled."
        return
    }

    section "HYDRA PRIVATE LAB TEST"

    log "Target: ${TARGET}:${PORT}"
    log "Service: ${SERVICE}"
    log "Username: ${USERNAME}"

    hydra -I \
        -l "$USERNAME" \
        -P "$WORDLIST" \
        -s "$PORT" \
        -t 2 \
        -W 3 \
        -f \
        "$TARGET" \
        "$SERVICE" 2>&1 | tee -a "$REPORT"
}

# --------------------------------------------------
# HASHCAT — LOCAL HASH AUDIT
# --------------------------------------------------

hashcat_local_audit() {
    [[ -n "$HASHES_FILE" ]] ||
        fail "Use --hashes FILE with -hC."

    [[ -f "$HASHES_FILE" && -r "$HASHES_FILE" ]] ||
        fail "Hash file not readable."

    [[ -n "$WORDLIST" ]] ||
        fail "Use -f WORDLIST with -hC."

    [[ -f "$WORDLIST" && -r "$WORDLIST" ]] ||
        fail "Wordlist not readable."

    [[ "$HASH_MODE" =~ ^[0-9]+$ ]] ||
        fail "Use --hash-mode NUMBER."

    need_cmd hashcat || return

    section "OFFLINE HASHCAT AUDIT"

    hashcat -m "$HASH_MODE" \
        "$HASHES_FILE" \
        "$WORDLIST" 2>&1 | tee -a "$REPORT"

    log "-- Recovered entries --"

    hashcat -m "$HASH_MODE" \
        "$HASHES_FILE" \
        --show 2>&1 | tee -a "$REPORT"
}

# --------------------------------------------------
# IMPACKET
# --------------------------------------------------

impacket_status() {
    section "IMPACKET TOOL STATUS"

    if [[ -n "$PYTHON_BIN" ]] &&
        "$PYTHON_BIN" -c 'import impacket' >/dev/null 2>&1; then
        ok "Python Impacket is installed."
    else
        warn "Impacket is not installed."
        info "Install with: pipx install impacket"
    fi

    local tool
    local found=0

    for tool in \
        impacket-smbclient \
        impacket-lookupsid \
        impacket-rpcdump \
        impacket-ping
    do
        if command -v "$tool" >/dev/null 2>&1; then
            log "Found: $(command -v "$tool")"
            found=1
        fi
    done

    [[ "$found" -eq 1 ]] ||
        log "No supported command-line tools found."
}

impacket_run() {
    local base="${IMPACKET_TOOL#impacket-}"

    case "$base" in
        smbclient|lookupsid|rpcdump|ping)
            ;;
        *)
            fail "Unsupported Impacket tool: $IMPACKET_TOOL"
            ;;
    esac

    need_cmd "$IMPACKET_TOOL" || return

    confirm_authorized ||
    {
        log "Cancelled."
        return
    }

    section "IMPACKET COMMAND — $IMPACKET_TOOL"

    "$IMPACKET_TOOL" "${IMPACKET_ARGS[@]}" 2>&1 |
        tee -a "$REPORT"
}

# --------------------------------------------------
# ARGUMENT PARSER
# --------------------------------------------------

load_state

while (($#)); do
    case "$1" in

        -i)
            if (($# >= 2)) && [[ "$2" != -* ]]; then
                TARGET="$2"
                shift 2
            else
                shift
            fi

            [[ -n "$TARGET" ]] ||
                fail "No saved target. Use -i IP/HOST first."

            TARGET_WAS_SET=1
            ;;

        -p)
            if (($# >= 2)) && [[ "$2" != -* ]]; then
                PORT="$2"
                shift 2
                PORT_WAS_SET=1
            else
                shift
            fi

            valid_port "$PORT" ||
                fail "No saved port. Use -p PORT first."
            ;;

        -u)
            (($# >= 2)) || fail "-u requires a username"

            USERNAME="$2"
            OSINT_USERNAME="$2"

            shift 2
            ;;

        -w)
            (($# >= 2)) || fail "-w requires a username"

            OSINT_USERNAME="$2"

            [[ -n "$USERNAME" ]] || USERNAME="$2"

            shift 2
            ;;

        -e)
            (($# >= 2)) || fail "-e requires an email"

            EMAIL="$2"

            shift 2
            ;;

        -f)
            (($# >= 2)) || fail "-f requires a wordlist"

            WORDLIST="$(expand_path "$2")"

            shift 2
            ;;

        --hashes)
            (($# >= 2)) || fail "--hashes requires a file"

            HASHES_FILE="$(expand_path "$2")"

            shift 2
            ;;

        --hash-mode)
            (($# >= 2)) || fail "--hash-mode requires a mode"

            HASH_MODE="$2"

            shift 2
            ;;

        --service)
            (($# >= 2)) || fail "--service requires a service"

            SERVICE="$2"

            shift 2
            ;;

        -ss)
            ACTIONS+=(ssh)
            shift
            ;;

        --os|--online-search)
            ACTIONS+=(osint)
            shift
            ;;

        -sL)
            ACTIONS+=(sherlock)
            shift
            ;;

        -g)
            ACTIONS+=(geo)
            shift
            ;;

        -n)
            ACTIONS+=(nmap)
            shift
            ;;

        -I)
            ACTIONS+=(interfaces)
            shift
            ;;

        -l)
            ACTIONS+=(listeners)
            shift
            ;;

        -d)
            (($# >= 2)) || fail "-d requires a domain"

            DOMAIN="$2"
            ACTIONS+=(domain)

            shift 2
            ;;

        -hY)
            ACTIONS+=(hydra)
            shift
            ;;

        -hC)
            ACTIONS+=(hashcat)
            shift
            ;;

        -P)
            if (($# >= 2)) && [[ "$2" != -* ]]; then
                IMPACKET_TOOL="$2"

                [[ "$IMPACKET_TOOL" == impacket-* ]] ||
                    IMPACKET_TOOL="impacket-$IMPACKET_TOOL"

                shift 2

                [[ "${1:-}" == "--" ]] && shift

                while (($#)); do
                    IMPACKET_ARGS+=("$1")
                    shift
                done

                ACTIONS+=(impacket_run)
            else
                ACTIONS+=(impacket)
                shift
            fi
            ;;

        -h|--help)
            usage
            exit 0
            ;;

        --version)
            printf '%s %s\n' "$APP" "$VERSION"
            exit 0
            ;;

        --)
            shift
            break
            ;;

        *)
            fail "Unknown option: $1 (use -h for help)"
            ;;
    esac
done

# --------------------------------------------------
# FINAL VALIDATION AND SESSION SAVE
# --------------------------------------------------

[[ -z "$TARGET" ]] ||
    valid_host "$TARGET" ||
    fail "Invalid target host/IP."

valid_port "$PORT" ||
    fail "Invalid port."

if [[ "$TARGET_WAS_SET" -eq 1 || "$PORT_WAS_SET" -eq 1 ]]; then
    save_state
fi

if ((${#ACTIONS[@]} == 0)); then
    show_banner

    printf 'Saved target: %s\n' "${TARGET:-<none>}" | tee -a "$REPORT"
    printf 'Saved port: %s\n' "$PORT" | tee -a "$REPORT"
    printf 'Saved username: %s\n' "${USERNAME:-<none>}" | tee -a "$REPORT"

    printf '\nSession saved. Add an action such as -ss to connect.\n'

    exit 0
fi

# --------------------------------------------------
# ACTION DISPATCH
# --------------------------------------------------

show_banner

for action in "${ACTIONS[@]}"; do
    case "$action" in
        ssh) ssh_connect ;;
        osint) osint_lookup ;;
        sherlock) sherlock_lookup ;;
        geo) geo_lookup ;;
        nmap) nmap_private_scan ;;
        interfaces) local_interfaces ;;
        listeners) local_listeners ;;
        domain) passive_domain_lookup ;;
        hydra) hydra_lab ;;
        hashcat) hashcat_local_audit ;;
        impacket) impacket_status ;;
        impacket_run) impacket_run ;;
    esac
done

section "RUN COMPLETE"

for action in "${ACTIONS[@]}"; do
    case "$action" in
        ssh) log "SSH session launched" ;;
        osint) log "Online footprint investigation finished" ;;
        sherlock) log "Sherlock search finished" ;;
        geo) log "IP geolocation finished" ;;
        nmap) log "Authorized network scan finished" ;;
        interfaces) log "Local interface report displayed" ;;
        listeners) log "Local listening-port report displayed" ;;
        domain) log "Passive domain research finished" ;;
        hydra) log "Hydra lab task finished" ;;
        hashcat) log "Local Hashcat audit finished" ;;
        impacket) log "Impacket check finished" ;;
        impacket_run) log "Impacket command finished" ;;
    esac
done

kv "Run report" "$REPORT"
