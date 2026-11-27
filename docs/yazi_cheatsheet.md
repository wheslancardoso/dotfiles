# 📂 Yazi Quick Cheat Sheet (Resumo Rápido — God-Tier Edition)

> 📖 **Guia Completo**: Para explicação detalhada de cada função, consulte o [GUIA_YAZI_POWERUSER.md](file:///home/lan/dotfiles/docs/GUIA_YAZI_POWERUSER.md).
> ✨ **Exibição Padrão (`size_and_mtime`)**: O Yazi exibe por padrão **Tamanho / Qtd. de Itens + Data de Modificação (`DD/MM HH:MM`)** lado a lado em todas as linhas, além de indicador visual de ordenação no topo (`[󰒺 nat ↑]`), alvo de symlinks (`->`) e proprietário + data completa no rodapé!

---

## 🔄 Ordenação Mnemônica Instantânea (`o` ou `,`)
- `o` + `m` *(ou `, m`)* : **Modificação — Mais Recentes Primeiro** *(ativa `size_and_mtime`)*
- `o` + `M` *(ou `, M`)* : **Modificação — Mais Antigos Primeiro**
- `o` + `s` *(ou `, s`)* : **Tamanho — Maiores Primeiro** *(ativa `size_and_mtime`)*
- `o` + `S` *(ou `, S`)* : **Tamanho — Menores Primeiro**
- `o` + `n` *(ou `, n`)* : **Ordem Natural A-Z** (`file2` antes de `file10`)
- `o` + `N` *(ou `, N`)* : **Ordem Natural Z-A**
- `o` + `a` *(ou `, a`)* : **Ordem Alfabética Estrita A-Z**
- `o` + `A` *(ou `, A`)* : **Ordem Alfabética Estrita Z-A**
- `o` + `e` *(ou `, e`)* : **Por Extensão / Tipo (A-Z)**
- `o` + `E` *(ou `, E`)* : **Por Extensão / Tipo (Z-A)**
- `o` + `c` *(ou `, b`)* : **Por Data de Criação — Mais Recentes Primeiro** *(ativa `btime`)*
- `o` + `C` *(ou `, B`)* : **Por Data de Criação — Mais Antigos Primeiro**
- `o` + `r` *(ou `, r`)* : **Inverter Ordem Atual** (Crescente ↔ Decrescente)
- `o` + `d` *(ou `, d`)* : **Alternar Pastas no Topo** (Diretórios primeiro ↔ Misturados)
- `o` + `o` *(ou `O`)*   : **Abrir Com...** (Menu interativo para escolher o aplicativo)

---

## 📅 Metadados & Linemodes (Modos de Linha — `m`)
- `m` + `b`      : **Exibir Tamanho + Data de Modificação (`size_and_mtime`)** *(Padrão)*
- `m` + `t`      : **Exibir Data de Modificação (`mtime` — `DD/MM HH:MM`)**
- `m` + `c`      : **Exibir Data de Criação (`btime` — `DD/MM HH:MM`)**
- `m` + `s`      : **Exibir Apenas Tamanho dos Arquivos (`size`)**
- `m` + `p`      : **Exibir Permissões Unix (`permissions` — `rwxr-xr-x`)**
- `m` + `o`      : **Exibir Proprietário e Grupo (`owner` — `lan:lan`)**
- `m` + `n`      : **Ocultar Metadados (`none` — Modo limpo, apenas nomes)**

---

## 🔍 Busca Cirúrgica, Filtro & Navegação Instantânea
- `f`            : **Smart Filter Instantâneo** (Filtra a pasta atual em tempo real enquanto você digita)
- `Z` *(Shift+Z)* : **Busca de Arquivos FZF Turbo** (`Ctrl+H` ocultos, `Ctrl+D` só pastas, `Ctrl+F` só arquivos, preview Eza/Bat)
- `Ctrl+F` ou `g` + `r` : **Busca de Conteúdo Ripgrep + FZF** (Pesquisa texto ao vivo dentro dos arquivos com preview `bat` na linha exata; `Enter` revela no Yazi, `Ctrl+E` abre no Neovim na linha!)
- `z` *(minúsc)* : **Salto Zoxide Inteligente** (Digite `down`, `mus`, `dev` e dê Enter para pular instantaneamente)
- `s`            : **Busca Nativa por Nome (`fd`)** (Lista os arquivos encontrados diretamente na árvore do Yazi)
- `S`            : **Busca Nativa por Conteúdo (`ripgrep`)** (Lista resultados direto no painel do Yazi)
- `yf [termo]`   : *(No Terminal)* **Busca Pá-Pum** (Abre o Yazi focado diretamente no arquivo selecionado)

---

## 🗂️ Abas & Navegação Estilo Explorer Pro
- `Ctrl+T`       : **Nova Aba** na pasta atual
- `Ctrl+W`       : **Fechar Aba Atual**
- `1` a `9`      : **Alternar diretamente para a Aba 1..9**
- `[` / `]`      : **Aba Anterior / Próxima Aba**
- `Alt+Left`     : **Voltar no Histórico de Pastas**
- `Alt+Right`    : **Avançar no Histórico de Pastas**
- `Backspace`    : **Subir para a Pasta Pai**
- `Tab`          : **Spotter / Propriedades Detalhadas do Arquivo** (Inspeciona MIME, tamanho, datas e metadados)
- `O` ou `o` + `o` ou `Shift+Enter` : **Abrir Com...** (Escolher aplicativo interativamente)

---

## 📦 Compactação & Extração Instantânea
- `c` + `z`      : **Compactar para .ZIP** (Rápido e compatível)
- `c` + `7`      : **Compactar para .7Z** (Ultra compressão LZMA2)
- `c` + `t`      : **Compactar para .TAR.GZ** (Linux padrão)
- `c` + `c`      : **Compactar Personalizado** (Prompt para nome e formato)
- `X` *(maiúsc)* : **Extrair para Subpasta** (Limpo - 1 toque)
- `e` + `s`      : **Extrair para Subpasta**
- `e` + `x`      : **Extrair Aqui**
- `Enter`        : Em arquivo compactado, extrai automaticamente para subpasta! (Preview mostra árvore interna sem extrair)

---

## 🏛️ Ações de Elite, Forense, Lixeira & Conversão de Mídia
- `M` + `O` ou `c` + `o` : **OCR Forense em Imagens** (Tesseract extrai texto da imagem/print e copia pro clipboard)
- `M` + `r` ou `Alt+R`   : **Rsync Turbo com Progresso** (Cópia blindada com barra de progresso real)
- `M` + `c`      : **Dev Cleaner Interativo** (Escaneia `node_modules`, `target`, `.venv`, `dist`, `build`, `__pycache__` até nível 4 com tamanho em disco no FZF para deletar com `Tab` + `Enter`)
- `M` + `w`      : **AirDrop Web Local + QR Code** (Sobe servidor HTTP e gera QR no terminal para o celular baixar)
- `c` + `s`      : **Calcular SHA-256** (Calcula checksum SHA-256 e copia o hash pro clipboard)
- `c` + `5`      : **Calcular MD5** (Calcula checksum MD5 e copia o hash pro clipboard)
- `y` + `c`      : **Copiar Conteúdo do Arquivo** (Copia texto direto pro clipboard sem abrir editor)
- `y` + `b`      : **Copiar Arquivo em Base64** (Codifica arquivo em Base64 direto para o clipboard)
- `y` + `i`      : **Copiar Imagem Bitmap** (Copia como PNG pro clipboard para colar com `Ctrl+V` em apps)
- `d` + `u`      : **Raio-X de Uso de Disco (GDU)** (Analisa espaço ocupado visualmente)
- `g` + `T`      : **Ver Lixeira** (Abre `~/.local/share/Trash/files` no Yazi)
- `u` + `t`      : **Restaurar da Lixeira** (`trash-restore` com seleção interativa)
- `e` + `t`      : **Esvaziar Lixeira** (Mostra quantidade e tamanho total e pede confirmação `[s/N]`)
- `M` + `M` + `w`: **Converter Imagem para WebP** (Alta compressão para web)
- `M` + `M` + `p`: **Converter Imagem para PNG** (Lossless)
- `M` + `M` + `j`: **Converter Imagem para JPG** (Alta qualidade `-q:v 2`)
- `M` + `M` + `a`: **Extrair Áudio para MP3** (Converte vídeo/áudio em MP3 VBR alta qualidade)
- `M` + `M` + `g`: **Gerar GIF Otimizado** (A partir de vídeo com paleta Lanczos de alta definição)
- `M` + `M` + `c`: **Comprimir Vídeo Leve (H.264 CRF 28)** (Ideal para enviar no Discord/WhatsApp)

---

## ⚡ Ações Master (`Shift+M`)
- `M` + `o`      : **Organizar Agora** (`organizar --all`)
- `M` + `d`      : **Doctor Diagnóstico** (`organizar --doctor`)
- `M` + `a` / `y`: **Apex Downloader** (Baixar mídia direto na pasta atual)
- `M` + `s`      : **Backup Saves** (`sync-ludusavi.sh backup`)
- `M` + `g`      : **Abrir Lazygit** na pasta atual
- `M` + `t`      : **Abrir Terminal** na pasta atual
- `Enter` em áudios : **Toca no Amberol Hi-Fi Player** (`SUPER + SHIFT + L` abre letras/karaokê)

---

## 📌 Favoritos Dinâmicos & Saltos Rápidos
- `b` + `a`      : **Favoritar Pasta Atual** (Salva com apelido personalizável)
- `b` + `b` ou `'`: **Abrir Menu de Favoritos** (FZF com preview da árvore de pastas)
- `b` + `d`      : **Remover Pasta dos Favoritos**
- `g` + `h`      : `~` (Home)
- `g` + `d` / `i`: `/mnt/dados/00_Inbox_Triagem` (Downloads / Triagem)
- `g` + `p` / `D`: `/mnt/dados/01_Pessoal_e_Vida` (Pessoal / Documentos)
- `g` + `e`      : `/mnt/dados/02_Estudos_e_Concursos` (Estudos & Concursos)
- `g` + `C`      : `~/concurso` (TCE-GO 2026)
- `g` + `w`      : `/mnt/dados/03_Profissional_WFIX` (Trabalho WFIX)
- `g` + `v` / `x`: `/mnt/dados/04_Desenvolvimento_e_Codigo` (Dev / Códigos)
- `g` + `m` / `I`: `/mnt/dados/05_Design_Midia_e_Criacao` (Mídias / Imagens)
- `g` + `a`      : `/mnt/dados/05_Design_Midia_e_Criacao/05.2_Audios_e_Midias` (Músicas / Áudios)
- `g` + `f` / `V`: `/mnt/dados/05_Design_Midia_e_Criacao/05.4_Filmes_e_Series` (Vídeos / Filmes)
- `g` + `b`      : `/mnt/dados/06_Backups_ISOs_e_Sistemas` (Backups / ISOs)
- `g` + `j`      : `/mnt/dados/06_Backups_ISOs_e_Sistemas/06.4_Games_e_Emuladores` (Games)
- `g` + `0`      : `/mnt/dados` (Raiz da partição de dados)
- `g` + `c`      : `~/.config`
- `g` + `.`      : `~/dotfiles`
- `g` + `G`      : `~/gdrive` (Google Drive 5TB)
- `g` + `u`      : `/run/media` (Pen-drives / USB)
- `g` + `t`      : `/tmp` (Temporários)
- `g` + `/`      : `/` (Raiz do sistema)
- `g` + `T`      : `~/.local/share/Trash/files` (Lixeira)

---

## 📋 Copiar Metadados
- `c` + `p`      : Copiar Caminho Completo (ex: `/mnt/dados/04_Dev/app.py`)
- `c` + `f`      : Copiar Nome do Arquivo (ex: `app.py`)
- `c` + `d`      : Copiar Pasta Pai (ex: `/mnt/dados/04_Dev`)

---

## 🛠️ Operações Básicas
- `j` / `k`      : Mover para baixo / cima
- `h` / `l`      : Voltar pasta / Entrar na pasta
- `Space`        : Selecionar arquivo individual (pula para o próximo)
- `v`            : Seleção visual contínua
- `y` / `x` / `p`: Copiar / Recortar / Colar
- `a`            : Criar arquivo (termine com `/` para criar pasta)
- `c` + `k` / `Ctrl+N`: **Criar Nova Pasta** (Prompt limpo, sem precisar digitar barra `/` no final!)
- `r` ou `<F2>`  : **Renomear** (Mantém o nome original com cursor antes da extensão pronto pra editar)
- `R`            : **Renomear do Zero** (Limpa o nome mantendo a extensão original)
- `r` + `e`      : **Mudar Extensão** (Permite alterar ou remover `.mkv`, `.mp4`, `.pdf` com facilidade)
- `c` + `r`      : **Colar do Clipboard** (Pega o título copiado no `Ctrl+C` do navegador e renomeia DIRETO preservando a extensão!)
- `r` + `p`      : Atalho alternativo para colar título do clipboard direto
- `r` + `i`      : Prompt interativo tradicional (estilo shell/bash com suporte a `Ctrl+V`)
- `u` ou `Ctrl+Z`: **Desfazer Última Renomeação (Undo)** (Volta o nome anterior instantaneamente se você errar!)
- `d` / `D`      : Enviar para Lixeira / Deletar permanente
- `.`            : Mostrar/Ocultar arquivos ocultos
- `q`            : Sair do Yazi
