#!/usr/bin/env bash
# ==============================================================================
# 🛑 Desativa dispositivos problemáticos em /proc/acpi/wakeup
# Evita que o computador acorde sozinho logo após ser suspenso.
# ==============================================================================

if [ -f /proc/acpi/wakeup ]; then
    # Dispositivos clássicos que causam acordar instantâneo ou espúrio:
    # GLAN (Ethernet Wake-on-LAN), GPP0/GPP8/GP12/GP13 (PCIe Bridges),
    # XHC0/XHC (USB Host), PTXH/PT29 (Chipset AMD 500 Series USB 3.1 / Switch)
    for dev in GLAN GPP0 GPP8 GP12 GP13 PEG0 XHC0 XHC PTXH PT29; do
        if grep -q "^$dev.*enabled" /proc/acpi/wakeup 2>/dev/null; then
            echo "$dev" > /proc/acpi/wakeup 2>/dev/null || true
        fi
    done
fi
