#!/bin/bash

# =====================================================
# MRDRYNOX HOSTING MANAGER - FULL 24/7 KEEP-ALIVE
# =====================================================
set -e

# ---------------- COLORS ----------------
RESET='\033[0m'
BOLD='\033[1m'

GREEN='\033[38;5;82m'
RED='\033[38;5;196m'
BLUE='\033[38;5;39m'
MAGENTA='\033[38;5;201m'
CYAN='\033[38;5;51m'
WHITE='\033[38;5;255m'

# ---------------- HEADER ----------------
header() {
    clear
    echo -e "${BOLD}${CYAN}==============================${RESET}"
    echo -e "${BOLD}${MAGENTA}   MRDRYNOX HOSTING MANAGER   ${RESET}"
    echo -e "${BOLD}${CYAN}==============================${RESET}\n"
}

# ---------------- SYSTEM TOOLS ----------------
show_system() {
    echo -e "${GREEN}System Diagnostics:${RESET}\n"
    echo -e "${WHITE}OS:${RESET} $(grep PRETTY_NAME /etc/os-release | cut -d\" -f2)"
    echo -e "${WHITE}CPU:${RESET} $(lscpu | grep 'Model name' | cut -d: -f2 | xargs)"
    echo -e "${WHITE}Cores:${RESET} $(nproc) Threads"
    echo -e "${WHITE}RAM:${RESET} $(free -h | awk '/Mem:/ {print $3 " / " $2}')"
    echo -e "${WHITE}Disk:${RESET} $(df -h / | awk 'NR==2 {print $3 " / " $2 " (" $5 ")"}')"
    echo -e "${WHITE}Uptime:${RESET} $(uptime -p)"
    echo -e "\nPress ENTER to return..."
    read
}

# ---------------- KEEP-ALIVE ----------------
keep_alive() {
    # Minimal keep-alive loop har 25 daqiqa
    while true; do
        if pgrep -x "cloudflared" >/dev/null; then
            echo -e "${GREEN}[KEEP-ALIVE] Cloudflared running ✅${RESET}"
        else
            echo -e "${RED}[KEEP-ALIVE] Cloudflared stopped, restarting...${RESET}"
            cloudflared tunnel run goldstax &
        fi
        sleep 1500  # 25 daqiqa
    done
}

# ---------------- MAIN LOOP ----------------
while true; do
    header
    echo -e "${GREEN}1${RESET}) Pterodactyl Panel Install"
    echo -e "${BLUE}2${RESET}) Pterodactyl Wings Install"
    echo -e "${RED}3${RESET}) System Tools"
    echo -e "${MAGENTA}0${RESET}) Exit"
    echo -ne "\nChoice: "
    read choice

    case $choice in
        1) 
            echo -e "${GREEN}Installing Pterodactyl Panel...${RESET}"
            bash <(curl -fsSL https://raw.githubusercontent.com/rasinopgg/installer/main/panel.sh)
            ;;
        2)
            echo -e "${BLUE}Installing Pterodactyl Wings...${RESET}"
            bash <(curl -fsSL https://raw.githubusercontent.com/rasinopgg/installer/main/node.sh)
            ;;
        3)
            show_system
            ;;
        0)
            echo -e "${MAGENTA}Exiting... Bye! 🌟${RESET}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option!${RESET}"
            sleep 1
            ;;
    esac
done &
# Start keep-alive in background
keep_alive &
wait
