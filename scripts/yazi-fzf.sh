#!/usr/bin/env bash
# ==============================================================================
# ⚡ YAZI FUZZY JUMP & LIVE RIPGREP — Busca Cirúrgica Recursiva com FZF
# Modos:
#   - files   (padrão, atalho Z)      : Busca recursiva de arquivos/pastas (fd + fzf)
#   - content (atalho Ctrl+F / g r)   : Busca interativa de texto dentro dos arquivos (rg + fzf)
# ==============================================================================

set -euo pipefail

MODE="${1:-files}"

if [[ "$MODE" == "content" ]]; then
    RG_PREFIX="rg --column --line-number --no-heading --color=always --smart-case --hidden --glob '!.git' --glob '!node_modules' --glob '!.cache'"

    SELECTED=$(fzf \
        --ansi \
        --disabled \
        --query="" \
        --delimiter=":" \
        --prompt="🔎 Ripgrep Conteúdo > " \
        --header="[ENTER] Revelar no Yazi • [Ctrl+E] Abrir no Editor (${EDITOR:-nvim}) na Linha • [ESC] Sair" \
        --bind="start:reload:$RG_PREFIX {q} || true" \
        --bind="change:reload:sleep 0.05; $RG_PREFIX {q} || true" \
        --bind="ctrl-e:execute(${EDITOR:-nvim} +{2} {1})" \
        --preview='bat --style=numbers --color=always --highlight-line {2} {1} 2>/dev/null || cat {1} 2>/dev/null' \
        --preview-window="right:55%:wrap:+{2}-/2" \
        --height=100% \
        --layout=reverse || true)

    if [[ -n "$SELECTED" ]]; then
        FILE_PATH="${SELECTED%%:*}"
        if [[ -n "$FILE_PATH" ]]; then
            ya emit reveal "$FILE_PATH"
        fi
    fi
else
    FD_BASE="fd --follow --exclude .git --exclude node_modules --exclude .cache"
    CMD_ALL="$FD_BASE --hidden"
    CMD_NO_HIDDEN="$FD_BASE"

    SELECTED=$(fzf \
        --prompt="⚡ Yazi Jump > " \
        --header="[ENTER] Revelar no Yazi • [Ctrl+H] Alternar Ocultos • [Ctrl+D] Só Pastas • [Ctrl+F] Só Arquivos" \
        --bind="start:reload($CMD_ALL)" \
        --bind="ctrl-h:transform:[[ \$FZF_PROMPT =~ 'Ocultos' ]] && echo 'change-prompt(⚡ Yazi Jump > )+reload($CMD_NO_HIDDEN)' || echo 'change-prompt(👁️ [Ocultos] Yazi Jump > )+reload($CMD_ALL)'" \
        --bind="ctrl-d:change-prompt(📁 [Pastas] Yazi Jump > )+reload($FD_BASE --type d --hidden)" \
        --bind="ctrl-f:change-prompt(📄 [Arquivos] Yazi Jump > )+reload($FD_BASE --type f --hidden)" \
        --preview='if [ -d {} ]; then eza --tree --color=always --level=2 {} 2>/dev/null | head -100; else bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || cat {} 2>/dev/null; fi' \
        --preview-window="right:55%:wrap" \
        --height=100% \
        --layout=reverse || true)

    if [[ -n "$SELECTED" ]]; then
        ya emit reveal "$SELECTED"
    fi
fi
