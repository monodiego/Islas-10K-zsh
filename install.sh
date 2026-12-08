#!/usr/bin/env bash
set -Eeuo pipefail

# Islas-10K-zsh installer
# Target: Ubuntu/KDE based distros (Kubuntu, KDE neon, Tuxedo OS)
# - Installs: zsh, oh-my-zsh, powerlevel10k, islas theme, fonts, Konsole/Kwi color schemes
# - Configures: ~/.zshrc (backup) and default shell (chsh)
#
# Safe by default: backups, idempotent, explicit sudo, no password on stdin.

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
NO_SUDO=0
NO_CHSH=0
NO_PACKAGES=0

log()  { printf '\n[islas] %s\n' "$*"; }
warn() { printf '\n[islas][WARN] %s\n' "$*" >&2; }
die()  { printf '\n[islas][ERROR] %s\n' "$*" >&2; exit 1; }

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run]'; printf ' %q' "$@"; printf '\n'
  else
    "$@"
  fi
}

as_root() {
  if [[ $EUID -eq 0 ]]; then
    run "$@"
  else
    [[ "$NO_SUDO" -eq 1 ]] && die "Se necesita sudo para: $* (usa sin --no-sudo)"
    run sudo "$@"
  fi
}

usage() {
  cat <<'USAGE'
Uso: ./install.sh [opciones]

Opciones:
  --dry-run        Muestra lo que haría, sin cambiar nada
  --no-packages    No instala paquetes del sistema (zsh git curl fontconfig)
  --no-chsh        No cambia el shell por defecto
  --no-sudo        No ejecuta sudo (falla si se necesita)
  -h, --help       Muestra esta ayuda

El instalador:
  - instala paquetes (apt) y fuentes
  - instala Oh My Zsh y Powerlevel10k
  - copia el tema "islas" y su config
  - copia los esquemas Nord/Nordic para Konsole/Kwi
  - hace backup y ajusta ~/.zshrc
  - cambia la shell por defecto a zsh (chsh)
USAGE
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --no-packages) NO_PACKAGES=1 ;;
    --no-chsh) NO_CHSH=1 ;;
    --no-sudo) NO_SUDO=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Opción desconocida: $arg (usa --help)" ;;
  esac
done

need_cmd() { command -v "$1" >/dev/null 2>&1; }

backup_file() {
  local f="$1"
  if [[ -f "$f" ]]; then
    local b="${f}.bak-islas-${TS}"
    log "Backup: $f -> $b"
    run cp -a "$f" "$b"
  fi
}

ensure_dir() { run mkdir -p "$1"; }

copy_file() {
  local src="$1" dst="$2"
  ensure_dir "$(dirname "$dst")"
  run cp -a "$src" "$dst"
  log "Copiado: $dst"
}

log "Repo: $REPO_DIR"
log "Usuario: ${USER:-$(id -un)} | Home: $HOME"

if [[ "$DRY_RUN" -eq 1 ]]; then warn "Modo dry-run: no se aplicarán cambios."; fi

# 1) Paquetes (Ubuntu/KDE)
if [[ "$NO_PACKAGES" -eq 0 ]]; then
  if need_cmd apt-get; then
    log "Instalando paquetes del sistema (zsh git curl fontconfig)..."
    as_root apt-get update
    as_root apt-get install -y zsh git curl fontconfig
  else
    warn "No se encontró apt-get. Instala manualmente: zsh git curl fontconfig"
  fi
else
  log "Saltando instalación de paquetes (--no-packages)."
fi

need_cmd git  || warn "git no está disponible (necesario para Oh My Zsh / Powerlevel10k)."
need_cmd curl || warn "curl no está disponible (necesario para instalar Oh My Zsh)."
need_cmd zsh  || warn "zsh no está disponible todavía."

# 2) Oh My Zsh (no invasivo)
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  log "Instalando Oh My Zsh (sin cambiar .zshrc, sin ejecutar zsh, sin chsh)..."
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo '[dry-run] RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"'
  else
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
else
  log "Oh My Zsh ya está instalado: $HOME/.oh-my-zsh"
fi

# 3) Powerlevel10k
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [[ ! -d "$P10K_DIR" ]]; then
  log "Instalando Powerlevel10k en $P10K_DIR ..."
  run git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
else
  log "Powerlevel10k ya está instalado: $P10K_DIR"
fi

