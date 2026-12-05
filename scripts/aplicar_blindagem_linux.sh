#!/usr/bin/env bash
# ==============================================================================
# aplicar_blindagem_linux.sh
# Aplica blindagem anti-pornografia em 4 camadas (Arch/CachyOS + NetworkManager):
#   1. DNS CleanBrowsing Family + DNS-over-TLS via systemd-resolved e NetworkManager
#   2. Bloqueio local via /etc/hosts (domínios adultos e vetores de recaída)
#   3. Políticas gerenciadas nos navegadores (Brave, Chromium, Chrome)
#   4. Separação de privilégios sudo (Lockbox no root vs WORK_CMDS para dev/update)
#
# Uso:
#   LOCKBOX_PASS='SUA_SENHA_LOCKBOX' sudo -E bash scripts/aplicar_blindagem_linux.sh
#   bash scripts/aplicar_blindagem_linux.sh --help
# ==============================================================================
set -euo pipefail

DRY_RUN=false
KEEP_X=false
TARGET_USER="${SUDO_USER:-${USER:-$(id -un)}}"

usage() {
  cat <<'EOF'
Uso: aplicar_blindagem_linux.sh [OPÇÕES]

Aplica a blindagem anti-pornografia em 4 camadas e configura a separação
entre senha Lockbox (root/bloqueios) e comandos de desenvolvimento (WORK_CMDS).

Opções:
  -h, --help      Mostra esta ajuda e sai
  --dry-run       Mostra o que seria aplicado sem alterar o sistema
  --keep-x        Não bloqueia x.com e twitter.com no /etc/hosts

Variáveis de ambiente:
  LOCKBOX_PASS    Senha forte de lockbox para o usuário root (opcional; se omitida,
                  solicita interativamente quando executando fora de --dry-run)
  TARGET_USER     Usuário comum liberado em WORK_CMDS (padrão: $SUDO_USER ou $USER)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --keep-x)
      KEEP_X=true
      shift
      ;;
    *)
      echo "Opção desconhecida: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "$DRY_RUN" == false && "$(id -u)" -ne 0 ]]; then
  echo "Erro: execute com sudo (ex: sudo -E bash $0)." >&2
  exit 1
fi

if [[ "$TARGET_USER" == "root" || -z "$TARGET_USER" ]]; then
  echo "Erro: TARGET_USER inválido ('$TARGET_USER'). Defina TARGET_USER=<seu_usuario>." >&2
  exit 1
fi

# Lista de domínios bloqueados localmente no /etc/hosts
DOMAINS=(
  reddit.com www.reddit.com old.reddit.com new.reddit.com
  instagram.com www.instagram.com
  tiktok.com www.tiktok.com
  onlyfans.com www.onlyfans.com
  fansly.com www.fansly.com
  privacy.com.br www.privacy.com.br
  pornhub.com www.pornhub.com
  xvideos.com www.xvideos.com
  xnxx.com www.xnxx.com
  redtube.com www.redtube.com
  xhamster.com www.xhamster.com
  spankbang.com www.spankbang.com
  eporner.com www.eporner.com
  chaturbate.com www.chaturbate.com
  stripchat.com www.stripchat.com
  youporn.com www.youporn.com
  brazzers.com www.brazzers.com
  rule34.xxx www.rule34.xxx
  erome.com www.erome.com
  coomer.su www.coomer.su
  kemono.su www.kemono.su
)

if [[ "$KEEP_X" == false ]]; then
  DOMAINS+=(x.com www.x.com twitter.com www.twitter.com)
fi

if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Usuário alvo (WORK_CMDS): $TARGET_USER"
  echo "[DRY-RUN] Bloquear X/Twitter: $([[ "$KEEP_X" == false ]] && echo sim || echo não)"
  echo "[DRY-RUN] 1) Criaria /etc/systemd/resolved.conf.d/cleanbrowsing-family.conf"
  echo "[DRY-RUN] 2) Configuraria DNS CleanBrowsing Family nas conexões NetworkManager (ethernet/wifi)"
  echo "[DRY-RUN] 3) Atualizaria bloco BLINDAGEM_ANTI_PORNOGRAFIA em /etc/hosts (${#DOMAINS[@]} domínios)"
  echo "[DRY-RUN] 4) Criaria blindagem.json em /etc/{brave,chromium,opt/chrome}/policies/managed/"
  echo "[DRY-RUN] 5) Configuraria /etc/sudoers.d/99-targetpw com Defaults targetpw e WORK_CMDS"
  exit 0
fi

# Solicita senha lockbox se não vier por ambiente
if [[ -z "${LOCKBOX_PASS:-}" ]]; then
  read -r -s -p "Digite a senha Lockbox para o usuário root (não será exibida): " LOCKBOX_PASS
  echo ""
  read -r -s -p "Confirme a senha Lockbox: " LOCKBOX_PASS_CONFIRM
  echo ""
  if [[ -z "$LOCKBOX_PASS" || "$LOCKBOX_PASS" != "$LOCKBOX_PASS_CONFIRM" ]]; then
    echo "Erro: senha vazia ou não confere." >&2
    exit 1
  fi
