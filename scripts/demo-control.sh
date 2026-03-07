#!/bin/bash

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

show_header() {
    clear
    echo -e "${CYAN}${BOLD}"
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║       AV Network Demonstration - Control Panel      ║"
    echo "║            UDP vs SRT — BICSI CALA 2026             ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

show_status() {
    local status
    status=$(docker exec video-source tc qdisc show dev eth0 2>/dev/null | grep netem)
    if [ -n "$status" ]; then
        echo -e "  ${RED}${BOLD}⚡ Impairment activo:${NC} ${YELLOW}${status}${NC}"
    else
        echo -e "  ${GREEN}${BOLD}✅ Red limpia${NC} — Sin impairments activos"
    fi
    echo ""
}

show_menu() {
    echo -e "  ${BOLD}── Packet Loss ──────────────────────────────────${NC}"
    echo -e "  ${DIM}[1]${NC}  🟢 Packet Loss leve        ${DIM}(10%)${NC}"
    echo -e "  ${DIM}[2]${NC}  🟡 Packet Loss moderado     ${DIM}(30%)${NC}"
    echo -e "  ${DIM}[3]${NC}  🔴 Packet Loss severo       ${DIM}(50%)${NC}"
    echo ""
    echo -e "  ${BOLD}── Jitter ───────────────────────────────────────${NC}"
    echo -e "  ${DIM}[4]${NC}  🟢 Jitter leve              ${DIM}(100ms ± 50ms)${NC}"
    echo -e "  ${DIM}[5]${NC}  🟡 Jitter moderado          ${DIM}(200ms ± 100ms)${NC}"
    echo -e "  ${DIM}[6]${NC}  🔴 Jitter severo            ${DIM}(500ms ± 300ms)${NC}"
    echo ""
    echo -e "  ${BOLD}── Combinado ────────────────────────────────────${NC}"
    echo -e "  ${DIM}[7]${NC}  💥 Loss + Jitter            ${DIM}(30% loss + 200ms ± 100ms)${NC}"
    echo ""
    echo -e "  ${BOLD}── Control ──────────────────────────────────────${NC}"
    echo -e "  ${DIM}[0]${NC}  🧹 Restaurar red limpia"
    echo -e "  ${DIM}[q]${NC}  🚪 Salir"
    echo ""
}

apply_impairment() {
    docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
    docker exec video-source tc qdisc add dev eth0 root netem $1
}

run_loop() {
    while true; do
        show_header
        show_status
        show_menu
        echo -ne "  ${BOLD}Selecciona una opción: ${NC}"
        read -r choice

        case $choice in
            1)
                apply_impairment "loss 10%"
                echo -e "\n  ${GREEN}✅ Packet Loss 10% aplicado${NC}"
                ;;
            2)
                apply_impairment "loss 30%"
                echo -e "\n  ${YELLOW}✅ Packet Loss 30% aplicado${NC}"
                ;;
            3)
                apply_impairment "loss 50%"
                echo -e "\n  ${RED}✅ Packet Loss 50% aplicado${NC}"
                ;;
            4)
                apply_impairment "delay 100ms 50ms distribution normal"
                echo -e "\n  ${GREEN}✅ Jitter 100ms ± 50ms aplicado${NC}"
                ;;
            5)
                apply_impairment "delay 200ms 100ms distribution normal"
                echo -e "\n  ${YELLOW}✅ Jitter 200ms ± 100ms aplicado${NC}"
                ;;
            6)
                apply_impairment "delay 500ms 300ms distribution normal"
                echo -e "\n  ${RED}✅ Jitter 500ms ± 300ms aplicado${NC}"
                ;;
            7)
                apply_impairment "loss 30% delay 200ms 100ms distribution normal"
                echo -e "\n  ${RED}💥 Loss 30% + Jitter 200ms ± 100ms aplicado${NC}"
                ;;
            0)
                docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
                echo -e "\n  ${GREEN}🧹 Red restaurada${NC}"
                ;;
            q|Q)
                docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
                echo -e "\n  ${GREEN}🧹 Red restaurada. ¡Hasta luego!${NC}"
                exit 0
                ;;
            *)
                echo -e "\n  ${RED}❌ Opción no válida${NC}"
                ;;
        esac
        echo ""
        echo -ne "  ${DIM}Presiona Enter para continuar...${NC}"
        read -r
    done
}

run_loop
