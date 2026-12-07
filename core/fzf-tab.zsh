# ── fzf-tab ──────────────────────────────────────────────────────────────────
# fzf-tab ignores FZF_DEFAULT_OPTS unless told otherwise, which is why it was
# plain white

zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' fzf-flags --preview-window=right,55%,border-left,wrap
zstyle ':completion:*:git-checkout:*' sort false

# preview only when the list has files in it, whatever the command: `git <tab>`
# gets nothing, `git clone <tab>` falls back to files and gets the pane. fzf-tab
# tags file candidates with realdir, and drops the preview when this comes back empty
_ftb_file_preview() {
  local entry
  for entry in $_ftb_compcap; do
    if [[ $entry == *$'\0'realdir$'\0'* ]]; then
      reply=("$ZSH_CONFIG_DIR/bin/ftb-preview \"\$realpath\"")
      return
    fi
  done
  reply=()
}
zstyle -e ':fzf-tab:complete:*' fzf-preview _ftb_file_preview
