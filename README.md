# Islas-10K-zsh

Tema **`islas`** para Oh My Zsh, construido sobre Powerlevel10k: un prompt estilo "islas" (segmentos pegados con fondo independiente) pensado para KDE/Plasma.

Hecho con ayuda de **OpenCode** (modelo: **opencode/big-pickle**).

![concepto]
`[KDE][]  [usuario][🐵]  [ruta][📁] ... [✔][🕒][hora]`

## Qué incluye

- Tema `islas` para Oh My Zsh (`themes/islas.zsh-theme`).
- Capa editable del diseño (`config/p10k-islas/islas.zsh`) con soporte para variantes en `config/p10k-islas/variants/`.
- Base recomendada de Powerlevel10k (`p10k/p10k.zsh`).
- Fuente **ShureTechMono Nerd Font** (Regular/Mono/Propo) + licencia OFL.
- Esquemas de color **Nord** y **Nordic** para Konsole / Kwi (`.colorscheme`).

## Compatibilidad

Probado/dirigido a distros Linux basadas en **Ubuntu con KDE**:
- Kubuntu
- KDE neon
- Tuxedo OS

Requiere: `zsh`, `git`, `curl`, `fontconfig`, Oh My Zsh y Powerlevel10k. El instalador puede instalar todo esto.

## Instalación rápida

```bash
git clone https://github.com/monodiego/Islas-10K-zsh.git
cd Islas-10K-zsh
./install.sh
```

Opciones útiles:

```bash
./install.sh --dry-run      # muestra lo que haría, sin cambiar nada
./install.sh --no-packages  # no instala paquetes del sistema
./install.sh --no-chsh      # no cambia la shell por defecto
```

> El script usa `sudo` para paquetes del sistema y pide la contraseña en pantalla (nunca por stdin). Hace backup de `~/.zshrc` y no sobreescribe un `~/.p10k.zsh` existente.

## Después de instalar

1. Abre una terminal nueva (o cierra sesión).
2. Selecciona la fuente **ShureTechMono Nerd Font Mono** (recomendada) o **ShureTechMono Nerd Font**.
3. Selecciona el esquema **Nord** o **Nordic**:
   - **Konsole**: Configuración → Editar perfil actual → Apariencia.
   - **Kwi**: Configuración → Colores → Terminal (o Importar esquema). Kwi es compatible con esquemas `.colorscheme` de Konsole.

## Uso

En `~/.zshrc`:

```zsh
ZSH_THEME="islas"
```

Archivos importantes:

```text
~/.oh-my-zsh/custom/themes/islas.zsh-theme   # cargador del tema
~/.config/p10k-islas/islas.zsh                # diseño editable (colores, emojis, orden)
~/.p10k.zsh                                   # base Powerlevel10k
```

### Personalizar

Edita `~/.config/p10k-islas/islas.zsh`:
- texto/icono KDE y sus colores
- usuario y emoji (mono)
- ruta y emoji de carpeta
- reloj (emoji + formato)
- franja arcoíris: está comentada en la lista (`arco1..arco4`) para reactivarla cuando quieras

Aplica cambios con:

```bash
exec zsh
```

### Variantes

Puedes guardar variantes en `~/.config/p10k-islas/variants/` y copiar la que quieras como `islas.zsh`. (El repo ya incluye la carpeta `config/p10k-islas/variants/` para ir sumándolas.)

## Cómo revertir

- Restaura el backup de `~/.zshrc`: `~/.zshrc.bak-islas-YYYYMMDD-HHMMSS`.
- Cambia el tema: `ZSH_THEME="robbyrussell"` (o el que uses).
- (Opcional) vuelve a bash: `chsh -s $(which bash)`.

## Estructura del repo

```text
Islas-10K-zsh/
├── install.sh
├── README.md
├── LICENSE
├── CREDITS.md
├── fonts/                 # ShureTechMono Nerd Font + OFL
├── konsole/               # Nord.colorscheme, Nordic.colorscheme
├── themes/                # islas.zsh-theme
├── config/p10k-islas/     # islas.zsh + variants/
└── p10k/                  # p10k.zsh (base)
```

## Créditos y licencias

Ver [CREDITS.md](CREDITS.md). El código/config de este repo se publica bajo la licencia indicada en [LICENSE](LICENSE); las fuentes y esquemas conservan sus licencias originales.
