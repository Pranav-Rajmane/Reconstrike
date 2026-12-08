#!/bin/bash
# RECONSTRIKE - Web Pentest Automation Framework
# FOR AUTHORIZED TESTING ONLY

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

OUTPUT_DIR="./pentest_results"
WORDLIST="/usr/share/wordlists/dirb/common.txt"
BIG_WORDLIST="/usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt"
GO_TOOLS_DIR="$HOME/go/bin"

banner() {
  echo -e "${RED}"
  echo "  ██████╗ ███████╗ ██████╗ ██████╗ ███╗   ██╗"
  echo "  ██╔══██╗██╔════╝██╔════╝██╔═══██╗████╗  ██║"
  echo "  ██████╔╝█████╗  ██║     ██║   ██║██╔██╗ ██║"
  echo "  ██╔══██╗██╔══╝  ██║     ██║   ██║██║╚██╗██║"
  echo "  ██║  ██║███████╗╚██████╗╚██████╔╝██║ ╚████║"
  echo "  ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝"
  echo "   ███████╗████████╗██████╗ ██╗██╗  ██╗███████╗"
  echo "   ██╔════╝╚══██╔══╝██╔══██╗██║██║ ██╔╝██╔════╝"
  echo "   ███████╗   ██║   ██████╔╝██║█████╔╝ █████╗  "
  echo "   ╚════██║   ██║   ██╔══██╗██║██╔═██╗ ██╔══╝  "
  echo "   ███████║   ██║   ██║  ██║██║██║  ██╗███████╗"
  echo "   ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═╝╚══════╝"
  echo -e "${NC}"
  echo -e "${CYAN}  Web Penetration Testing Automation Framework${NC}"
  echo -e "${YELLOW}  !! Authorized targets only !!${NC}\n"
}

# ─────────────────────────────────────────
# DETECT PACKAGE MANAGER
# ─────────────────────────────────────────
detect_pkg_manager() {
  if command -v apt &>/dev/null; then
    PKG_MANAGER="apt"
    PKG_INSTALL="sudo apt install -y"
    PKG_UPDATE="sudo apt update && sudo apt upgrade -y"
  elif command -v pacman &>/dev/null; then
    PKG_MANAGER="pacman"
    PKG_INSTALL="sudo pacman -S --noconfirm"
    PKG_UPDATE="sudo pacman -Syu --noconfirm"
  elif command -v dnf &>/dev/null; then
    PKG_MANAGER="dnf"
    PKG_INSTALL="sudo dnf install -y"
    PKG_UPDATE="sudo dnf upgrade -y"
  elif command -v yum &>/dev/null; then
    PKG_MANAGER="yum"
    PKG_INSTALL="sudo yum install -y"
    PKG_UPDATE="sudo yum update -y"
  else
    echo -e "${RED}[-] No supported package manager found!${NC}"
    PKG_MANAGER="unknown"
  fi
  echo -e "${CYAN}[*] Detected package manager: $PKG_MANAGER${NC}"
}

# ─────────────────────────────────────────
# INSTALL GO (required for Go tools)
# ─────────────────────────────────────────
install_go() {
  if command -v go &>/dev/null; then
    echo -e "${GREEN}[+] Go already installed: $(go version)${NC}"
    return
  fi
  echo -e "${CYAN}[*] Installing Go...${NC}"
  local GO_VER="1.22.3"
  local GO_TAR="go${GO_VER}.linux-amd64.tar.gz"
  wget -q "https://go.dev/dl/$GO_TAR" -O "/tmp/$GO_TAR"
  sudo tar -C /usr/local -xzf "/tmp/$GO_TAR"
  echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.bashrc
  export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin
  echo -e "${GREEN}[+] Go installed: $(go version)${NC}"
}

