# 🧠 CONTEXTO SOBERANO & DIRETRIZES DO REPOSITÓRIO (`dotfiles`)

Este repositório (`~/dotfiles`) é a base unificada de infraestrutura, desktop e desenvolvimento do ecossistema **Arch Linux / CachyOS + Hyprland + LazyVim + Yazi + Antigravity + Chezmoi**, com suporte a **Arch nativo, Arch WSL, Ubuntu/Debian e VMs Hyper-V**.

> **Nota de Preservação:** As regras operacionais originais continuam em [`RULES.md`](file:///home/lan/dotfiles/RULES.md) e o guia do usuário em [`README.md`](file:///home/lan/dotfiles/README.md). Este arquivo consolida o contexto arquitetural, convenções e estado atual do sistema para agentes de IA.

---

## 1. IDENTIDADE, IDIOMA E SEGURANÇA
- **Idioma obrigatório:** Responda, comente código e escreva commits (Conventional Commits) em **Português do Brasil (`pt-BR`)**.
- **Hardware principal:** Ryzen 7 5700X + RTX 5060 (lembrar o usuário de `ia-stop` para liberar VRAM após tarefas pesadas de IA local).
- **Portabilidade obrigatória:** NUNCA hardcode `/home/lan/...` em scripts ou configs. Use `$HOME` em shell/conf e `os.getenv("HOME")` em Lua.
- **Proteção contra falhas:** Nunca use `rm -rf` indiscriminado; para arquivos do usuário, prefira `trash-put`.
- **Limpeza de disco (NÃO APAGAR):** Ao investigar uso de disco, **nunca** remova `.cache/codex-runtimes`, `.cache/huggingface`, diretórios de `apex-reader` / `zen-reader`, nem perfis ativos do Brave no `psd` (`~/.config/BraveSoftware/Brave-Browser*`).

---

## 2. ARQUITETURA DO REPOSITÓRIO & CHEZMOI
- **Chezmoi + Symlinks:** `.chezmoiroot` aponta para `home/`, e `.chezmoi.toml.tmpl` habilita symlinks para hot-reload imediato em `~/.config/` (`dot_config/`), `dot_zshrc`, `dot_bashrc`, `dot_gitconfig`, `dot_ideavimrc`.
- **Setup Modular (`setup.sh`):** Orquestra `scripts/setup/00-preflight.sh` até `05-agr-antigravity.sh`:
  - Perfis: `--full` (padrão Arch nativo), `--dev` (padrão Arch WSL), `--work` (enxuto: Hyprland + Dev/AGR + Hyper-V usando `packages/pacman-work.txt`).
  - Flags: `--non-interactive` (`-y`), `--with-desktop`, `--hyperv` / `--no-hyperv` (VM Hyper-V usa `llvmpipe`, sem NVIDIA, `Virtual-1` em `1920x1080@60`), `--agr`, `--clone-portais`.
  - Ubuntu/Debian: redireciona automaticamente para `scripts/setup-ubuntu.sh`.
- **Persistência Vitalícia:**
  - Pacotes nativos ➔ `packages/pacman-native.txt` (ou `packages/pacman-work.txt` no perfil work).
  - Pacotes AUR ➔ `packages/pacman-aur.txt`.
  - Serviços systemd ➔ registrar nos arrays `usr_services` / `sys_services` de `setup.sh` (ou módulo correspondente).
- **Autenticação GitHub & Antigravity:**
  - `scripts/setup-github-auth.sh` autentica `git` e `gh` via PAT cifrado (AES-256-CBC/PBKDF2).
  - Antigravity IDE/CLI instalado em `/opt/Antigravity` com `chmod 4755 /opt/Antigravity/chrome-sandbox` (automação em `scripts/install-antigravity-tar.sh`).

---

## 3. HYPRLAND (LUA + CONF) & LEI DO `hypr-keys`
- **Configuração Híbrida (Lua + `.conf`):** O compositor foi migrado para módulos Lua em `home/dot_config/hypr/` (`hyprland.lua`, `keybinds.lua`, `monitors.lua`, `rules.lua`, `settings.lua`, `animations.lua`, `autostart.lua`, `decorations.lua`, `env.lua`, `workspaces.lua`), mantendo compatibilidade com `hyprland.conf`, `monitors.conf`, `UserConfigs/UserKeybinds.conf`, `UserConfigs/UserSettings.conf` e `configs/SystemSettings.conf`.
- **Índice Mestre (SSOT):** Consulte [`docs/HYPRLAND_ECOSYSTEM_MASTER_INDEX.md`](file:///home/lan/dotfiles/docs/HYPRLAND_ECOSYSTEM_MASTER_INDEX.md) antes de propor atalhos ou scratchpads.
- **Lei Obrigatória `hypr-keys`:**
  1. **Nunca** crie ou altere atalhos no Hyprland sem antes rodar `hypr-keys check <tecla>` ou `hypr-keys free <mod>`.
  2. Ao substituir tecla ocupada, inclua `unbind = <MOD>, <TECLA_MAIUSCULA>` e `unbind = <MOD>, <TECLA_MINUSCULA>` antes do novo `bindd`.
  3. Após editar, execute `hyprctl reload`, `hypr-keys check <tecla>` e `hypr-keys conflicts`.
- **Fullscreen / Cores:** O glitch de tela acinzentada/escurecida no `Mod + F` foi corrigido em `monitors.lua`, `monitors.conf`, `UserSettings.conf` e `configs/SystemSettings.conf` — preserve essas configurações de cor/VRR.

---

## 4. LAZYVIM (NEOVIM), YAZI & ÁUDIO
- **LazyVim (`home/dot_config/nvim/`):** Inclui `neovim-power-mode` (com ajuste de `screenpos`/`winrestview` para manter folga acima do `fire_wall`, equalizer, combo radiante, tremor horizontal), `mini.animate` e flash ao salvar. Valide alterações Lua com `luac -p` e `nvim --headless`.
- **Yazi (`home/dot_config/yazi/`):** Customizado em `init.lua`, `yazi.toml`, `keymap.toml`, além de scripts auxiliares (`scripts/yazi-actions.sh`, `scripts/yazi-fzf.sh`, `scripts/yazi-float.sh`) e guia em `docs/yazi_cheatsheet.md`.
- **Áudio Headset:** Preset `Podcast_Studio_Mic.json` no EasyEffects (`~/.local/share/easyeffects/input/`).

---

## 5. TAXONOMIA DE DIRETÓRIOS, SCRIPTS & SUBPROJETOS
- **Storage (`/mnt/dados/` Btrfs NVMe):** `00_Inbox_Triagem`, `01_Pessoal_e_Vida`, `02_Estudos_e_Concursos`, `04_Desenvolvimento_e_Codigo`, `05_Design_Midia_e_Criacao`, `06_Backups_ISOs_e_Sistemas`. Pastas na `$HOME` devem ser lowercase (`~/downloads`, `~/documentos`, `~/imagens`). Transferências externas via `rsync -ahP --inplace --info=progress2`.
- **Padrão de Scripts (`scripts/nome.sh`):** `#!/usr/bin/env bash`, `set -euo pipefail`, suporte a `--help`/`-h`, `chmod +x`, aliases em `home/dot_zshrc` e `home/dot_bashrc`, e registro em `scripts/cheat-keys.sh` se houver novo atalho.
- **Organizador Python (`scripts/organizador/`):** Classificação automática na taxonomia `00_`..`06_` com rollback (`--undo`).
- **Suíte Pedagógica (`templates-lab/docs/`):** Documentação modular AlgaWorks × AGR-Docs × Modern Vanilla (5 módulos + `README.md`, validada por `templates-lab/scripts/verify_docs_suite.py`; detalhes em `.agents/PROJECT.md`).
- **Rclone & NotebookLM:** Se `rclone listremotes` não tiver `gdrive:`, use `bash ~/dotfiles/scripts/gdrive-mount.sh setup`; para sync de contexto, `python3 ~/dotfiles/scripts/notebooklm-sync.py`.

---

## 6. VALIDAÇÃO OBRIGATÓRIA ANTES DE COMMITAR
- **Bash:** `bash -n arquivo.sh`
- **Lua (Hyprland/Nvim):** `luac -p arquivo.lua` (e `nvim --headless` para plugins Neovim)
- **Python:** `python3 -m py_compile arquivo.py`
- **Waybar:** JSONC válido; **Hyprland:** `hyprctl reload` + `hypr-keys conflicts`
- **Git:** Conventional Commits em `pt-BR` (`feat(...)`, `fix(...)`, `perf(...)`, `refactor(...)`, `docs(...)`, `chore(...)`).

---

## 7. BLINDAGEM ANTI-PORNOGRAFIA & SUDO LOCKBOX
- **SSOT & Script de Replicação:** [`scripts/aplicar_blindagem_linux.sh`](file:///home/lan/dotfiles/scripts/aplicar_blindagem_linux.sh) e [`docs/BLINDAGEM_ANTI_PORNOGRAFIA.md`](file:///home/lan/dotfiles/docs/BLINDAGEM_ANTI_PORNOGRAFIA.md).
- **4 Camadas Ativas:**
  1. **DNS:** CleanBrowsing Family + `DNSOverTLS=yes` em `/etc/systemd/resolved.conf.d/cleanbrowsing-family.conf` e conexões Ethernet/Wi-Fi do `NetworkManager`.
  2. **`/etc/hosts`:** bloco gerenciado `BLINDAGEM_ANTI_PORNOGRAFIA_START`..`END` bloqueando domínios adultos e vetores de recaída (`0.0.0.0`).
  3. **Navegadores:** `/etc/{brave,chromium,opt/chrome}/policies/managed/blindagem.json` (`DnsOverHttpsMode=off`, aba anônima/convidado desabilitados, `ForceGoogleSafeSearch=true`).
  4. **Separação de `sudo`:** `/etc/sudoers.d/99-targetpw` usa `Defaults targetpw` (alterações administrativas/bloqueios exigem a senha Lockbox do `root`) enquanto `WORK_CMDS` (`pacman`, `systemctl`, `docker`, `mount`, `umount`, `journalctl`, `kill`, `pkill`, `ip`, `ss`, `lsblk`, `btrfs`) fica liberado para dev/atualizações do usuário comum.
- **Diretriz para Agentes:** Nunca desabilite, remova ou crie bypass para a blindagem sem pedido explícito do usuário com a senha Lockbox. Nunca armazene senhas em texto claro no repositório. Em máquina nova, aplique com `sudo -E bash scripts/aplicar_blindagem_linux.sh`.
