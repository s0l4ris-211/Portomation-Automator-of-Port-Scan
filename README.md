# Portomation 🚀

Portomation is a small CLI wrapper that automates port scanning by giving you one consistent interface over the tools you'd normally juggle separately — Nmap, Rustscan, Masscan, Unicornscan, Naabu, Netcat and Sandmap.

Instead of remembering flags for six different scanners, you pick a target, pick a tool (or run them all), and Portomation handles installation checks, sane defaults, and saving the output for you.

## Features

- Interactive menu — no need to memorize syntax
- Auto-installs missing tools (`apt`/`dpkg`) when possible
- Sensible default scans, or pass your own custom flags
- "Run All" mode that chains Nmap, Rustscan, Masscan, Netcat and Naabu in one go
- Scan results saved to disk automatically
- One tool instead of juggling six — no need to run each scanner separately by hand
- Multiple scan options so you can pick what fits your target, not a one-size-fits-all scan

## Requirements

- Linux (tested on Debian/Kali-based distros)
- `sudo` privileges (some scanners need raw sockets)
- `bash` 4+

## Interface

<img src='images/interface.png'>

### Examples

- **Running Nmap**

<img src='images/nmap.png'>

- **Running Naabu**

<img src='images/naabu.png'>

## Installation

```bash
git clone https://github.com/s0l4ris-211/Portomation-Automator-of-Port-Scan.git
cd Portomation-Automator-of-Port-Scan
chmod +x portomation.sh
./portomation.sh
```

## Usage

Run the script and follow the menu:

```bash
./portomation.sh
```

You'll be asked for a target IP, then whether you want the default scan or a custom one with your own flags. Choose option `8` to run the full chain (Nmap, Rustscan, Masscan, Netcat, Naabu) against a single target.

You can also skip digging through every flag yourself — the default scanning mode covers the common case, and custom flags are there whenever you want more control.

## Limitations

- Masscan can occasionally have issues scanning ports on live/real-time domains
- Unicornscan and Sandmap are not included in the "Run All" option

## Disclaimer

This tool is intended for authorized security testing and educational use only — against systems you own or have explicit written permission to test. Scanning infrastructure without authorization may be illegal in your jurisdiction. The author is not responsible for misuse.

## Roadmap

- [ ] IP/CIDR input validation
- [ ] JSON output option for all scanners
- [ ] Config file for default flags

## Author

**0xrick4287** — Security Engineer, Red Teamer, CTF player