# ─────────────────────────────────────────
# APT TOOLS MAP
# ─────────────────────────────────────────
declare -A APT_TOOLS=(
  ["nmap"]="nmap"
  ["masscan"]="masscan"
  ["gobuster"]="gobuster"
  ["feroxbuster"]="feroxbuster"
  ["ffuf"]="ffuf"
  ["dirb"]="dirb"
  ["nikto"]="nikto"
  ["sqlmap"]="sqlmap"
  ["wpscan"]="wpscan"
  ["sslscan"]="sslscan"
  ["enum4linux"]="enum4linux"
  ["smbclient"]="smbclient"
  ["dnsrecon"]="dnsrecon"
  ["theharvester"]="theharvester"
  ["wafw00f"]="wafw00f"
  ["hydra"]="hydra"
  ["whatweb"]="whatweb"
  ["curl"]="curl"
  ["wget"]="wget"
  ["whois"]="whois"
  ["dig"]="dnsutils"
  ["openssl"]="openssl"
  ["searchsploit"]="exploitdb"
  ["python3"]="python3"
  ["john"]="john"
  ["hashcat"]="hashcat"
  ["tcpdump"]="tcpdump"
  ["netcat"]="netcat-openbsd"
  ["socat"]="socat"
  ["proxychains4"]="proxychains4"
)

# ─────────────────────────────────────────
# GO TOOLS MAP (binary => install path)
# ─────────────────────────────────────────
declare -A GO_TOOLS=(
  ["subfinder"]="github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
  ["nuclei"]="github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
  ["amass"]="github.com/owasp-amass/amass/v4/...@latest"
  ["httpx"]="github.com/projectdiscovery/httpx/cmd/httpx@latest"
  ["dnsx"]="github.com/projectdiscovery/dnsx/cmd/dnsx@latest"
  ["naabu"]="github.com/projectdiscovery/naabu/v2/cmd/naabu@latest"
  ["katana"]="github.com/projectdiscovery/katana/cmd/katana@latest"
  ["gau"]="github.com/lc/gau/v2/cmd/gau@latest"
  ["waybackurls"]="github.com/tomnomnom/waybackurls@latest"
  ["anew"]="github.com/tomnomnom/anew@latest"
)

# ─────────────────────────────────────────
# CHECK TOOLS STATUS
# ─────────────────────────────────────────
check_tools() {
  echo -e "\n${BOLD}=== TOOL STATUS ===${NC}"
  echo -e "${CYAN}--- APT/System Tools ---${NC}"
  for tool in "${!APT_TOOLS[@]}"; do
    if command -v "$tool" &>/dev/null; then
      echo -e "  ${GREEN}[+] $tool${NC}"
    else
      echo -e "  ${RED}[-] $tool (missing)${NC}"
    fi
  done
  echo -e "${CYAN}--- Go Tools ---${NC}"
  for tool in "${!GO_TOOLS[@]}"; do
    if command -v "$tool" &>/dev/null; then
      echo -e "  ${GREEN}[+] $tool${NC}"
    else
      echo -e "  ${RED}[-] $tool (missing)${NC}"
    fi
  done
}