fi

echo "==> [1/5] Configurando DNS CleanBrowsing Family + DoT no systemd-resolved..."
install -d -m 0755 /etc/systemd/resolved.conf.d
rm -f /etc/systemd/resolved.conf.d/cleanbrowsing-family.conf.disabled
cat <<'EOF' > /etc/systemd/resolved.conf.d/cleanbrowsing-family.conf
[Resolve]
DNS=185.228.168.168#family-filter-dns.cleanbrowsing.org 185.228.169.168#family-filter-dns.cleanbrowsing.org 2a0d:2a00:1::#family-filter-dns.cleanbrowsing.org 2a0d:2a00:2::#family-filter-dns.cleanbrowsing.org
FallbackDNS=
DNSOverTLS=yes
EOF

echo "==> [2/5] Configurando DNS CleanBrowsing Family nas conexões do NetworkManager..."
if command -v nmcli >/dev/null 2>&1; then
  while IFS=: read -r conn_name conn_type; do
    [[ -z "$conn_name" ]] && continue
    if [[ "$conn_type" == "802-3-ethernet" || "$conn_type" == "802-11-wireless" ]]; then
      echo "    - Atualizando conexão: $conn_name ($conn_type)"
      nmcli connection modify "$conn_name" \
        ipv4.dns "185.228.168.168#family-filter-dns.cleanbrowsing.org 185.228.169.168#family-filter-dns.cleanbrowsing.org" \
        ipv4.ignore-auto-dns yes \
        ipv6.dns "2a0d:2a00:1::#family-filter-dns.cleanbrowsing.org 2a0d:2a00:2::#family-filter-dns.cleanbrowsing.org" \
        ipv6.ignore-auto-dns yes
      nmcli connection up "$conn_name" >/dev/null 2>&1 || true
    fi
  done < <(nmcli -t -f NAME,TYPE connection show)
fi

systemctl enable --now systemd-resolved >/dev/null 2>&1 || true
systemctl restart systemd-resolved

echo "==> [3/5] Atualizando /etc/hosts..."
cp -f /etc/hosts /etc/hosts.pre-blindagem.bak
sed -i '/# >>> BLINDAGEM_ANTI_PORNOGRAFIA_START/,/# <<< BLINDAGEM_ANTI_PORNOGRAFIA_END/d' /etc/hosts
{
  echo "# >>> BLINDAGEM_ANTI_PORNOGRAFIA_START"
  echo "# Bloqueio local gerenciado por scripts/aplicar_blindagem_linux.sh"
  for d in "${DOMAINS[@]}"; do
    echo "0.0.0.0 $d"
  done
  echo "# <<< BLINDAGEM_ANTI_PORNOGRAFIA_END"
} >> /etc/hosts
cp -f /etc/hosts /etc/hosts.blindagem.bak

echo "==> [4/5] Aplicando políticas gerenciadas nos navegadores..."
POLICY_JSON='{
  "DnsOverHttpsMode": "off",
  "IncognitoModeAvailability": 1,
  "BrowserGuestModeEnabled": false,
  "BrowserAddPersonEnabled": false,
  "ForceGoogleSafeSearch": true
}'
for dir in /etc/brave/policies/managed /etc/chromium/policies/managed /etc/opt/chrome/policies/managed; do
  install -d -m 0755 "$dir"
  rm -f "$dir/blindagem.json.disabled"
  printf '%s\n' "$POLICY_JSON" > "$dir/blindagem.json"
  chmod 0644 "$dir/blindagem.json"
done

echo "==> [5/5] Configurando separação de privilégios sudo (Lockbox vs WORK_CMDS)..."
TMP_SUDOERS="$(mktemp)"
trap 'rm -f "$TMP_SUDOERS"' EXIT
cat <<EOF > "$TMP_SUDOERS"
Defaults targetpw
Cmnd_Alias WORK_CMDS = /usr/bin/pacman, /usr/bin/systemctl, /usr/bin/docker, /usr/bin/mount, /usr/bin/umount, /usr/bin/journalctl, /usr/bin/kill, /usr/bin/pkill, /usr/bin/ip, /usr/bin/ss, /usr/bin/lsblk, /usr/bin/btrfs
$TARGET_USER ALL=(root) NOPASSWD: WORK_CMDS
EOF
chmod 0440 "$TMP_SUDOERS"
visudo -cf "$TMP_SUDOERS"
install -m 0440 "$TMP_SUDOERS" /etc/sudoers.d/99-targetpw

echo "root:${LOCKBOX_PASS}" | chpasswd

echo ""
echo "Blindagem aplicada com sucesso!"
echo "- DNS ativo: CleanBrowsing Family + DNS-over-TLS"
echo "- /etc/hosts: ${#DOMAINS[@]} domínios bloqueados"
echo "- Navegadores: DnsOverHttpsMode=off, Incognito bloqueado, ForceGoogleSafeSearch=true"
echo "- Sudo: WORK_CMDS liberado para '$TARGET_USER'; alterações de sistema exigem senha Lockbox (root)."
