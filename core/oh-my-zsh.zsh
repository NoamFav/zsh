# ── Oh My Zsh ────────────────────────────────────────────────────────────────

export ZSH="$HOME/.dev/oh-my-zsh"
export ZSH_CUSTOM="$HOME/.dev/oh-my-zsh/custom"

# highlight colours live in core/palette.zsh, which runs before this

# zsh-completions keeps its completions in src/, which OMZ never adds to fpath
# when it's listed as a plugin
fpath+=("$ZSH_CUSTOM/plugins/zsh-completions/src")

# load order: fzf-tab before anything that wraps widgets, syntax-highlighting last
plugins=(
    git
    fzf-tab # replaces the default completion menu with fzf
    zsh-autosuggestions
    zsh-syntax-highlighting
)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    echo "⚠️  oh-my-zsh not found at $ZSH"
fi

# after OMZ on purpose: its git plugin defines ga, gd, glo, gco... and would
# overwrite forgit's versions if forgit went first. brew on the Mac, a plain
# clone into the OMZ custom dir on the cluster
for _forgit in "$HOMEBREW_PREFIX/share/forgit/forgit.plugin.zsh" \
               "$ZSH_CUSTOM/plugins/forgit/forgit.plugin.zsh"; do
    [[ -f $_forgit ]] && { source "$_forgit"; break }
done
unset _forgit