# ─────────────────────────────────────────
# INSTALL MISSING TOOLS ONLY
# ─────────────────────────────────────────
install_missing() {
  detect_pkg_manager
  echo -e "\n${BOLD}=== INSTALLING MISSING TOOLS ===${NC}"

  echo -e "${CYAN}[*] Checking APT tools...${NC}"
  local missing_apt=()
  for tool in "${!APT_TOOLS[@]}"; do
    if ! command -v "$tool" &>/dev/null; then
      missing_apt+=("${APT_TOOLS[$tool]}")
      echo -e "  ${YELLOW}[!] Missing: $tool${NC}"
    fi
  done

  if [ ${#missing_apt[@]} -gt 0 ]; then
    echo -e "${CYAN}[*] Installing: ${missing_apt[*]}${NC}"
    sudo apt update -qq
    $PKG_INSTALL "${missing_apt[@]}" 2>/dev/null || \
      echo -e "${YELLOW}[!] Some APT installs may have failed${NC}"
  else
    echo -e "${GREEN}[+] All APT tools present${NC}"
  fi

  echo -e "${CYAN}[*] Checking Go tools...${NC}"
  install_go
  for tool in "${!GO_TOOLS[@]}"; do
    if ! command -v "$tool" &>/dev/null; then
      echo -e "  ${YELLOW}[!] Installing Go tool: $tool${NC}"
      go install "${GO_TOOLS[$tool]}" 2>/dev/null && \
        echo -e "  ${GREEN}[+] $tool installed${NC}" || \
        echo -e "  ${RED}[-] Failed: $tool${NC}"
    fi
  done

  install_wordlists

  echo -e "\n${GREEN}[+] Installation complete!${NC}"
  source ~/.bashrc 2>/dev/null
}

# ─────────────────────────────────────────
# INSTALL ALL TOOLS (force reinstall)
# ─────────────────────────────────────────
install_all() {
  detect_pkg_manager
  echo -e "\n${BOLD}=== INSTALLING ALL TOOLS ===${NC}"
  read -p "  This will install/reinstall everything. Continue? (y/n): " yn
  [ "$yn" != "y" ] && return

  echo -e "${CYAN}[*] Updating system...${NC}"
  sudo apt update -qq && sudo apt upgrade -y 2>/dev/null

  echo -e "${CYAN}[*] Installing APT packages...${NC}"
  local all_apt=()
  for pkg in "${APT_TOOLS[@]}"; do
    all_apt+=("$pkg")
  done
  local unique_apt=($(echo "${all_apt[@]}" | tr ' ' '\n' | sort -u))
  $PKG_INSTALL "${unique_apt[@]}" 2>/dev/null

  echo -e "${CYAN}[*] Installing Go tools...${NC}"
  install_go
  for tool in "${!GO_TOOLS[@]}"; do
    echo -e "  ${CYAN}[*] Installing: $tool${NC}"
    go install "${GO_TOOLS[$tool]}" 2>/dev/null && \
      echo -e "  ${GREEN}[+] $tool${NC}" || \
      echo -e "  ${RED}[-] Failed: $tool${NC}"
  done

  echo -e "${CYAN}[*] Installing pip tools...${NC}"
  pip3 install wafw00f dnsrecon 2>/dev/null

  install_wordlists
  update_nuclei_templates

  echo -e "\n${GREEN}[+] All tools installed!${NC}"
  source ~/.bashrc 2>/dev/null
}

# ─────────────────────────────────────────
# UPDATE ALL TOOLS
# ─────────────────────────────────────────
update_tools() {
  detect_pkg_manager
  echo -e "\n${BOLD}=== UPDATING ALL TOOLS ===${NC}"

  echo -e "${CYAN}[*] System update...${NC}"
  sudo apt update -qq && sudo apt upgrade -y 2>/dev/null

  echo -e "${CYAN}[*] Updating Go tools...${NC}"
  if command -v go &>/dev/null; then
    for tool in "${!GO_TOOLS[@]}"; do
      if command -v "$tool" &>/dev/null; then
        echo -e "  ${CYAN}[*] Updating: $tool${NC}"
        go install "${GO_TOOLS[$tool]}" 2>/dev/null && \
          echo -e "  ${GREEN}[+] $tool updated${NC}" || \
          echo -e "  ${RED}[-] Failed: $tool${NC}"
      fi
    done
  else
    echo -e "${YELLOW}[!] Go not installed, skipping Go tools${NC}"
  fi

  echo -e "${CYAN}[*] Updating pip tools...${NC}"
  pip3 install --upgrade wafw00f dnsrecon 2>/dev/null

  echo -e "${CYAN}[*] Updating WPScan...${NC}"
  command -v wpscan &>/dev/null && sudo wpscan --update 2>/dev/null

  echo -e "${CYAN}[*] Updating Nuclei + templates...${NC}"
  update_nuclei_templates

  echo -e "${CYAN}[*] Updating searchsploit DB...${NC}"
  command -v searchsploit &>/dev/null && sudo searchsploit -u 2>/dev/null

  echo -e "\n${GREEN}[+] All tools updated!${NC}"
}

# ─────────────────────────────────────────
# UPDATE NUCLEI TEMPLATES
# ─────────────────────────────────────────
update_nuclei_templates() {
  if command -v nuclei &>/dev/null; then
    echo -e "${CYAN}[*] Updating nuclei templates...${NC}"
    nuclei -update-templates 2>/dev/null && \
      echo -e "${GREEN}[+] Nuclei templates updated${NC}"
  fi
}

# ─────────────────────────────────────────
# INSTALL WORDLISTS
# ─────────────────────────────────────────
install_wordlists() {
  echo -e "${CYAN}[*] Installing wordlists...${NC}"
  sudo apt install -y wordlists 2>/dev/null
  if [ ! -f "/usr/share/wordlists/rockyou.txt" ]; then
    sudo gunzip /usr/share/wordlists/rockyou.txt.gz 2>/dev/null
  fi
  if [ ! -d "/usr/share/seclists" ]; then
    echo -e "${CYAN}[*] Installing SecLists...${NC}"
    sudo apt install -y seclists 2>/dev/null || \
      sudo git clone --depth 1 \
        https://github.com/danielmiessler/SecLists.git \
        /usr/share/seclists 2>/dev/null
  fi
  echo -e "${GREEN}[+] Wordlists ready${NC}"
  if [ -d "/usr/share/seclists" ]; then
    WORDLIST="/usr/share/seclists/Discovery/Web-Content/common.txt"
    BIG_WORDLIST="/usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt"
  fi
}

# ─────────────────────────────────────────
# SHOW INSTALLED VERSIONS
# ─────────────────────────────────────────
show_versions() {
  echo -e "\n${BOLD}=== INSTALLED VERSIONS ===${NC}"
  local tools=("nmap" "masscan" "gobuster" "feroxbuster" "ffuf"
               "nikto" "sqlmap" "wpscan" "sslscan" "nuclei"
               "subfinder" "amass" "httpx" "hydra" "whatweb"
               "dnsrecon" "wafw00f" "theharvester" "searchsploit")
  for t in "${tools[@]}"; do
    if command -v "$t" &>/dev/null; then
      ver=$("$t" --version 2>&1 | head -1)
      echo -e "  ${GREEN}[+] $t:${NC} $ver"
    else
      echo -e "  ${RED}[-] $t: not installed${NC}"
    fi
  done
}

# ─────────────────────────────────────────
# SETUP MENU
# ─────────────────────────────────────────
setup_menu() {
  while true; do
    echo -e "\n${BOLD}${CYAN}════════════════════════════${NC}"
    echo -e "${BOLD}      SETUP & UPDATES${NC}"
    echo -e "${CYAN}════════════════════════════${NC}"
    echo "  1) Check tool status"
    echo "  2) Install missing tools only"
    echo "  3) Install ALL tools (full setup)"
    echo "  4) Update all tools"
    echo "  5) Update Nuclei templates only"
    echo "  6) Install/update wordlists"
    echo "  7) Install Go"
    echo "  8) Show installed versions"
    echo "  0) Back to main menu"
    read -p "  Choice: " c
    case $c in
      1) check_tools ;;
      2) install_missing ;;
      3) install_all ;;
      4) update_tools ;;
      5) update_nuclei_templates ;;
      6) install_wordlists ;;
      7) install_go ;;
      8) show_versions ;;
      0) break ;;
      *) echo -e "${RED}Invalid${NC}" ;;
    esac
  done
}

