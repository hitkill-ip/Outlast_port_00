#!/bin/bash
# Outlast - Port Android ARM (Box64 + Wine) - SOMENTE LEITURA
# Nao modifica nenhum arquivo do jogo.
# Quem tem o jogo, coloca em: /storage/emulated/0/Outlast/
# Estrutura: Outlast/{Binaries/Win32, Engine, OLGame}
# Uso: bash run-android.sh

GAME_ROOT="/storage/emulated/0/Outlast"
EXE_DIR="$GAME_ROOT/Binaries/Win32"
WINEPREFIX="$HOME/.wine-outlast"
LOG="$HOME/outlast.log"

export BOX64_LOG=0
export BOX64_DYNAREC=1
export BOX64_DYNAREC_BIGBLOCK=1
export BOX64_DYNAREC_STRONGMEM=1
export BOX64_AVX=0
export __GL_THREADED_OPTIMIZATIONS=1
export WINEDEBUG=-all
export DISPLAY=:0
export WINEPREFIX

# --- Checagem (so leitura) ---
[ -d "$GAME_ROOT" ] || { echo "FALTA: $GAME_ROOT"; exit 1; }
[ -d "$EXE_DIR" ] || { echo "FALTA: $EXE_DIR"; exit 1; }
[ -d "$GAME_ROOT/Engine" ] || echo "AVISO: Falta Engine/"
[ -d "$GAME_ROOT/OLGame" ] || echo "AVISO: Falta OLGame/"
[ -f "$EXE_DIR/OLGame.exe" ] || { echo "FALTA: OLGame.exe"; exit 1; }

# --- Ambiente (tudo fora da pasta do jogo) ---
pkg install -y box64 wine-stable pulseaudio termux-x11-nightly || true
mkdir -p "$WINEPREFIX"
pgrep -f termux-x11 >/dev/null || (termux-x11 :0 & sleep 2)
pulseaudio --start 2>/dev/null

cd "$EXE_DIR"
echo "Iniciando Outlast (somente leitura)..."
echo "Log em: $LOG"
box64 wine OLGame.exe 2>&1 | tee "$LOG"
