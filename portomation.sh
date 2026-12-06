#!/usr/bin/env bash
set -u

banner() {
echo -e "\e[0;35m _______ _______ _______ _________ _______ _______ _______ __________________ _______ _ \e[0m"
echo -e "\e[0;35m( ____ )( ___ )( ____ )\__ __/( ___ )( )( ___ )\__ __/\__ __/( ___ )( ( /|\e[0m"
echo -e "\e[0;35m| ( )|| ( ) || ( )| ) ( | ( ) || () () || ( ) | ) ( ) ( | ( ) || \ ( |\e[0m"
echo -e "\e[0;35m| (____)|| | | || (____)| | | | | | || || || || (___) | | | | | | | | || \ | |\e[0m"
echo -e "\e[0;35m| _____)| | | || __) | | | | | || |(_)| || ___ | | | | | | | | || (\ \) |\e[0m"
echo -e "\e[0;35m| ( | | | || (\ ( | | | | | || | | || ( ) | | | | | | | | || | \ |\e[0m"
echo -e "\e[0;35m| ) | (___) || ) \ \__ | | | (___) || ) ( || ) ( | | | ___) (___| (___) || ) \ |\e[0m"
echo -e "\e[0;35m|/ (_______)|/ \__/ )_( (_______)|/ \||/ \| )_( \_______/(_______)|/ )_)\e[0m"
echo
echo -e "------------------------------------🚀 \e[0;32mWelcome to Portomation!\e[0m 🚀-----------------------------------"
echo
echo -e "\e[0;37mVersion: v2.0.2\e[0m"
echo -e "\e[0;33mTool Name: Portomation\e[0m"
echo -e "\e[1;31mDeveloped by oxrick_287\e[0m"
echo
echo -e "\e[1;37mPortomation is a tool for automating port scan. There are several tools like nmap, masscan, rustscan \nand some more tools were used in this project. Hope you like it. Happy hacking 🙂!\e[0m"
}

info()  { echo -e "\e[1;32m[+] $*\e[0m"; }
warn()  { echo -e "\e[1;33m[!] $*\e[0m" >&2; }
fail()  { echo -e "\e[1;31m[-] $*\e[0m" >&2; }

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

install_tool() {
    local tool=$1
    case $tool in
        nmap|masscan|unicornscan|naabu|sandmap)
            sudo apt-get update && sudo apt-get install -y "$tool"
            ;;
        netcat)
            sudo apt-get update && sudo apt-get install -y netcat-openbsd
            ;;
        rustscan)
            local deb
            deb=$(mktemp --suffix=.deb)
            wget -qO "$deb" https://github.com/RustScan/RustScan/releases/download/2.0.1/rustscan_2.0.1_amd64.deb \
                && sudo dpkg -i "$deb"
            rm -f "$deb"
            ;;
        *)
            fail "Unsupported tool: $tool"
            return 1
            ;;
    esac
}

ensure_tool() {
    local tool=$1
    if command_exists "$tool"; then
        return 0
    fi
    warn "$tool is not installed. Attempting to install..."
    install_tool "$tool"
    if ! command_exists "$tool"; then
        fail "$tool could not be installed. Install it manually and try again."
        return 1
    fi
}

ensure_nc() {
    if command_exists nc; then
        NC=nc
    elif command_exists netcat; then
        NC=netcat
    else
        install_tool netcat
        command_exists nc && NC=nc || { fail "netcat could not be installed."; return 1; }
    fi
}

ask() {
    local prompt=$1 var=$2 reply
    read -r -p "[+] $prompt:~ " reply
    printf -v "$var" '%s' "$reply"
}

ask_target() {
    ask "Enter target IP" target_ip
    if [[ -z "$target_ip" ]]; then
        fail "Target cannot be empty."
        return 1
    fi
}

ask_default() {
    local reply
    echo -en "\e[0;32m[*] Do you want to run the default scan for $1? (y/n):~ \e[0m"
    read -r reply
    echo
    [[ "$reply" =~ ^[Yy]$ ]]
}

choice_list() {
    echo -e "\n\e[1;32m+-------------------------------------------+"
    echo -e "| \e[1;34mSelect an option from below:\e[0m\e[1;32m               |"
    echo -e "+-------------------------------------------+"
    echo -e "| [1] \e[1;33mNmap\e[0m\e[1;32m                                  |"
    echo -e "| [2] \e[1;33mRustscan\e[0m\e[1;32m                              |"
    echo -e "| [3] \e[1;33mMasscan\e[0m\e[1;32m                               |"
    echo -e "| [4] \e[1;33mUnicornscan\e[0m\e[1;32m                           |"
    echo -e "| [5] \e[1;33mNetcat / nc\e[0m\e[1;32m                           |"
    echo -e "| [6] \e[1;33mNaabu\e[0m\e[1;32m                                 |"
    echo -e "| [7] \e[1;33mSandmap (Metasploit-like)\e[0m\e[1;32m             |"
    echo -e "| [8] \e[1;33mRun All (Except unicornscan & sandmap)\e[0m\e[1;32m|"
    echo -e "| [0] \e[1;31mExit\e[0m\e[1;32m                                  |"
    echo -e "+-------------------------------------------+\e[0m\n"
}

run_nmap() {
    ensure_tool nmap || return 1
    local output_file extra
    ask_target || return 1
    if ask_default nmap; then
        output_file="default_scan.nmap"
        nmap -A -T4 -vvv -p- "$target_ip" -oN "$output_file"
    else
        ask "Enter flags for nmap (e.g., '-sU -T3 -p1-100', '-sT -T5 -vv --min-rate 1000')" flags
        read -r -a extra <<< "$flags"
        output_file="scan_result.nmap"
        nmap "${extra[@]}" "$target_ip" -oN "$output_file"
    fi
}

