# ── Completion styling ──────────────────────────────────────────────────────
# colour-bearing styles (messages, warnings, list-colors) are in core/palette.zsh

zstyle ':completion:*' menu no # fzf-tab draws the menu, zsh's own one just gets in its way
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]' # plain on purpose, fzf-tab drops escapes and uses this to group
