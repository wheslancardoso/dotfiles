# Blindagem Anti-Pornografia & Lockbox (`sudo` Separado)

Este documento descreve a configuração padrão aplicada pelo script [`scripts/aplicar_blindagem_linux.sh`](file:///home/lan/dotfiles/scripts/aplicar_blindagem_linux.sh) para manter proteção em 4 camadas em qualquer máquina Arch/CachyOS.

## Camadas de Proteção

1. **DNS Filtrado (CleanBrowsing Family + DNS-over-TLS):**
   - `/etc/systemd/resolved.conf.d/cleanbrowsing-family.conf` força `185.228.168.168`, `185.228.169.168`, `2a0d:2a00:1::` e `2a0d:2a00:2::` (`family-filter-dns.cleanbrowsing.org`) com `DNSOverTLS=yes` e `FallbackDNS=` vazio.
   - Todas as conexões Ethernet/Wi-Fi no `NetworkManager` recebem os mesmos servidores DNS e `ignore-auto-dns yes`.

2. **Bloqueio Local (`/etc/hosts`):**
   - Bloco idempotente delimitado por `# >>> BLINDAGEM_ANTI_PORNOGRAFIA_START` e `# <<< BLINDAGEM_ANTI_PORNOGRAFIA_END` apontando domínios adultos e vetores de recaída (Reddit, Instagram, TikTok, X/Twitter, OnlyFans, etc.) para `0.0.0.0`.
   - Use `--keep-x` caso precise manter `x.com` e `twitter.com` liberados.

3. **Políticas Gerenciadas nos Navegadores (Brave, Chromium, Chrome):**
   - `/etc/{brave,chromium,opt/chrome}/policies/managed/blindagem.json`:
     - `DnsOverHttpsMode: "off"` (impede bypass do DNS do sistema via DoH)
     - `IncognitoModeAvailability: 1` (desabilita aba anônima)
     - `BrowserGuestModeEnabled: false`
     - `BrowserAddPersonEnabled: false`
     - `ForceGoogleSafeSearch: true`

4. **Separação de Privilégios (`sudo` Lockbox vs Desenvolvimento):**
   - `/etc/sudoers.d/99-targetpw` ativa `Defaults targetpw` e libera `WORK_CMDS` (`pacman`, `systemctl`, `docker`, `mount`, `umount`, `journalctl`, `kill`, `pkill`, `ip`, `ss`, `lsblk`, `btrfs`) para o usuário comum sem precisar da senha Lockbox.
   - Qualquer alteração administrativa fora de `WORK_CMDS` (como editar `/etc/hosts`, alterar `nmcli`, remover políticas ou editar `resolved.conf.d`) exige a senha do `root` (Lockbox).

## Como Replicar em Outra Máquina

```bash
cd ~/dotfiles
chmod +x scripts/aplicar_blindagem_linux.sh

# Modo simulação (não altera nada):
bash scripts/aplicar_blindagem_linux.sh --dry-run

# Aplicação real (solicita a senha Lockbox de forma oculta ou recebe via LOCKBOX_PASS):
sudo -E bash scripts/aplicar_blindagem_linux.sh
```

> **Segurança:** Nenhuma senha é armazenada neste repositório. Informe a senha Lockbox apenas no momento da execução (ou via variável `LOCKBOX_PASS`).
