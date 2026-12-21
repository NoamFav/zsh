# ── Path management (42 cluster: Linux, no sudo, ~5GB home) ──────────────

# user-level installs only, nothing system-wide is writable here
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
export PATH=/home/nfavier/.local/funcheck/host:$PATH
[[ -d "$HOME/.cargo/bin" ]] && export PATH="$HOME/.cargo/bin:$PATH"
[[ -d "$HOME/.local/go/bin" ]] && export PATH="$HOME/.local/go/bin:$PATH"
export DOCKER_CONFIG="$HOME/.dev/docker"

# home is quota'd but goinfre (machine-local, wiped now and then) isn't —
# fine for caches, which can always be rebuilt
if [[ -d "/goinfre/$USER" ]]; then
    export XDG_CACHE_HOME="/goinfre/$USER/.cache"
    mkdir -p "$XDG_CACHE_HOME"
fi

export MANPATH="$HOME/.local/share/man:$MANPATH"
export OMP_PATH="$ZSH_CONFIG_DIR/generated/omp.json" # built from external/oh-my-posh/default.json by palette-gen
export EZA_CONFIG_DIR="$HOME/.config/eza"

export PATH="/sgoinfre/goinfre/Perso/nfavier/ollama/bin:$PATH"
export OLLAMA_MODELS="/sgoinfre/goinfre/Perso/nfavier/ollama/models"
# LS_COLORS, EZA_COLORS and FZF_DEFAULT_OPTS come from core/palette.zsh

