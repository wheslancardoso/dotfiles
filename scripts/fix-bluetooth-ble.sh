#!/usr/bin/env bash
# Habilita Bluetooth Low Energy (BLE) + Clássico (ControllerMode = dual)
# Necessário para teclados/mouses BLE como Logitech Pebble K380s.
set -euo pipefail

sudo sed -i 's/^ControllerMode = bredr/ControllerMode = dual/' /etc/bluetooth/main.conf
sudo systemctl restart bluetooth
echo "Bluetooth atualizado para ControllerMode = dual (Clássico + BLE)."