get_target() {
  echo -e "\n${CYAN}[*] Enter target IP or domain:${NC}"
  read -p "  Target: " TARGET
  echo -e "${CYAN}[*] Enter full URL (e.g. https://target.com):${NC}"
  read -p "  URL: " TARGET_URL
  mkdir -p "$OUTPUT_DIR/$TARGET"
  REPORT="$OUTPUT_DIR/$TARGET/report.txt"
  echo "=== Pentest Report: $TARGET ===" > "$REPORT"
  echo "Date: $(date)" >> "$REPORT"
  echo -e "${GREEN}[+] Output: $OUTPUT_DIR/$TARGET/${NC}"
}

nmap_scan() {
  echo -e "\n${BOLD}=== NMAP ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/nmap"
  echo "  1) Quick  2) Full ports  3) Services  4) Vuln  5) UDP  6) OS  7) All"
  read -p "  Choice: " c
  case $c in
    1) nmap -T4 "$TARGET" | tee "${out}_quick.txt" ;;
    2) nmap -p- -T4 "$TARGET" | tee "${out}_allports.txt" ;;
    3) nmap -sV -sC -T4 "$TARGET" | tee "${out}_svc.txt" ;;
    4) nmap -sV --script=vuln "$TARGET" | tee "${out}_vuln.txt" ;;
    5) nmap -sU --top-ports 200 "$TARGET" | tee "${out}_udp.txt" ;;
    6) nmap -O "$TARGET" | tee "${out}_os.txt" ;;
    7) nmap -p- -sV -sC -O --script=vuln,auth,default,discovery \
         -T4 "$TARGET" | tee "${out}_full.txt" ;;
  esac
  cat "${out}"*.txt >> "$REPORT" 2>/dev/null
}

