#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  run-android.sh — Launcher do Outlast via Box64 + Wine
#  SOMENTE LEITURA na pasta do jogo (/storage/emulated/0/Outlast/)
#  Nunca escreve, apaga ou modifica nada dentro dessa pasta.
# ============================================================

set -u

# ---------- Caminhos fixos ----------
GAME_DIR="/storage/emulated/0/Outlast"
GAME_EXE="$GAME_DIR/Binaries/Win32/OLGame.exe"
WINEPREFIX="$HOME/.wine-outlast"
LOG_FILE="$HOME/outlast.log"
CONFIG_FILE="$HOME/outlast-config.conf"

# ---------- Cores para o menu ----------
R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; C='\033[0;36m'; N='\033[0m'

# ============================================================
#  1) VERIFICA SE O JOGO EXISTE (antes de qualquer coisa)
# ============================================================
if [ ! -d "$GAME_DIR" ]; then
    echo -e "${R}[ERRO]${N} Pasta do jogo não encontrada: $GAME_DIR"
    echo "Copie a estrutura Binaries/Win32/OLGame.exe, Engine/ e OLGame/ para lá."
    exit 1
fi

if [ ! -f "$GAME_EXE" ]; then
    echo -e "${R}[ERRO]${N} Executável não encontrado: $GAME_EXE"
    echo "Estrutura esperada dentro de $GAME_DIR:"
    echo "  Binaries/Win32/OLGame.exe"
    echo "  Engine/"
    echo "  OLGame/"
    exit 1
fi

# ============================================================
#  2) CONFIG PADRÃO (cria se não existir)
# ============================================================
if [ ! -f "$CONFIG_FILE" ]; then
cat > "$CONFIG_FILE" <<'EOF'
# Config do Outlast (pode editar manualmente também)
GRAFICO=medio
FPS=30
RESOLUCAO=720p
VSYNC=off
SOMBRAS=on
EFEITOS=on
MODO=performance
EOF
fi

# Carrega config atual
# shellcheck disable=SC1090
source "$CONFIG_FILE"

# ============================================================
#  3) MENU DE OTIMIZAÇÃO
# ============================================================
clear
echo -e "${C}==============================================${N}"
echo -e "${C}   OUTLAST ANDROID — Configuração de Otimização${N}"
echo -e "${C}==============================================${N}"
echo
echo -e "  Config atual: ${Y}Gráfico=$GRAFICO | FPS=$FPS | Res=$RESOLUCAO | VSync=$VSYNC | Sombras=$SOMBRAS | Efeitos=$EFEITOS | Modo=$MODO${N}"
echo
echo -e "  ${G}[1]${N} Gráfico: Baixo / Médio / Alto"
echo -e "  ${G}[2]${N} Trava de FPS: 30 / 45 / 60 / Sem trava"
echo -e "  ${G}[3]${N} Resolução: 720p / 1080p / Nativa"
echo -e "  ${G}[4]${N} VSync: Ligado / Desligado"
echo -e "  ${G}[5]${N} Sombras: Ligado / Desligado"
echo -e "  ${G}[6]${N} Efeitos: Ligado / Desligado"
echo -e "  ${G}[7]${N} Modo: Performance (celular fraco) / Qualidade (celular forte)"
echo -e "  ${G}[8]${N} Salvar e INICIAR o jogo"
echo -e "  ${G}[0]${N} Sair sem iniciar"
echo

read -rp "Escolha uma opção: " opt

case "$opt" in
    1)
        read -rp "Gráfico [baixo/medio/alto]: " v; GRAFICO="${v:-medio}"
        ;;
    2)
        read -rp "FPS [30/45/60/sem]: " v; FPS="${v:-30}"
        ;;
    3)
        read -rp "Resolução [720p/1080p/nativa]: " v; RESOLUCAO="${v:-720p}"
        ;;
    4)
        read -rp "VSync [on/off]: " v; VSYNC="${v:-off}"
        ;;
    5)
        read -rp "Sombras [on/off]: " v; SOMBRAS="${v:-on}"
        ;;
    6)
        read -rp "Efeitos [on/off]: " v; EFEITOS="${v:-on}"
        ;;
    7)
        read -rp "Modo [performance/qualidade]: " v; MODO="${v:-performance}"
        ;;
    0)
        echo "Saindo..."; exit 0
        ;;
    8)
        : # segue direto
        ;;
    *)
        echo -e "${R}Opção inválida.${N}"; exit 1
        ;;
esac

