#!/usr/bin/env bash
# ==============================================================================
# ⚡ YAZI ELITE ACTIONS — Motor de Ações Forenses, Dev & Mídia
# ==============================================================================
set -euo pipefail

action="${1:-help}"
target="${2:-$PWD}"

case "$action" in
    ocr)
        if [[ ! -f "$target" ]]; then
            echo "Arquivo inválido para OCR!"
            sleep 1
            exit 1
        fi
        echo -e "\033[1;34m🔍 Executando OCR Forense (Tesseract)...\033[0m"
        tmp_txt="/tmp/yazi_ocr_$(date +%s)"
        # Tenta português + inglês
        tesseract "$target" "$tmp_txt" -l por+eng 2>/dev/null || tesseract "$target" "$tmp_txt" 2>/dev/null
        if [[ -f "${tmp_txt}.txt" ]]; then
            cat "${tmp_txt}.txt" | wl-copy
            lines=$(wc -l < "${tmp_txt}.txt")
            chars=$(wc -m < "${tmp_txt}.txt")
            rm -f "${tmp_txt}.txt"
            notify-send -a "Yazi OCR" "✓ Texto Extraído Copiado!" "$lines linhas ($chars caracteres) copiados para o clipboard." 2>/dev/null || true
            echo -e "\033[1;32m✓ Texto extraído e copiado para o clipboard ($lines linhas)!\033[0m"
            sleep 0.8
        else
            echo "Falha ao processar OCR."
            sleep 1
        fi
        ;;

    qr-share)
        local_ip=$(ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}' || hostname -I | awk '{print $1}')
        port=8080
        target_dir="$target"
        if [[ -f "$target_dir" ]]; then
            target_dir="$(dirname "$target_dir")"
        fi
        share_url="http://${local_ip}:${port}/"

        clear
        echo -e "\033[1;35m====================================================\033[0m"
        echo -e "\033[1;32m 🌐 YAZI LOCAL AIR-DROP — Servidor Web & QR Code\033[0m"
        echo -e "\033[1;35m====================================================\033[0m"
        echo -e "Pasta Compartilhada: \033[1;34m$target_dir\033[0m"
        echo -e "Acesse na mesma rede Wi-Fi / LAN em:"
        echo -e "\033[1;33m👉 $share_url\033[0m"
        echo ""
        if command -v qrencode >/dev/null 2>&1; then
            qrencode -t ANSI256 "$share_url"
        fi
        echo ""
        echo -e "\033[1;31m[Ctrl+C] Encerrar Compartilhamento\033[0m"
        echo "----------------------------------------------------"
        python3 -m http.server "$port" -d "$target_dir" || true
        ;;

    sha256)
        if [[ ! -f "$target" ]]; then
            echo "Selecione um arquivo válido!"
            sleep 1
            exit 1
        fi
        echo -e "\033[1;34m🔒 Calculando SHA-256...\033[0m"
        hash_val=$(sha256sum "$target" | awk '{print $1}')
        echo "$hash_val" | wl-copy
        notify-send -a "Yazi Hashes" "🔒 SHA-256 Copiado!" "$(basename "$target"):\n$hash_val" 2>/dev/null || true
        echo -e "Arquivo: \033[1;32m$(basename "$target")\033[0m"
        echo -e "SHA-256: \033[1;33m$hash_val\033[0m"
        echo -e "\033[1;32m✓ Hash copiado para a área de transferência!\033[0m"
        sleep 1.2
        ;;

    md5)
        if [[ ! -f "$target" ]]; then
            echo "Selecione um arquivo válido!"
            sleep 1
            exit 1
        fi
        echo -e "\033[1;34m🔒 Calculando MD5...\033[0m"
        hash_val=$(md5sum "$target" | awk '{print $1}')
        echo "$hash_val" | wl-copy
        notify-send -a "Yazi Hashes" "🔒 MD5 Copiado!" "$(basename "$target"):\n$hash_val" 2>/dev/null || true
        echo -e "Arquivo: \033[1;32m$(basename "$target")\033[0m"
        echo -e "MD5:     \033[1;33m$hash_val\033[0m"
        echo -e "\033[1;32m✓ Hash MD5 copiado para a área de transferência!\033[0m"
        sleep 1.2
        ;;

    copy-content)
        if [[ ! -f "$target" ]]; then
            echo "Selecione um arquivo de texto válido!"
            sleep 1
            exit 1
        fi
        cat "$target" | wl-copy
        lines=$(wc -l < "$target" 2>/dev/null || echo 0)
        notify-send -a "Yazi Clipboard" "📋 Conteúdo Copiado!" "$(basename "$target") ($lines linhas) copiado." 2>/dev/null || true
        echo -e "\033[1;32m✓ Conteúdo de $(basename "$target") copiado para o clipboard!\033[0m"
        sleep 0.6
        ;;

    copy-base64)
        if [[ ! -f "$target" ]]; then
            echo "Selecione um arquivo válido!"
            sleep 1
            exit 1
        fi
        base64 -w 0 "$target" | wl-copy
        notify-send -a "Yazi Clipboard" "🧬 Base64 Copiado!" "$(basename "$target") codificado em Base64 no clipboard." 2>/dev/null || true
        echo -e "\033[1;32m✓ $(basename "$target") copiado em Base64 para o clipboard!\033[0m"
        sleep 0.6
        ;;

    copy-image)
        if [[ ! -f "$target" ]]; then
            echo "Selecione uma imagem válida!"
            sleep 1
            exit 1
        fi
        # Converte para PNG em memória se necessário para garantir compatibilidade com wl-copy -t image/png
        ffmpeg -v error -i "$target" -f image2pipe -vcodec png - | wl-copy -t image/png 2>/dev/null || wl-copy -t image/png < "$target"
        notify-send -a "Yazi Clipboard" "🖼️ Imagem Copiada!" "Pronta para colar com Ctrl+V no Discord/Navegador." 2>/dev/null || true
        echo -e "\033[1;32m✓ Imagem copiada como bitmap PNG para o clipboard!\033[0m"
        sleep 0.6
        ;;

    disk-usage)
        target_dir="$target"
        if [[ -f "$target_dir" ]]; then
            target_dir="$(dirname "$target_dir")"
        fi
        gdu "$target_dir"
        ;;

    trash-put)
        if [[ -e "$target" ]]; then
            trash-put "$target"
            notify-send -a "Yazi" "🗑️ Enviado para a Lixeira" "$(basename "$target") movido para a lixeira." 2>/dev/null || true
        fi
        ;;

    trash-restore)
        echo -e "\033[1;33m🗑️ Restaurando arquivos da Lixeira...\033[0m"
        trash-restore || true
        ;;

    trash-empty)
        trash_dir="${XDG_DATA_HOME:-$HOME/.local/share}/Trash"
        if command -v trash-list >/dev/null 2>&1; then
            count=$(trash-list 2>/dev/null | wc -l || echo 0)
        else
            count=$(find "$trash_dir/files" -mindepth 1 -maxdepth 1 2>/dev/null | wc -l || echo 0)
        fi
        size=$(du -sh "$trash_dir/files" 2>/dev/null | awk '{print $1}' || echo "0B")
        [[ -z "$size" ]] && size="0B"

        echo -e "\033[1;31m====================================================\033[0m"
        echo -e "\033[1;33m 🗑️  ESVAZIAR LIXEIRA DO SISTEMA\033[0m"
        echo -e "\033[1;31m====================================================\033[0m"
        echo -e "Itens na lixeira : \033[1;36m$count\033[0m"
        echo -e "Espaço ocupado   : \033[1;35m$size\033[0m"
        echo ""
        if [[ "$count" -eq 0 ]]; then
            echo -e "\033[1;32m✓ A lixeira já está vazia!\033[0m"
            sleep 1
            exit 0
        fi
        read -r -p "Deseja esvaziar permanentemente a lixeira ($count itens, $size)? [s/N]: " resp
        if [[ "$resp" =~ ^[sSyY]$ ]]; then
            if command -v trash-empty >/dev/null 2>&1; then
                trash-empty -f 2>/dev/null || trash-empty 2>/dev/null || true
            fi
            rm -rf "${trash_dir}/files/"* "${trash_dir}/files/".[!.]* "${trash_dir}/info/"* 2>/dev/null || true
            notify-send -a "Yazi Lixeira" "🗑️ Lixeira Esvaziada!" "$count itens ($size) removidos permanentemente." 2>/dev/null || true
            echo -e "\033[1;32m✓ Lixeira esvaziada com sucesso ($size liberados)!\033[0m"
            sleep 1
        else
            echo -e "\033[1;33mOperação cancelada.\033[0m"
            sleep 0.8
        fi
        ;;

    dev-clean)
        target_dir="$target"
        if [[ -f "$target_dir" ]]; then
            target_dir="$(dirname "$target_dir")"
        fi
        echo -e "\033[1;34m🔍 Escaneando artefatos de build/dependências em: $target_dir (até nível 4)...\033[0m"
        mapfile -t found_dirs < <(fd -H -I -t d --max-depth 4 --prune '^(node_modules|target|__pycache__|\.venv|dist|build|\.next|\.pytest_cache)$' "$target_dir" 2>/dev/null)
        if [[ "${#found_dirs[@]}" -eq 0 ]]; then
            notify-send -a "Yazi Dev Cleaner" "✨ Tudo Limpo!" "Nenhum diretório pesado (node_modules, target, .venv, etc.) encontrado." 2>/dev/null || true
            echo -e "\033[1;32m✨ Nenhum diretório de lixo de dev encontrado!\033[0m"
            sleep 1.2
            exit 0
        fi

        selected=$(du -sh "${found_dirs[@]}" 2>/dev/null | sort -hr | fzf -m \
            --prompt="🧹 Dev Cleaner (Tab=Marcar, Ctrl+A=Todos, Enter=Deletar) > " \
            --header="[TAB] Marcar/Desmarcar • [Ctrl+A] Selecionar Todos • [ENTER] Deletar Selecionados • [ESC] Cancelar" \
            --bind="ctrl-a:select-all,ctrl-d:deselect-all" \
            --height=100% \
            --layout=reverse || true)

        if [[ -n "$selected" ]]; then
            deleted_count=0
            while IFS= read -r line; do
                [[ -z "$line" ]] && continue
                dir_path=$(echo "$line" | cut -f2-)
                if [[ -d "$dir_path" ]]; then
                    echo -e "\033[1;31m🗑️ Removendo:\033[0m $line"
                    rm -rf "$dir_path"
                    deleted_count=$((deleted_count + 1))
                fi
            done <<< "$selected"
            notify-send -a "Yazi Dev Cleaner" "🧹 Limpeza Concluída!" "$deleted_count diretórios de build/dependências removidos." 2>/dev/null || true
            echo -e "\033[1;32m✓ $deleted_count diretórios removidos com sucesso!\033[0m"
            sleep 1.2
        fi
        ;;

    media-webp)
        if [[ ! -f "$target" ]]; then exit 1; fi
        out="${target%.*}.webp"
        ffmpeg -v error -stats -i "$target" -c:v libwebp -quality 85 "$out" -y
        notify-send -a "Yazi Mídia" "✓ Convertido para WebP" "$(basename "$out") criado!" 2>/dev/null || true
        echo -e "\033[1;32m✓ Criado: $(basename "$out")\033[0m"
        sleep 0.8
        ;;

    media-png)
        if [[ ! -f "$target" ]]; then exit 1; fi
        out="${target%.*}.png"
        ffmpeg -v error -stats -i "$target" "$out" -y
        notify-send -a "Yazi Mídia" "✓ Convertido para PNG" "$(basename "$out") criado!" 2>/dev/null || true
        echo -e "\033[1;32m✓ Criado: $(basename "$out")\033[0m"
        sleep 0.8
        ;;

    media-jpg)
        if [[ ! -f "$target" ]]; then exit 1; fi
        out="${target%.*}.jpg"
        ffmpeg -v error -stats -i "$target" -q:v 2 "$out" -y
        notify-send -a "Yazi Mídia" "✓ Convertido para JPG" "$(basename "$out") criado!" 2>/dev/null || true
        echo -e "\033[1;32m✓ Criado: $(basename "$out")\033[0m"
        sleep 0.8
        ;;

    media-mp3)
        if [[ ! -f "$target" ]]; then exit 1; fi
        out="${target%.*}.mp3"
        ffmpeg -v error -stats -i "$target" -vn -c:a libmp3lame -q:a 2 "$out" -y
        notify-send -a "Yazi Mídia" "✓ Áudio Extraído para MP3" "$(basename "$out") criado!" 2>/dev/null || true
        echo -e "\033[1;32m✓ Criado: $(basename "$out")\033[0m"
        sleep 0.8
        ;;

    media-gif)
        if [[ ! -f "$target" ]]; then exit 1; fi
        out="${target%.*}.gif"
        palette="/tmp/palette_$(date +%s).png"
        ffmpeg -v error -i "$target" -vf "fps=15,scale=480:-1:flags=lanczos,palettegen" -y "$palette"
        ffmpeg -v error -stats -i "$target" -i "$palette" -lavfi "fps=15,scale=480:-1:flags=lanczos [x]; [x][1:v] paletteuse" -y "$out"
        rm -f "$palette"
        notify-send -a "Yazi Mídia" "✓ GIF Otimizado Criado" "$(basename "$out") pronto!" 2>/dev/null || true
        echo -e "\033[1;32m✓ Criado: $(basename "$out")\033[0m"
        sleep 0.8
        ;;

    media-compress)
        if [[ ! -f "$target" ]]; then exit 1; fi
        out="${target%.*}_compressed.mp4"
        echo -e "\033[1;34m🎬 Comprimindo vídeo (H.264 CRF 28 + AAC 128k)...\033[0m"
        ffmpeg -v error -stats -i "$target" -vcodec libx264 -crf 28 -preset fast -acodec aac -b:a 128k "$out" -y
        notify-send -a "Yazi Mídia" "✓ Vídeo Comprimido!" "$(basename "$out") pronto para Discord/WhatsApp!" 2>/dev/null || true
        echo -e "\033[1;32m✓ Criado: $(basename "$out")\033[0m"
        sleep 0.8
        ;;

    *)
        echo "Uso: $0 {ocr|qr-share|sha256|md5|copy-content|copy-base64|copy-image|disk-usage|trash-put|trash-restore|trash-empty|dev-clean|media-webp|media-png|media-jpg|media-mp3|media-gif|media-compress} [alvo]"
        exit 1
        ;;
esac