masscan_scan() {
  echo -e "\n${BOLD}=== MASSCAN ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/masscan.txt"
  masscan "$TARGET" -p0-65535 --rate=10000 -oL "$out"
  echo -e "\n=== MASSCAN ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

dns_recon() {
  echo -e "\n${BOLD}=== DNS RECON ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/dns.txt"
  dnsrecon -d "$TARGET" | tee "$out"
  dig axfr "$TARGET" | tee -a "$out"
  for r in A AAAA MX NS TXT SOA CNAME; do
    echo "--- $r ---" >> "$out"
    dig "$r" "$TARGET" +short >> "$out"
  done
  echo -e "\n=== DNS ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

subdomain_enum() {
  echo -e "\n${BOLD}=== SUBDOMAINS ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/subdomains.txt"
  subfinder -d "$TARGET" | tee "$out"
  amass enum -passive -d "$TARGET" | tee -a "$out"
  curl -s "https://crt.sh/?q=%25.$TARGET&output=json" 2>/dev/null | \
    python3 -c "import sys,json; [print(e['name_value']) \
    for e in json.load(sys.stdin)]" 2>/dev/null | sort -u | tee -a "$out"
  echo -e "\n=== SUBDOMAINS ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

dir_enum() {
  echo -e "\n${BOLD}=== DIR ENUM ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/dirs"
  echo "  1) Gobuster  2) Feroxbuster  3) FFUF  4) Dirb  5) All"
  read -p "  Choice: " c
  case $c in
    1) gobuster dir -u "$TARGET_URL" -w "$BIG_WORDLIST" -t 50 \
         -x php,html,txt,bak,zip,js,json -o "${out}_gobuster.txt" ;;
    2) feroxbuster -u "$TARGET_URL" -w "$BIG_WORDLIST" \
         -x php,html,txt,bak -o "${out}_ferox.txt" ;;
    3) ffuf -u "$TARGET_URL/FUZZ" -w "$BIG_WORDLIST" \
         -e .php,.html,.txt,.bak -o "${out}_ffuf.json" -of json ;;
    4) dirb "$TARGET_URL" "$WORDLIST" -o "${out}_dirb.txt" ;;
    5)
      gobuster dir -u "$TARGET_URL" -w "$BIG_WORDLIST" -t 50 \
        -x php,html,txt,bak,zip -o "${out}_gobuster.txt" &
      feroxbuster -u "$TARGET_URL" -w "$BIG_WORDLIST" \
        -x php,html,txt -o "${out}_ferox.txt" &
      wait
      ;;
  esac
  cat "${out}"*.txt >> "$REPORT" 2>/dev/null
}

