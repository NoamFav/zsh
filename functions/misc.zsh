# ── Onefetch integration ────────────────────────────────────────────────────


_onefetch_chpwd() {
    if [[ -d .git ]]; then
        onefetch
        ls
    fi
}

onelist() {
    echo "🎨 Select a language theme for onefetch"
    onefetch -l | fzf \
        --prompt="🌈 Language theme: " \
        --preview 'onefetch -a "$(echo {1} | tr "[:upper:]" "[:lower:]")"' \
        --preview-window=right:70% \
        --border=rounded
}

# ── Dynamic web aliases ──────────────────────────────────────────────────────

typeset -gA web_aliases=(
    "Psycho"     "https://noamfav.github.io/Psycho"
    "Resume"     "https://noamfav.github.io/Resume"
    "bitvoyager" "https://noamfav.github.io/bitvoyager"
    "NF-Software" "https://nf-software.com"
)

# rebinds `web` to whatever this project's page is, per directory (see hooks/directory.zsh)
alias_web() {
    local project_name="${PWD##*/}"
    if [[ -n ${web_aliases[$project_name]} ]]; then
        alias web="echo '🌐 Opening ${project_name}...' && xdg-open ${web_aliases[$project_name]}"
    else
        unalias web 2>/dev/null
    fi
}


# ── cc-status: one txt, two consumers. eza gets it spliced into theme.yml ──
export CC_ROOT=${CC_ROOT:-$HOME/42-CommonCore}
CC_STATUS=$CC_ROOT/.status
CC_EZA_THEME=${EZA_CONFIG_DIR:-$HOME/.config/eza}/theme.yml

cc-status-sync() {
  [[ -r $CC_STATUS && -w $CC_EZA_THEME ]] || return 0
  local -A glyph=(done $'\uf058' wip $'\U000f051f' todo $'\uf10c' fail $'\uf057')
  local -A color=(done '#9ece6a' wip '#e0af68' todo '#565f89' fail '#f7768e')
  local -A seen
  local blk=$(mktemp) out=$(mktemp) p st name   # NOT `path`: zsh ties it to $PATH and you'll brick the shell
  {
    print '  # >>> cc-status (generated from .status, hands off)'
    while read -r p st _; do
      [[ -z $p || $p == \#* ]] && continue
      (( ${+glyph[$st]} )) || { print -u2 "cc-status: '$st' isn't a status, fix $p"; continue }
      name=${${p%/}:t}
      if (( ${+seen[$name]} )); then   # eza keys by bare name; a dup key nukes the whole theme
        [[ ${seen[$name]} == $st ]] || print -u2 "cc-status: $name is both ${seen[$name]} and $st, eza keeps the first"
        continue
      fi
      seen[$name]=$st
      print "  \"$name\": {icon: {glyph: \"${glyph[$st]}\", style: {foreground: \"${color[$st]}\"}}, filename: {foreground: \"${color[$st]}\", is_bold: true}}"
    done < $CC_STATUS
    print '  # <<< cc-status'
  } > $blk
  awk -v f=$blk '
    /# >>> cc-status/ { while ((getline l < f) > 0) print l; skip = 1; next }
    /# <<< cc-status/ { skip = 0; next }
    !skip' $CC_EZA_THEME > $out && cat $out > $CC_EZA_THEME   # cat, not mv: mv would replace your dotfiles symlink
  rm -f $blk $out
}

# every eza alias goes through this; it only regenerates when .status is newer than the theme
eza() { [[ $CC_STATUS -nt $CC_EZA_THEME ]] && cc-status-sync; command eza "$@" }

ollama() {
    pgrep -u "$USER" -x ollama >/dev/null || { command ollama serve &> /tmp/ollama.log &! sleep 1 }
    command ollama "$@"
}
