# ── Oh My Zsh ────────────────────────────────────────────────────────────────

export ZSH="$HOME/.dev/oh-my-zsh"
export ZSH_CUSTOM="$HOME/.dev/oh-my-zsh/custom"

fpath+=("$ZSH_CUSTOM/plugins/zsh-completions/src")

plugins=(
    git
    fzf-tab # replaces the default completion menu with fzf
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

[[ -f $HOMEBREW_PREFIX/share/forgit/forgit.plugin.zsh ]] && \
    source "$HOMEBREW_PREFIX/share/forgit/forgit.plugin.zsh"
