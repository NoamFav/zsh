# ── Completion styling ──────────────────────────────────────────────────────
# colour-bearing styles (messages, warnings, list-colors) are in core/palette.zsh

# fzf-tab draws the menu, zsh's own one just gets in its way. Same pattern as
# OMZ's lib/completion.zsh, which sets menu select and beats a plain ':completion:*'
zstyle ':completion:*:*:*:*:*' menu no
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]' # plain on purpose, fzf-tab drops escapes and uses this to group