# Salva config no arquivo
cat > "$CONFIG_FILE" <<EOF
GRAFICO=$GRAFICO
FPS=$FPS
RESOLUCAO=$RESOLUCAO
VSYNC=$VSYNC
SOMBRAS=$SOMBRAS
EFEITOS=$EFEITOS
MODO=$MODO
EOF

# ============================================================
#  4) TRADUZ MENU -> VARIÁVEIS DE AMBIENTE
# ============================================================

# --- BOX64 base ---
export BOX64_DYNAREC=1
export BOX64_DYNAREC_BIGBLOCK=1
export BOX64_DYNAREC_STRONGMEM=1
export BOX64_AVX=0
export WINEDEBUG=-all
export __GL_THREADED_OPTIMIZATIONS=1

# --- Modo Performance vs Qualidade ---
if [ "$MODO" = "performance" ]; then
    export BOX64_DYNAREC_BIGBLOCK=0
    export BOX64_DYNAREC_SAFEFLAGS=1
    export BOX64_DYNAREC_FASTROUND=0
    export __GL_SHADER_DISK_CACHE=0
    export MESA_GL_VERSION_OVERRIDE=3.3
else
    export BOX64_DYNAREC_BIGBLOCK=1
    export BOX64_DYNAREC_SAFEFLAGS=0
    export BOX64_DYNAREC_FASTROUND=1
    export __GL_SHADER_DISK_CACHE=1
fi

# --- Gráfico ---
case "$GRAFICO" in
    baixo)
        export UE3_SHADOW_QUALITY=0
        export UE3_TEXTURE_LOD=3
        ;;
    medio)
        export UE3_SHADOW_QUALITY=2
        export UE3_TEXTURE_LOD=1
        ;;
    alto)
        export UE3_SHADOW_QUALITY=3
        export UE3_TEXTURE_LOD=0
        ;;
esac

# --- Trava de FPS ---
case "$FPS" in
    30) export DXVK_FRAME_RATE=30 ;;
    45) export DXVK_FRAME_RATE=45 ;;
    60) export DXVK_FRAME_RATE=60 ;;
    sem) unset DXVK_FRAME_RATE 2>/dev/null || true ;;
esac

# --- Resolução ---
case "$RESOLUCAO" in
    720p)  export OUTLAST_RES=1280x720 ;;
    1080p) export OUTLAST_RES=1920x1080 ;;
    nativa) export OUTLAST_RES="$(wm size 2>/dev/null | awk -F': ' '{print $2}' | head -1)" ;;
esac

# --- VSync / Sombras / Efeitos ---
[ "$VSYNC"   = "on" ] && export DXVK_VSYNC=1 || export DXVK_VSYNC=0
[ "$SOMBRAS" = "on" ] && export UE3_SHADOWS=1 || export UE3_SHADOWS=0
[ "$EFEITOS" = "on" ] && export UE3_EFFECTS=1 || export UE3_EFFECTS=0

# ============================================================
#  5) INICIA SESSÃO X11 + PULSEAUDIO + WINE
# ============================================================
echo
echo -e "${G}[INFO]${N} Iniciando Termux:X11 ..."
# Termux:X11 — inicia servidor X11 em background
if command -v termux-x11 >/dev/null 2>&1; then
    termux-x11 :0 -ac >/dev/null 2>&1 &
    sleep 2
    export DISPLAY=:0
else
    echo -e "${Y}[AVISO]${N} termux-x11 não encontrado — instale com: pkg install termux-x11-nightly"
fi

echo -e "${G}[INFO]${N} Iniciando PulseAudio ..."
if command -v pulseaudio >/dev/null 2>&1; then
    pulseaudio --start --exit-idle-time=-1 >/dev/null 2>&1 || true
    # Caso o servidor de áudio não tenha subido, tenta com socket unix
    pactl load-module module-native-protocol-unix >/dev/null 2>&1 || true
fi
export PULSE_SERVER=127.0.0.1

echo -e "${G}[INFO]${N} Preparando WinePrefix separado: $WINEPREFIX"
export WINEPREFIX
if [ ! -d "$WINEPREFIX" ]; then
    echo -e "${G}[INFO]${N} Criando WinePrefix (primeira vez, pode demorar)..."
    wineboot -u >/dev/null 2>&1 || true
fi

# ============================================================
#  6) EXECUTA O JOGO (SOMENTE LEITURA NA PASTA DO JOGO)
# ============================================================
echo -e "${G}[INFO]${N} Iniciando Outlast..."
echo -e "${Y}[INFO]${N} Log em: $LOG_FILE"
echo

