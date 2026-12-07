# ── Palette ─────────────────────────────────────────────────────────────────
# Every colour in this config comes from TN[...], built by bin/palette-gen out of
# ~/.config/palette/tokyonight-night.toml. Change the TOML (or let the wallpaper
# pipeline change it), and every open shell re-themes on its next prompt.

_tn_gen="$ZSH_CONFIG_DIR/bin/palette-gen"
_tn_file="$ZSH_CONFIG_DIR/generated/palette.zsh"
_tn_omp_template="$ZSH_CONFIG_DIR/external/oh-my-posh/default.json"
_tn_loaded=0

zmodload -F zsh/stat b:zstat

# everything that bakes a colour in at set time, so a reload can redo it
_tn_apply() {
  typeset -gA ZSH_HIGHLIGHT_STYLES
  ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=${TN[red]},bold"
  ZSH_HIGHLIGHT_STYLES[reserved-word]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[suffix-alias]="fg=${TN[green]},underline"
  ZSH_HIGHLIGHT_STYLES[global-alias]="fg=${TN[blue1]}"
  ZSH_HIGHLIGHT_STYLES[precommand]="fg=${TN[green]},underline"
  ZSH_HIGHLIGHT_STYLES[autodirectory]="fg=${TN[green]},underline"
  ZSH_HIGHLIGHT_STYLES[globbing]="fg=${TN[yellow]}"
  ZSH_HIGHLIGHT_STYLES[history-expansion]="fg=${TN[blue]}"
  ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=${TN[green]}"
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=${TN[green]}"
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]="fg=${TN[green]}"
  ZSH_HIGHLIGHT_STYLES[rc-quote]="fg=${TN[blue1]}"
  ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]="fg=${TN[yellow]}"
  ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]="fg=${TN[blue1]}"
  ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]="fg=${TN[blue1]}"
  ZSH_HIGHLIGHT_STYLES[assign]="fg=${TN[magenta]}"
  ZSH_HIGHLIGHT_STYLES[redirection]="fg=${TN[yellow]}"
  ZSH_HIGHLIGHT_STYLES[comment]="fg=${TN[comment]}"
  ZSH_HIGHLIGHT_STYLES[arg0]="fg=${TN[blue]}"

  # was unset, so it fell back to fg=8 and borrowed whatever the terminal thought that meant
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=${TN[comment]}"

  zstyle ':completion:*:messages' format "%B%U%F{${TN[yellow]}}%d%f%u%b"
  zstyle ':completion:*:warnings' format "%B%U%F{${TN[red]}}No matches found%f%u%b"
  zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
  zstyle ':fzf-tab:*' group-colors $TN_GROUP_COLORS
}

_tn_load() {
  [[ -r $_tn_file ]] || return 1
  source "$_tn_file"
  _tn_apply
  _tn_loaded=$(zstat +mtime "$_tn_file")
}

# first shell on a fresh machine: nothing generated yet, so build it
[[ -r $_tn_file ]] || "$_tn_gen" >/dev/null || print -u2 "⚠️  palette-gen failed, shell is running uncoloured"
_tn_load

_tn_precmd() {
  # editing the prompt template counts as a palette change too
  [[ $_tn_omp_template -nt $_tn_file ]] && "$_tn_gen" >/dev/null

  [[ -r $_tn_file ]] || return
  (( $(zstat +mtime "$_tn_file") == _tn_loaded )) && return

  _tn_load
  # oh-my-posh holds on to the config it was started with, so start it again
  (( $+commands[oh-my-posh] )) && eval "$(oh-my-posh init zsh --config "$OMP_PATH")"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _tn_precmd