web_recon() {
  echo -e "\n${BOLD}=== WEB RECON ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/web_recon.txt"
  whatweb -a 3 "$TARGET_URL" | tee "$out"
  wafw00f "$TARGET_URL" | tee -a "$out"
  local paths=(".env" ".git/config" "phpinfo.php" "robots.txt" "sitemap.xml"
    ".htaccess" "wp-config.php" "config.php" "backup.zip" "admin/"
    "login/" "api/" "swagger.json" "openapi.json" ".DS_Store"
    "web.config" "server-status" "actuator/env" "phpmyadmin/"
    "adminer.php" ".bash_history" ".ssh/id_rsa" "crossdomain.xml")
  for p in "${paths[@]}"; do
    code=$(curl -sk -o /dev/null -w "%{http_code}" "$TARGET_URL/$p")
    [[ "$code" =~ ^(200|301|302|403)$ ]] && \
      echo -e "  ${GREEN}[$code] $TARGET_URL/$p${NC}" | tee -a "$out"
  done
  echo -e "\n=== WEB RECON ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

ssl_scan() {
  echo -e "\n${BOLD}=== SSL/TLS ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/ssl.txt"
  sslscan "$TARGET" | tee "$out"
  echo | openssl s_client -connect "$TARGET:443" 2>/dev/null | \
    openssl x509 -noout -dates -subject -issuer | tee -a "$out"
  echo -e "\n=== SSL ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

header_check() {
  echo -e "\n${BOLD}=== HTTP HEADERS ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/headers.txt"
  curl -skI "$TARGET_URL" | tee "$out"
  for h in "Strict-Transport-Security" "X-Frame-Options" \
           "X-Content-Type-Options" "Content-Security-Policy" \
           "X-XSS-Protection" "Referrer-Policy" "Permissions-Policy"; do
    grep -qi "$h" "$out" \
      && echo -e "  ${GREEN}[+] $h${NC}" \
      || echo -e "  ${RED}[-] MISSING: $h${NC}"
  done
  curl -sk -H "Origin: https://evil.com" -I "$TARGET_URL" | \
    grep -i "access-control"
  echo -e "\n=== HEADERS ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

nikto_scan() {
  echo -e "\n${BOLD}=== NIKTO ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/nikto.txt"
  nikto -h "$TARGET_URL" -o "$out" -Format txt
  echo -e "\n=== NIKTO ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

nuclei_scan() {
  echo -e "\n${BOLD}=== NUCLEI ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/nuclei.txt"
  echo "  1) All  2) CVEs  3) Misconfigs  4) Exposures  5) High/Critical"
  read -p "  Choice: " c
  case $c in
    1) nuclei -u "$TARGET_URL" -o "$out" ;;
    2) nuclei -u "$TARGET_URL" -t cves/ -o "$out" ;;
    3) nuclei -u "$TARGET_URL" -t misconfiguration/ -o "$out" ;;
    4) nuclei -u "$TARGET_URL" -t exposures/ -o "$out" ;;
    5) nuclei -u "$TARGET_URL" -s high,critical -o "$out" ;;
  esac
  echo -e "\n=== NUCLEI ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