# Entra no diretório do executável APENAS para execução (sem escrever nada)
cd "$GAME_DIR/Binaries/Win32" || {
    echo -e "${R}[ERRO]${N} Não foi possível entrar em $GAME_DIR/Binaries/Win32"
    exit 1
}

# Executa via Box64 + Wine; toda saída vai para o log
{
    echo "========== $(date) =========="
    echo "GRAFICO=$GRAFICO FPS=$FPS RES=$RESOLUCAO VSYNC=$VSYNC SOMBRAS=$SOMBRAS EFEITOS=$EFEITOS MODO=$MODO"
    echo "WINEPREFIX=$WINEPREFIX"
    echo "COMANDO: box64 wine OLGame.exe"
    echo "-----------------------------"
    box64 wine OLGame.exe 2>&1
    echo "-----------------------------"
    echo "Exit code: $?"
} | tee -a "$LOG_FILE"

echo
echo -e "${G}[INFO]${N} Jogo encerrado. Log salvo em $LOG_FILE"

# ================================================
#  config.conf — Configuração padrão do Outlast
#  Editável manualmente. O run-android.sh também
#  sobrescreve esse arquivo pelo menu.
# ================================================

# Gráfico: baixo | medio | alto
GRAFICO=medio

# Trava de FPS: 30 | 45 | 60 | sem
FPS=30

# Resolução: 720p | 1080p | nativa
RESOLUCAO=720p

# VSync: on | off
VSYNC=off

# Sombras: on | off
SOMBRAS=on

# Efeitos: on | off
EFEITOS=on

# Modo: performance (celular fraco) | qualidade (celular forte)
MODO=performance

#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  push-github.sh — Envia o projeto pro GitHub automaticamente
#  Roda dentro do Termux. Instala git/gh se faltar.
#  Faz login se necessário e envia todo o projeto.
# ============================================================

set -e

R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; C='\033[0;36m'; N='\033[0m'

echo -e "${C}==============================================${N}"
echo -e "${C}   Enviar projeto Outlast para o GitHub${N}"
echo -e "${C}==============================================${N}"

# ------------------------------------------------------------
# 1) Instala git e gh se faltar (usa pkg do Termux)
# ------------------------------------------------------------
if ! command -v git >/dev/null 2>&1; then
    echo -e "${Y}[INFO]${N} Instalando git..."
    pkg install -y git
fi

if ! command -v gh >/dev/null 2>&1; then
    echo -e "${Y}[INFO]${N} Instalando gh (GitHub CLI)..."
    pkg install -y gh || {
        echo -e "${R}[ERRO]${N} Não foi possível instalar gh via pkg."
        echo "Tente: pkg update && pkg install gh"
        exit 1
    }
fi

# ------------------------------------------------------------
# 2) Verifica login do gh (auth status)
# ------------------------------------------------------------
if ! gh auth status >/dev/null 2>&1; then
    echo -e "${Y}[INFO]${N} Você não está logado no GitHub. Iniciando login..."
    gh auth login
    if ! gh auth status >/dev/null 2>&1; then
        echo -e "${R}[ERRO]${N} Login não concluído. Abortando."
        exit 1
    fi
else
    echo -e "${G}[OK]${N} gh já autenticado."
fi

# ------------------------------------------------------------
# 3) Configura identidade git se ainda não tiver
# ------------------------------------------------------------
if [ -z "$(git config --global user.name || true)" ]; then
    GH_USER="$(gh api user -q .login)"
    git config --global user.name "$GH_USER"
    git config --global user.email "${GH_USER}@users.noreply.github.com"
fi

# ------------------------------------------------------------
# 4) Garante que estamos na pasta do projeto
# ------------------------------------------------------------
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"
echo -e "${G}[INFO]${N} Projeto em: $PROJECT_DIR"

# ------------------------------------------------------------
# 5) git init (só se ainda não existir)
# ------------------------------------------------------------
if [ ! -d ".git" ]; then
    echo -e "${G}[INFO]${N} Inicializando repositório git..."
    git init
else
    echo -e "${G}[OK]${N} Repositório git já existe."
fi

# ------------------------------------------------------------
# 6) Adiciona tudo e faz commit (só se houver mudanças)
# ------------------------------------------------------------
git add -A || true

if ! git diff --cached --quiet; then
    git commit -m "Atualização do projeto Outlast Android ($(date +%F\ %H:%M))"
