# ============================================================================
# Tema "islas" — capa de islas sobre Powerlevel10k
# ============================================================================
# Se carga desde ~/.oh-my-zsh/custom/themes/islas.zsh-theme.
#
# Orden de carga:
#   1. ~/.p10k.zsh    base de Powerlevel10k (colores, segmentos, separadores)
#   2. este archivo   islas: usuario + mono + franja + ruta + carpeta
#
# Aca se editan los colores y los emojis del mono y de la carpeta.
# `p10k configure`
# puede regenerar ~/.p10k.zsh sin romper el diseno: esta capa se vuelve a
# aplicar en cada shell nueva.
#
# Paleta Nord usada:
#   rojo #bf616a - amarillo #ebcb8b - verde #a3be8c - cian #88c0d0
# ============================================================================

# ---------------------------------------------------------------------------
# 1. Base de Powerlevel10k
# ---------------------------------------------------------------------------
[[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ---------------------------------------------------------------------------
# 2. Hueco transparente entre islas
# ---------------------------------------------------------------------------
# Segmento invisible que crea el hueco. Solo se dibuja si el segmento
# anterior esta visible, asi los segmentos ocultos no dejan huecos
# acumulados.
function prompt_espacio() {
  if [[ $_p9k__prompt_side == right ]]; then
    # Lado derecho: dibuja el tope derecho del segmento anterior con su
    # propio color (${_p9k__bg}) sobre fondo transparente. -e permite que
    # ${_p9k__bg} se expanda recien al renderizar el prompt.
    p10k segment -b '' -e -t '%F{${_p9k__bg}}'$'\uE0B4''%f ' -c '${_p9k__bg:#NONE}'
  else
    # Lado izquierdo: solo el hueco; el tope lo dibuja p10k con el separador.
    p10k segment -b '' -t ' ' -c '${_p9k__bg:#NONE}'
  fi
  # Fuerza "sin fondo" para que el siguiente segmento dibuje su propio tope
  # inicial transparente en vez de encadenarse al color anterior.
  _p9k__prompt+='${${_p9k__bg::=NONE}:+}'
}
# Mismo comportamiento en el instant prompt.
function instant_prompt_espacio() {
  prompt_espacio
}
# El hueco ya lo pone el contenido; no agregar relleno extra.
typeset -g POWERLEVEL9K_ESPACIO_LEFT_{LEFT,RIGHT}_WHITESPACE=
typeset -g POWERLEVEL9K_ESPACIO_RIGHT_{LEFT,RIGHT}_WHITESPACE=
# Si el espaciador quedara primero o ultimo, que no pinte topes de color.
typeset -g POWERLEVEL9K_ESPACIO_LEFT_PROMPT_{FIRST_SEGMENT_START,LAST_SEGMENT_END}_SYMBOL=
typeset -g POWERLEVEL9K_ESPACIO_RIGHT_PROMPT_{FIRST_SEGMENT_START,LAST_SEGMENT_END}_SYMBOL=
# El tope derecho ya se dibuja en el contenido; el separador queda vacio.
typeset -g POWERLEVEL9K_ESPACIO_RIGHT_SEGMENT_SEPARATOR=

# ---------------------------------------------------------------------------
# 3. Isla de KDE (texto + icono, misma isla, fondos independientes)
# ---------------------------------------------------------------------------
# "KDE" primero y luego el glifo. Son dos segmentos pegados (sin `espacio`),
# asi se ven como una sola isla pero con fondo distinto cada uno.
function prompt_isla_kde() { p10k segment -b '#5e81ac' -f '#eceff4' -t 'KDE' }
function instant_prompt_isla_kde() { prompt_isla_kde }

function prompt_isla_kde_icon() { p10k segment -b '#d8dee9' -f '#2e3440' -t $'\uf332' }
function instant_prompt_isla_kde_icon() { prompt_isla_kde_icon }

# ---------------------------------------------------------------------------
# 4. Isla del usuario (nombre + mono, misma isla, fondos independientes)
# ---------------------------------------------------------------------------
# Nombre de usuario y emoji del mono pegados (sin `espacio`).
function prompt_usuario() { p10k segment -b '#8fbcbb' -f '#2e3440' -t "$USER" }
function instant_prompt_usuario() { prompt_usuario }

function prompt_isla_mono() { p10k segment -b '#b48ead' -f '#2e3440' -t '🐵' }
function instant_prompt_isla_mono() { prompt_isla_mono }

# ---------------------------------------------------------------------------
# 6. Franja arcoiris
# ---------------------------------------------------------------------------
# Islas de un caracter dibujadas pegadas, sin `espacio` entre ellas, para
# que formen un degradado continuo.
#
# Ojo: el cuerpo es un espacio duro (NBSP). Con un espacio normal p10k lo
# considera contenido vacio y solo dibuja las tapas, sin relleno de color.
function prompt_arco1() { p10k segment -b '#bf616a' -t $'\u00A0' }  # rojo
function instant_prompt_arco1() { prompt_arco1 }
function prompt_arco2() { p10k segment -b '#ebcb8b' -t $'\u00A0' }  # amarillo
function instant_prompt_arco2() { prompt_arco2 }
function prompt_arco3() { p10k segment -b '#a3be8c' -t $'\u00A0' }  # verde
function instant_prompt_arco3() { prompt_arco3 }
function prompt_arco4() { p10k segment -b '#88c0d0' -t $'\u00A0' }  # cian
function instant_prompt_arco4() { prompt_arco4 }
# El contenido ya es el espacio; no agregar relleno extra.
typeset -g POWERLEVEL9K_ARCO1_LEFT_{LEFT,RIGHT}_WHITESPACE=
typeset -g POWERLEVEL9K_ARCO2_LEFT_{LEFT,RIGHT}_WHITESPACE=
typeset -g POWERLEVEL9K_ARCO3_LEFT_{LEFT,RIGHT}_WHITESPACE=
typeset -g POWERLEVEL9K_ARCO4_LEFT_{LEFT,RIGHT}_WHITESPACE=

# ---------------------------------------------------------------------------
# 7. Isla de la ruta (directorio + carpeta, misma isla, fondos independientes)
# ---------------------------------------------------------------------------
# Se oculta el icono Nerd Font que p10k pone antes de la ruta; el emoji de
# carpeta va pegado a la ruta como otro segmento (sin `espacio`).
typeset -g POWERLEVEL9K_DIR_VISUAL_IDENTIFIER_EXPANSION=''

function prompt_isla_carpeta() { p10k segment -b '#a3be8c' -f '#2e3440' -t '📁' }
function instant_prompt_isla_carpeta() { prompt_isla_carpeta }

# ---------------------------------------------------------------------------
# 9. Isla del reloj (prompt derecho)
# ---------------------------------------------------------------------------
# La hora ya no lleva el glifo Nerd Font: el reloj va en su propia isla,
# pegada a la izquierda de la hora (sin `espacio` entre ellas).
typeset -g POWERLEVEL9K_TIME_VISUAL_IDENTIFIER_EXPANSION=''
function prompt_isla_reloj() { p10k segment -b '#88c0d0' -f '#2e3440' -t '🕒' }
function instant_prompt_isla_reloj() { prompt_isla_reloj }

# ---------------------------------------------------------------------------
# 10. Orden de los segmentos (izquierda y derecha)
# ---------------------------------------------------------------------------
# El mono va pegado al usuario y la carpeta a la ruta: sin `espacio` entre
# esas islas. La franja va pegada al mono. `vcs` va en la segunda linea para
# despejar la primera. `arco4` queda comentado: con 4 colores ya alcanza
# (por ahora).
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  isla_kde                # isla: texto "KDE"
  isla_kde_icon           # isla: icono KDE (pegado)
  espacio                 # hueco
  usuario                 # isla: usuario
  isla_mono               # isla: mono (pegado)
  # --- franja arcoiris (desactivada; quitar # para reactivarla) ---
  #arco1                   # franja: rojo
  #arco2                   # franja: amarillo
  #arco3                   # franja: verde
  #arco4                   # franja: cian
  espacio                 # hueco antes de dir
  dir                     # isla: directorio actual
  isla_carpeta            # isla: carpeta (pegada)
  espacio                 # hueco despues de la carpeta
  newline                 # \n
  vcs                     # git status
  prompt_char             # simbolo del prompt
)

# Prompt derecho: el reloj va pegado a la hora, a su izquierda.
# El `espacio` anterior deja el hueco con el segmento previo; entre
# `isla_reloj` y `time` no hay `espacio`.
typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
  # =========================[ Line #1 ]=========================
  status                  # exit code of the last command
  espacio                 # isla: hueco transparente
  command_execution_time  # duration of the last command
  espacio                 # isla: hueco transparente
  background_jobs         # presence of background jobs
  espacio                 # isla: hueco transparente
  direnv                  # direnv status
  espacio                 # isla: hueco transparente
  asdf                    # asdf version manager
  espacio                 # isla: hueco transparente
  virtualenv              # python virtual environment
  espacio                 # isla: hueco transparente
  anaconda                # conda environment
  espacio                 # isla: hueco transparente
  pyenv                   # python environment
  espacio                 # isla: hueco transparente
  isla_reloj              # isla: reloj (pegada a time)
  time                    # current time
  # =========================[ Line #2 ]=========================
  newline
)