run_rustscan() {
    ensure_tool rustscan || return 1
    local output_file extra
    ask_target || return 1
    info "Please wait few seconds to finish the scan..."
    if ask_default rustscan; then
        output_file="default_scan.rustscan"
        rustscan --accessible -a "$target_ip" -r 1-65535 -u 65535 -b 10000 | tee "$output_file"
    else
        ask "Enter flags for rustscan (e.g., '-u 5000', '-p 80,443')" flags
        read -r -a extra <<< "$flags"
        output_file="scan_result.rustscan"
        rustscan -a "$target_ip" "${extra[@]}" | tee "$output_file"
    fi
    info "Scan finished! 🙂"
}

run_masscan() {
    ensure_tool masscan || return 1
    local output_file extra
    ask_target || return 1
    ask "Enter interface (e.g., 'tun0' or 'eth0')" interface
    if ask_default masscan; then
        output_file="default_scan.masscan"
        sudo masscan -p1-65535 "$target_ip" --open --rate 5000 -e "$interface" -oL "$output_file"
    else
        ask "Enter port or port range (e.g., 80,1-10000)" port
        ask "Enter additional flags for masscan (e.g., '--rate 1000', '--ping')" flags
        read -r -a extra <<< "$flags"
        output_file="scan_result.masscan"
        sudo masscan -p"$port" "$target_ip" "${extra[@]}" -e "$interface" -oL "$output_file"
    fi
}

run_unicornscan() {
    ensure_tool unicornscan || return 1
    local output_file extra
    ask_target || return 1
    ask "Enter interface (e.g., 'eth0' or 'eth1')" interface
    ask "Enter CIDR notation (e.g., 8, 16, 24, 32)" cidr_notation
    if ask_default unicornscan; then
        output_file="default_scan.unicornscan"
        sudo unicornscan -r1000 -mT -v -I -i "$interface" "$target_ip/$cidr_notation" | tee "$output_file"
    else
        ask "Enter additional flags for unicornscan" flags
        read -r -a extra <<< "$flags"
        output_file="scan_result.unicornscan"
        sudo unicornscan "${extra[@]}" -i "$interface" "$target_ip/$cidr_notation" | tee "$output_file"
    fi
}

run_netcat() {
    ensure_nc || return 1
    local extra
    ask_target || return 1
    if ask_default netcat; then
        "$NC" -v -w 1 -z "$target_ip" 20-100 2>&1 | grep -i open
    else
        ask "Enter port or port range (e.g., 80,1-10000)" port_range
        ask "Enter additional flags for netcat" flags
        read -r -a extra <<< "$flags"
        "$NC" -v -z "${extra[@]}" "$target_ip" $port_range 2>&1 | grep -i open
    fi
}

run_naabu() {
    ensure_tool naabu || return 1
    local output_file extra
    ask_target || return 1
    ask "Enter interface (e.g., 'tun0', 'eth0')" interface
    if ask_default naabu; then
        output_file="default_scan.naabu"
        naabu -host "$target_ip" -p 1-65535 -rate 10000 -interface "$interface" -o "$output_file"
    else
        ask "Enter port or port range (e.g., 80,1-10000)" port
        ask "Enter additional flags for naabu (e.g., '-top-ports 100', '-rate 500')" flags
        read -r -a extra <<< "$flags"
        output_file="scan_result.naabu"
        naabu -host "$target_ip" -p "$port" -interface "$interface" "${extra[@]}" -o "$output_file"
    fi
}

run_sandmap() {
    ensure_tool sandmap || return 1
    info "Executing Sandmap..."
    sudo sandmap
}

run_all() {
    ensure_tool nmap && ensure_tool rustscan && ensure_tool masscan \
        && ensure_tool naabu && ensure_nc || return 1
    ask_target || return 1
    ask "Enter interface (e.g., 'tun0', 'eth0')" interface

    echo; info "Executing Nmap..."
    nmap -A -T4 -vvv --top-ports 1000 --max-parallelism 100 "$target_ip" -oN scan_result.nmap

    echo; info "Executing Rustscan..."
    rustscan --accessible -a "$target_ip" --top -t 2500 --ulimit 10000 --batch-size 65535 | tee scan_result.rustscan
    info "Scan finished! 🙂"

    echo; info "Executing Masscan..."
    sudo masscan -p1-65535 "$target_ip" --open --rate 1000 -e "$interface" -oL scan_result.masscan

    echo; info "Executing Netcat scanning (ports 20-100)..."
    "$NC" -v -w 1 -z "$target_ip" 20-100 2>&1 | grep -i open

    echo; info "Executing Naabu..."
    naabu -v -p 1-65535 -host "$target_ip" -interface "$interface" -nmap-cli 'nmap -sT -A -T4' -json -rate 10000 -o scan_result.naabu
}

execution_fun() {
    case $1 in
        1) run_nmap ;;
        2) run_rustscan ;;
        3) run_masscan ;;
        4) run_unicornscan ;;
        5) run_netcat ;;
        6) run_naabu ;;
        7) run_sandmap ;;
        8) run_all ;;
        0) info "Exiting..."; exit 0 ;;
        *) fail "Invalid option! Please enter a valid number." ;;
    esac
}

banner

while true; do
    choice_list
    echo -en "\e[1;34m[*] Select a choice for port scanning (0-8):~ \e[0m"
    read -r choice
    execution_fun "$choice"
done
