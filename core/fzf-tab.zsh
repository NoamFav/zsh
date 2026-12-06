# ── fzf-tab ──────────────────────────────────────────────────────────────────
# fzf-tab ignores FZF_DEFAULT_OPTS unless told otherwise, which is why it was
# plain white. Previews only for commands that take files, nothing anywhere else

zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':completion:*:git-checkout:*' sort false

_ftb_files='(cd|__zoxide_z|z|ls|eza|lt|tree|bat|cat|less|head|tail|nvim|nv|vim|vi|code|open|cp|mv|rm|ln|chmod|source|.|y|yazi|du|file|tar|unzip|python|python3|cc|gcc|clang|norminette)'
zstyle ":fzf-tab:complete:${_ftb_files}:*" fzf-preview "$ZSH_CONFIG_DIR/bin/ftb-preview"' "$realpath"'
zstyle ":fzf-tab:complete:${_ftb_files}:*" fzf-flags --preview-window=right,55%,border-left,wrap
unset _ftb_files