else
    echo -e "${Y}[AVISO]${N} Nada novo para commitar."
fi

# ------------------------------------------------------------
# 7) Garante branch main
# ------------------------------------------------------------
git branch -M main

# ------------------------------------------------------------
# 8) Configura remote origin (ou reutiliza o existente)
# ------------------------------------------------------------
if git remote get-url origin >/dev/null 2>&1; then
    echo -e "${G}[OK]${N} Remote origin já configurado: $(git remote get-url origin)"
else
    echo
    echo -e "${C}Informe o link do repositório (ex: https://github.com/usuario/outlast-android.git)${N}"
    read -rp "URL do repo: " REPO_URL
    if [ -z "$REPO_URL" ]; then
        echo -e "${R}[ERRO]${N} URL vazia. Abortando."
        exit 1
    fi

    # Cria o repositório automaticamente se não existir (via gh)
    REPO_NAME="$(basename "$REPO_URL" .git)"
    if ! gh repo view "$REPO_NAME" >/dev/null 2>&1; then
        echo -e "${Y}[INFO]${N} Repositório '$REPO_NAME' não existe. Criando..."
        gh repo create "$REPO_NAME" --public --source=. --remote=origin --push || true
    fi

    git remote add origin "$REPO_URL" 2>/dev/null || \
        git remote set-url origin "$REPO_URL"
fi

# ------------------------------------------------------------
# 9) Push final
# ------------------------------------------------------------
echo -e "${Y}[INFO]${N} Enviando para o GitHub..."
if git push -u origin main; then
    echo -e "${G}[OK]${N} Push concluído com sucesso!"
else
    echo -e "${Y}[AVISO]${N} Push falhou na primeira tentativa. Tentando forçar fast-forward..."
    git pull --rebase origin main || true
    git push -u origin main
fi

echo
echo -e "${G}Pronto!${N} Veja o APK em: Actions → build-apk"

