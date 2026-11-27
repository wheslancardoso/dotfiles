#!/usr/bin/env bash
# WaybarCava.sh — Visualizador de áudio compacto e reativo para o Spotify na Waybar.
# Só exibe e consome recursos quando o Spotify está efetivamente tocando (Playing).

set -euo pipefail

if ! command -v cava >/dev/null 2>&1; then
  echo '{"text": "", "class": "inactive"}'
  exit 1
fi

# 0..7 -> ▁▂▃▄▅▆▇█ com gradiente dinâmico extraído do Wallust (colors-waybar.css).
# Usar awk por campo evita colisões de dígitos dentro das cores hexadecimais.
WALLUST_CSS="$HOME/.config/waybar/wallust/colors-waybar.css"

get_wallust_color() {
  local name="$1" fallback="$2" val=""
  if [[ -r "$WALLUST_CSS" ]]; then
    val="$(awk -v k="$name" '$1 == "@define-color" && $2 == k { gsub(/;/, "", $3); print $3; exit }' "$WALLUST_CSS")"
  fi
  printf '%s' "${val:-$fallback}"
}

C0="$(get_wallust_color color10 '#393A3B')"
C1="$(get_wallust_color color11 '#5F6063')"
C2="$(get_wallust_color color12 '#757679')"
C3="$(get_wallust_color color12 '#757679')"
C4="$(get_wallust_color color13 '#78797C')"
C5="$(get_wallust_color color14 '#B1B2B4')"
C6="$(get_wallust_color color15 '#D0D0D1')"
C7="$(get_wallust_color foreground '#E4E4E5')"

awk_script='
BEGIN {
  b[0]="<span color=\x27" c0 "\x27>▁</span>"
  b[1]="<span color=\x27" c1 "\x27>▂</span>"
  b[2]="<span color=\x27" c2 "\x27>▃</span>"
  b[3]="<span color=\x27" c3 "\x27>▄</span>"
  b[4]="<span color=\x27" c4 "\x27>▅</span>"
  b[5]="<span color=\x27" c5 "\x27>▆</span>"
  b[6]="<span color=\x27" c6 "\x27>▇</span>"
  b[7]="<span color=\x27" c7 "\x27>█</span>"
}
{
  out=""
  for (i=1; i<=NF; i++) {
    if ($i != "" && ($i in b)) out = out b[$i]
  }
  if (out != "") {
    print out
    fflush()
  }
}'

# Garante instância única
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
pidfile="$RUNTIME_DIR/waybar-cava.pid"
if [[ -f "$pidfile" ]]; then
  oldpid="$(cat "$pidfile" || true)"
  if [[ -n "$oldpid" ]] && kill -0 "$oldpid" 2>/dev/null; then
    pkill -P "$oldpid" 2>/dev/null || true
    kill "$oldpid" 2>/dev/null || true
    sleep 0.1 || true
  fi
fi
printf '%d' $$ >"$pidfile"

config_file="$(mktemp "$RUNTIME_DIR/waybar-cava.XXXXXX.conf")"
fifo_file="$(mktemp -u "$RUNTIME_DIR/waybar-cava.XXXXXX.fifo")"
mkfifo "$fifo_file"

cava_pid=""
watcher_pid=""

cleanup() {
  [[ -n "$watcher_pid" ]] && kill "$watcher_pid" 2>/dev/null || true
  if [[ -n "$cava_pid" ]]; then
    pkill -P "$cava_pid" 2>/dev/null || true
    kill "$cava_pid" 2>/dev/null || true
  fi
  rm -f "$config_file" "$pidfile" "$fifo_file"
}
trap cleanup EXIT INT TERM

cat >"$config_file" <<EOF
[general]
framerate = 60
bars = 8
autosens = 1

[input]
method = pulse
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7

[smoothing]
noise_reduction = 65
EOF

is_spotify_playing() {
  [[ "$(playerctl -p spotify status 2>/dev/null || true)" == "Playing" ]]
}

emit_inactive() {
  printf '{"text": "", "class": "inactive"}\n'
}

wait_for_spotify_play() {
  # Se o Spotify estiver aberto (ex: Paused), bloqueia sem gastar CPU até mudar de estado
  if playerctl -p spotify status >/dev/null 2>&1; then
    while IFS= read -r status; do
      [[ "$status" == "Playing" ]] && return 0
    done < <(playerctl -p spotify status -F 2>/dev/null || true)
  fi
  sleep 1.5
}

# Estado inicial
if ! is_spotify_playing; then
  emit_inactive
fi

while true; do
  if ! is_spotify_playing; then
    wait_for_spotify_play
    continue
  fi

  # Inicia pipeline cava -> awk escrevendo no FIFO
  (cava -p "$config_file" | awk -F';' -v c0="$C0" -v c1="$C1" -v c2="$C2" -v c3="$C3" -v c4="$C4" -v c5="$C5" -v c6="$C6" -v c7="$C7" "$awk_script") >"$fifo_file" 2>/dev/null &
  cava_pid=$!

  # Watcher em background: interrompe o cava assim que o Spotify pausar/parar/fechar
  (
    while kill -0 "$cava_pid" 2>/dev/null; do
      if ! is_spotify_playing; then
        pkill -P "$cava_pid" 2>/dev/null || true
        kill "$cava_pid" 2>/dev/null || true
        printf '__STOP__\n' >"$fifo_file" 2>/dev/null || true
        break
      fi
      sleep 0.4
    done
  ) &
  watcher_pid=$!

  while IFS= read -r line; do
    [[ "$line" == "__STOP__" ]] && break
    [[ -z "$line" ]] && continue
    printf '{"text": "%s", "class": "playing", "tooltip": "Spotify Equalizer (Clique: Play/Pause | Scroll: Volume)"}\n' "$line"
  done <"$fifo_file"

  wait "$cava_pid" 2>/dev/null || true
  wait "$watcher_pid" 2>/dev/null || true
  cava_pid=""
  watcher_pid=""

  emit_inactive
done