# 4) Tema islas + config
copy_file "$REPO_DIR/themes/islas.zsh-theme" "$HOME/.oh-my-zsh/custom/themes/islas.zsh-theme"
copy_file "$REPO_DIR/config/p10k-islas/islas.zsh" "$HOME/.config/p10k-islas/islas.zsh"
ensure_dir "$HOME/.config/p10k-islas/variants"
if [[ -d "$REPO_DIR/config/p10k-islas/variants" ]]; then
  for v in "$REPO_DIR"/config/p10k-islas/variants/*.zsh; do
    [[ -e "$v" ]] || continue
    copy_file "$v" "$HOME/.config/p10k-islas/variants/$(basename "$v")"
  done
fi

# Base p10k (solo si no existe; si existe, no se pisa)
if [[ -f "$HOME/.p10k.zsh" ]]; then
  log "Existe ~/.p10k.zsh: no se sobreescribe (base recomendada en $REPO_DIR/p10k/p10k.zsh)."
else
  copy_file "$REPO_DIR/p10k/p10k.zsh" "$HOME/.p10k.zsh"
fi

# 5) Fuentes
FONT_DIR="$HOME/.local/share/fonts/Islas10K"
ensure_dir "$FONT_DIR"
for f in "$REPO_DIR"/fonts/*.ttf "$REPO_DIR"/fonts/OFL.txt "$REPO_DIR"/fonts/README.md; do
  [[ -e "$f" ]] || continue
  copy_file "$f" "$FONT_DIR/$(basename "$f")"
done
if need_cmd fc-cache; then
  log "Actualizando caché de fuentes..."
  run fc-cache -fv "$FONT_DIR" >/dev/null || run fc-cache -fv
else
  warn "fc-cache no encontrado; instala fontconfig y ejecuta: fc-cache -fv"
fi

# 6) Esquemas Konsole/Kwi
KONSOLE_DIR="$HOME/.local/share/konsole"
ensure_dir "$KONSOLE_DIR"
for s in "$REPO_DIR"/konsole/*.colorscheme; do
  [[ -e "$s" ]] || continue
  copy_file "$s" "$KONSOLE_DIR/$(basename "$s")"
done

# 7) .zshrc (backup + ajuste seguro)
ZSHRC="$HOME/.zshrc"
if [[ ! -f "$ZSHRC" ]]; then
  if [[ -f "$HOME/.oh-my-zsh/templates/zshrc.zsh-template" ]]; then
    log "Creando ~/.zshrc desde plantilla de Oh My Zsh..."
    run cp -a "$HOME/.oh-my-zsh/templates/zshrc.zsh-template" "$ZSHRC"
  else
    log "Creando ~/.zshrc mínimo..."
    if [[ "$DRY_RUN" -eq 0 ]]; then
      printf 'export ZSH="$HOME/.oh-my-zsh"\nZSH_THEME="islas"\nplugins=(git)\nsource "$ZSH/oh-my-zsh.sh"\n' > "$ZSHRC"
    fi
  fi
fi

backup_file "$ZSHRC"

log "Configurando ZSH_THEME=\"islas\" y guard p10k en ~/.zshrc..."
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] editar $ZSHRC (ZSH_THEME=islas + guard p10k)"
else
python3 - "$ZSHRC" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
# theme
if re.search(r'^ZSH_THEME=.*$', s, re.M):
    s = re.sub(r'^ZSH_THEME=.*$', 'ZSH_THEME="islas"', s, flags=re.M)
else:
    s = 'ZSH_THEME="islas"\n' + s

guard = (
    "# Cargar ~/.p10k.zsh solo cuando el tema NO es \"islas\"\n"
    "# (el tema islas ya carga la base y la capa por su cuenta).\n"
    "if [[ \"$ZSH_THEME\" != islas ]]; then\n"
    "  [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh\n"
    "fi\n"
)

# replace classic p10k source line with guard (idempotent)
if 'ZSH_THEME" != islas' not in s:
    pattern = r'(?m)^[ \t]*\[\[\s*!\s*-f\s*~/.p10k.zsh\s*\]\]\s*\|\|\s*source\s*~/.p10k.zsh\s*$'
    if re.search(pattern, s):
        s = re.sub(pattern, guard, s, count=1)
    else:
        # no existing source line: append once
        if not s.endswith('\n'):
            s += '\n'
        s += "\n# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.\n" + guard

open(p, 'w', encoding='utf-8').write(s)
print('zshrc-ok')
PY
fi

# 8) Shell por defecto
ZSH_BIN="$(command -v zsh || true)"
if [[ "$NO_CHSH" -eq 0 && -n "$ZSH_BIN" ]]; then
  current_shell="${SHELL:-}"
  if [[ "$current_shell" != "$ZSH_BIN" ]]; then
    log "Cambiando shell por defecto a $ZSH_BIN (puede pedir tu contraseña)..."
    run chsh -s "$ZSH_BIN" "$USER" || warn "No se pudo cambiar la shell automáticamente. Ejecuta: chsh -s \"$ZSH_BIN\""
  else
    log "La shell por defecto ya es zsh: $ZSH_BIN"
  fi
else
  log "Saltando cambio de shell (--no-chsh o zsh no encontrado)."
fi

log "Listo."
cat <<'NEXT'

Siguientes pasos:
  1) Cierra sesión o abre una terminal nueva.
  2) En Konsole/Kwi: selecciona la fuente "ShureTechMono Nerd Font Mono" (o Regular).
  3) En Konsole/Kwi: elige el esquema de color "Nord" o "Nordic".
     - Konsole: Configuración > Editar perfil actual > Apariencia.
     - Kwi: Configuración > Colores > Terminal (o Importar esquema).
  4) Si usas el tema "islas", tu diseño está en: ~/.config/p10k-islas/islas.zsh

Nota: los pasos con sudo piden contraseña en pantalla; este script nunca la lee por stdin.
NEXT
