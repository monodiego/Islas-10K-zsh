# vim:ft=zsh ts=2 sw=2 sts=2 et fenc=utf-8
################################################################
# Tema "islas" para Oh My Zsh
#
# Prompt de islas sobre Powerlevel10k:
#   [sistema] [usuario] [🐵] [franja arcoiris] [directorio] [📁] ...
#
# Uso:  ZSH_THEME="islas"   (en ~/.zshrc)
#
# El tema carga, en este orden:
#   1. El motor de Powerlevel10k.
#   2. ~/.p10k.zsh como base (colores, segmentos, separadores).
#   3. La capa de islas:
#        ${XDG_CONFIG_HOME:-$HOME/.config}/p10k-islas/islas.zsh
#
# Como las islas se aplican en cada arranque, `p10k configure` puede
# regenerar ~/.p10k.zsh sin borrar el diseno.
################################################################

# 1) Motor de Powerlevel10k (se busca en los lugares habituales).
() {
  local f
  for f in \
    "${ZSH_CUSTOM:-$ZSH/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme" \
    "$ZSH/themes/powerlevel10k/powerlevel10k.zsh-theme" \
    "$HOME/powerlevel10k/powerlevel10k.zsh-theme"
  do
    if [[ -r $f ]]; then
      typeset -g P10K_ISLAS_P10K=$f
      return 0
    fi
  done
  return 1
}

if [[ -n ${P10K_ISLAS_P10K:-} ]]; then
  source $P10K_ISLAS_P10K
else
  print -ru2 -- "[islas] No encontre Powerlevel10k; se usara el prompt por defecto."
fi

# 2) Configuracion del tema: base + islas.
typeset -g P10K_ISLAS_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/p10k-islas
if [[ -r $P10K_ISLAS_DIR/islas.zsh ]]; then
  source $P10K_ISLAS_DIR/islas.zsh
else
  print -ru2 -- "[islas] Falta $P10K_ISLAS_DIR/islas.zsh (config del tema)."
fi