wp_scan() {
  echo -e "\n${BOLD}=== WPSCAN ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/wpscan.txt"
  wpscan --url "$TARGET_URL" --enumerate u,p,t,tt --no-banner | tee "$out"
  echo -e "\n=== WPSCAN ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

smb_enum() {
  echo -e "\n${BOLD}=== SMB ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/smb.txt"
  enum4linux -a "$TARGET" | tee "$out"
  smbclient -L "//$TARGET" -N 2>/dev/null | tee -a "$out"
  nmap -p 445 --script=smb-vuln*,smb-enum-shares,smb-enum-users \
    "$TARGET" | tee -a "$out"
  echo -e "\n=== SMB ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

ftp_enum() {
  echo -e "\n${BOLD}=== FTP ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/ftp.txt"
  nmap -p 21 --script=ftp-anon,ftp-bounce,ftp-syst,ftp-vsftpd-backdoor \
    "$TARGET" | tee "$out"
  echo -e "\n=== FTP ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

sqli_scan() {
  echo -e "\n${BOLD}=== SQL INJECTION ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/sqlmap"
  read -p "  URL with param (e.g. http://target.com/page?id=1): " sqli_url
  sqlmap -u "$sqli_url" --batch --dbs --level=3 --risk=2 \
    --output-dir="$out" 2>/dev/null
  echo -e "\n=== SQLI ===" >> "$REPORT"
  find "$out" -name "*.txt" -exec cat {} \; >> "$REPORT" 2>/dev/null
}

osint_harvest() {
  echo -e "\n${BOLD}=== OSINT ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/osint.txt"
  theHarvester -d "$TARGET" -b all -l 200 | tee "$out"
  whois "$TARGET" | tee -a "$out"
  echo -e "\n=== OSINT ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

exploit_search() {
  echo -e "\n${BOLD}=== SEARCHSPLOIT ===${NC}"
  local out="$OUTPUT_DIR/$TARGET/exploits.txt"
  read -p "  Service/version (e.g. 'Apache 2.4.49'): " svc
  searchsploit "$svc" | tee "$out"
  echo -e "\n=== EXPLOITS ===" >> "$REPORT"; cat "$out" >> "$REPORT"
}

generate_report() {
  echo -e "\n====== END OF REPORT ======" >> "$REPORT"
  echo -e "${GREEN}[+] Report: $REPORT${NC}"
  echo -e "${GREEN}[+] All files: $OUTPUT_DIR/$TARGET/${NC}"
}

full_auto() {
  echo -e "\n${BOLD}${RED}=== FULL AUTO SCAN ===${NC}"
  echo -e "${YELLOW}[!] Runs ALL modules. Takes a long time.${NC}"
  read -p "  Confirm (y/n): " yn
  [ "$yn" != "y" ] && return
  get_target
  nmap_scan; masscan_scan; dns_recon; subdomain_enum
  web_recon; ssl_scan; header_check; dir_enum
  nikto_scan; nuclei_scan; smb_enum; ftp_enum; osint_harvest
  generate_report
}

# ─────────────────────────────────────────
# MAIN MENU
# ─────────────────────────────────────────
main_menu() {
  while true; do
    echo -e "\n${BOLD}${CYAN}════════════════════════════${NC}"
    echo -e "${BOLD}        MAIN MENU${NC}"
    echo -e "${CYAN}════════════════════════════${NC}"
    echo "  1)  Set Target"
    echo "  2)  Nmap Scan"
    echo "  3)  Masscan"
    echo "  4)  DNS Recon"
    echo "  5)  Subdomain Enum"
    echo "  6)  Directory Enum"
    echo "  7)  Web Recon"
    echo "  8)  SSL/TLS"
    echo "  9)  HTTP Headers"
    echo "  10) Nikto"
    echo "  11) Nuclei"
    echo "  12) WordPress Scan"
    echo "  13) SMB Enum"
    echo "  14) FTP Enum"
    echo "  15) SQL Injection"
    echo "  16) OSINT"
    echo "  17) Searchsploit"
    echo -e "  ${CYAN}──────────────────────────${NC}"
    echo -e "  ${YELLOW}S)  Setup / Install / Update${NC}"
    echo -e "  ${RED}99) *** FULL AUTO SCAN ***${NC}"
    echo "  0)  Exit"
    echo -e "${CYAN}════════════════════════════${NC}"
    read -p "  Choice: " choice

    case $choice in
      1)  get_target ;;
      2)  nmap_scan ;;
      3)  masscan_scan ;;
      4)  dns_recon ;;
      5)  subdomain_enum ;;
      6)  dir_enum ;;
      7)  web_recon ;;
      8)  ssl_scan ;;
      9)  header_check ;;
      10) nikto_scan ;;
      11) nuclei_scan ;;
      12) wp_scan ;;
      13) smb_enum ;;
      14) ftp_enum ;;
      15) sqli_scan ;;
      16) osint_harvest ;;
      17) exploit_search ;;
      [sS]) setup_menu ;;
      99) full_auto ;;
      0)  echo -e "${YELLOW}Exiting...${NC}"; exit 0 ;;
      *)  echo -e "${RED}Invalid option${NC}" ;;
    esac
  done
}

banner
main_menu