name: Build Launcher APK

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      # 1) Checkout do código
      - name: Checkout
        uses: actions/checkout@v4

      # 2) Prepara JDK 17
      - name: Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      # 3) Prepara Android SDK
      - name: Setup Android SDK
        uses: android-actions/setup-android@v3

      # 4) Instala build-tools e platform
      - name: Install Android components
        run: |
          sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

      # 5) Cria projeto Gradle mínimo do launcher
      - name: Create Gradle project
        run: |
          mkdir -p launcher/app/src/main/java/com/outlast/launcher
          mkdir -p launcher/app/src/main/res/values
          mkdir -p launcher/app/src/main/res/layout
          mkdir -p launcher/app/src/main/res/mipmap-anydpi-v26

          # settings.gradle
          cat > launcher/settings.gradle <<'EOF'
          rootProject.name = "OutlastLauncher"
          include ':app'
          EOF

          # build.gradle raiz
          cat > launcher/build.gradle <<'EOF'
          buildscript {
              repositories { google(); mavenCentral() }
              dependencies {
                  classpath 'com.android.tools.build:gradle:8.5.0'
              }
          }
          allprojects {
              repositories { google(); mavenCentral() }
          }
          EOF

          # gradle.properties
          cat > launcher/gradle.properties <<'EOF'
          org.gradle.jvmargs=-Xmx2048m
          android.useAndroidX=true
          EOF

          # app/build.gradle
          cat > launcher/app/build.gradle <<'EOF'
          apply plugin: 'com.android.application'

          android {
              namespace 'com.outlast.launcher'
              compileSdk 34

              defaultConfig {
                  applicationId 'com.outlast.launcher'
                  minSdk 24
                  targetSdk 34
                  versionCode 1
                  versionName '1.0'
              }
              buildTypes {
                  release {
                      minifyEnabled false
                  }
              }
          }

          dependencies {
              implementation 'androidx.appcompat:appcompat:1.7.0'
          }
          EOF

          # AndroidManifest.xml
          mkdir -p launcher/app/src/main
          cat > launcher/app/src/main/AndroidManifest.xml <<'EOF'
          <?xml version="1.0" encoding="utf-8"?>
          <manifest xmlns:android="http://schemas.android.com/apk/res/android">
              <application
                  android:allowBackup="true"
                  android:label="Outlast Launcher"
                  android:theme="@style/Theme.AppCompat">
                  <activity
                      android:name=".MainActivity"
                      android:exported="true">
                      <intent-filter>
                          <action android:name="android.intent.action.MAIN" />
                          <category android:name="android.intent.category.LAUNCHER" />
                      </intent-filter>
                  </activity>
              </application>
          </manifest>
          EOF

          # MainActivity.java
          cat > launcher/app/src/main/java/com/outlast/launcher/MainActivity.java <<'EOF'
          package com.outlast.launcher;

          import android.content.Intent;
          import android.os.Bundle;
          import android.widget.Button;
          import android.widget.LinearLayout;
          import android.widget.TextView;
          import androidx.appcompat.app.AppCompatActivity;

          public class MainActivity extends AppCompatActivity {
              @Override
              protected void onCreate(Bundle savedInstanceState) {
                  super.onCreate(savedInstanceState);

                  LinearLayout layout = new LinearLayout(this);
                  layout.setOrientation(LinearLayout.VERTICAL);
                  layout.setPadding(40, 40, 40, 40);

                  TextView titulo = new TextView(this);
                  titulo.setText("Outlast Android Launcher");
                  titulo.setTextSize(24);
                  layout.addView(titulo);

                  Button btn = new Button(this);
                  btn.setText("▶ Iniciar Outlast (abre o Termux)");
                  btn.setOnClickListener(v -> abrirTermux());
                  layout.addView(btn);

                  setContentView(layout);
              }

              private void abrirTermux() {
                  // 1) Tenta abrir o Termux e rodar o script direto
                  try {
                      Intent i = new Intent();
                      i.setClassName("com.termux", "com.termux.app.TermuxActivity");
                      i.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);

                      // Extras que o Termux entende para autoexecutar comando
                      i.putExtra("com.termux.RUN_COMMAND_PATH",
                              "/data/data/com.termux/files/home/outlast-android/run-android.sh");
                      i.putExtra("com.termux.RUN_COMMAND_BACKGROUND", false);
                      i.putExtra("com.termux.RUN_COMMAND_SESSION_ACTION", 0);

                      // Tenta abrir o Termux com o comando
                      Intent runCmd = new Intent();
                      runCmd.setClassName("com.termux", "com.termux.app.RunCommandService");
                      runCmd.setAction("com.termux.RUN_COMMAND");
                      runCmd.putExtra("com.termux.RUN_COMMAND_PATH", "/data/data/com.termux/files/usr/bin/bash");
                      runCmd.putExtra("com.termux.RUN_COMMAND_ARGUMENTS",
                              new String[]{"-c",
                                      "cd ~/outlast-android 2>/dev/null; bash run-android.sh"});
                      runCmd.putExtra("com.termux.RUN_COMMAND_BACKGROUND", false);
                      runCmd.putExtra("com.termux.RUN_COMMAND_SESSION_ACTION", 0);
                      startService(runCmd);

                      startActivity(i);
                  } catch (Exception e) {
                      // Fallback: apenas abre o Termux
                      Intent i = getPackageManager().getLaunchIntentForPackage("com.termux");
                      if (i != null) {
                          i.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                          startActivity(i);
                      }
                  }
              }
          }
          EOF

      # 6) Gera Gradle Wrapper e compila APK debug
      - name: Setup Gradle
        uses: gradle/actions/setup-gradle@v3
        with:
          gradle-version: 8.7

      - name: Build APK
        working-directory: launcher
        run: |
          gradle wrapper --gradle-version 8.7 || true
          gradle assembleDebug --stacktrace

      # 7) Sobe o APK como artifact
      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: outlast-launcher-apk
          path: launcher/app/build/outputs/apk/debug/app-debug.apk

# Outlast Android Port — Termux + Box64 + Wine

Port do jogo **Outlast** para Android executando o executável Windows
(`OLGame.exe`) via **Box64 + Wine** dentro do **Termux**, com aceleração
gráfica pelo **Termux:X11** e áudio via **PulseAudio**.

Fluxo de uso:


---

## ⚠️ Aviso importante

- O script **não modifica, apaga ou escreve** na pasta do jogo
  `/storage/emulated/0/Outlast/`. Ele apenas **lê** e executa o `.exe`.
- Todo o WinePrefix fica em `~/.wine-outlast` (separado).
- Logs vão para `~/outlast.log`.

---

## 📁 Estrutura esperada do jogo

Coloque os arquivos originais do Outlast em:


O `run-android.sh` verifica se esses caminhos existem antes de iniciar.

---

## 🚀 Passo 1 — Rodar no Termux

Instale as dependências uma vez:

```bash
pkg update && pkg upgrade
pkg install x11-repo root-repo
pkg install termux-x11-nightly pulseaudio box64 wine git gh