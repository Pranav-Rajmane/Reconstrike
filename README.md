# ReconStrike

A menu-driven bash script that chains together common web/network penetration
testing tools (nmap, masscan, gobuster, nuclei, sqlmap, nikto, and more) into
a single interactive workflow, inspired by tools like `airgeddon`.

> ⚠️ **Authorized use only.** This tool is for testing systems you own or
> have explicit written permission to test. Unauthorized scanning or
> exploitation of systems is illegal in most jurisdictions. The author
> assumes no liability for misuse.

## Features

- **Recon**: Nmap (port/service/vuln scans), Masscan, DNS recon, subdomain
  enumeration (Subfinder, Amass, crt.sh)
- **Web enumeration**: Gobuster / Feroxbuster / FFUF / Dirb directory
  brute-forcing, WhatWeb fingerprinting, sensitive file/path checks
- **Vulnerability scanning**: Nikto, Nuclei (CVE templates), WPScan for
  WordPress
- **Service enumeration**: SMB (enum4linux, smbclient), FTP anonymous access
  checks
- **Exploitation aids**: sqlmap (SQL injection), searchsploit (exploit-db
  lookup)
- **OSINT**: theHarvester, WHOIS
- **SSL/TLS & header auditing**: sslscan, security header checks, CORS checks
- **Self-managing**: built-in setup menu to check, install, and update every
  dependency (APT + Go tools + wordlists + Nuclei templates) across
  Debian/Ubuntu, Arch, Fedora, and RHEL/CentOS

## Requirements

- Linux (tested on Kali / Parrot OS; also supports Arch, Fedora, RHEL/CentOS)
- `bash`, `sudo`
- Internet access (for installing tools and updating templates/wordlists)

You do **not** need to install every tool manually — the script's built-in
setup menu will detect and install what's missing.

## Installation

```bash
git clone https://github.com/<your-username>/reconstrike.git
cd reconstrike
chmod +x reconstrike.sh
```

Then run the setup menu once to install all dependencies:

```bash
sudo ./reconstrike.sh
# Press "S" for the Setup / Install / Update menu
# Choose option 3) Install ALL tools
```

## Usage

```bash
sudo ./reconstrike.sh
```

You'll land on the main menu:

```
1)  Set Target
2)  Nmap Scan
3)  Masscan
4)  DNS Recon
5)  Subdomain Enum
6)  Directory Enum
7)  Web Recon
8)  SSL/TLS
9)  HTTP Headers
10) Nikto
11) Nuclei
12) WordPress Scan
13) SMB Enum
14) FTP Enum
15) SQL Injection
16) OSINT
17) Searchsploit
S)  Setup / Install / Update
99) *** FULL AUTO SCAN ***
0)  Exit
```

1. Start with **option 1** to set your target (IP/domain and full URL).
2. Run individual modules, or pick **99) FULL AUTO SCAN** to run everything
   in sequence.
3. Results are saved per-target under `./pentest_results/<target>/`, with a
   consolidated `report.txt` summarizing every module's output.

### Setup menu (press `S`)

| Option | Description |
|--------|-------------|
| 1 | Check status of every required tool |
| 2 | Install only the tools that are missing |
| 3 | Full install of all tools from scratch |
| 4 | Update everything (APT packages, Go tools, WPScan DB, Nuclei templates, exploit-db) |
| 5 | Update Nuclei templates only |
| 6 | Install/update wordlists (rockyou, SecLists) |
| 7 | Install Go (required for several recon tools) |
| 8 | Show installed tool versions |

## Output

Each scan run creates:

```
pentest_results/
└── <target>/
    ├── report.txt          # consolidated findings from every module run
    ├── nmap_*.txt
    ├── dirs_*.txt
    ├── web_recon.txt
    ├── nuclei.txt
    └── ...
```

## Disclaimer

This project is provided for educational and authorized security testing
purposes only. Scanning or attacking networks/systems without the owner's
explicit consent is illegal. Use responsibly.

## License

[MIT](LICENSE)
