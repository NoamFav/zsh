# learner.zsh — 42-CommonCore monorepo → one learner repo per project
#
# a project is any path in the repo, at any depth. map it once:
#   git config learner.OOP/PythonPiscine/CodeCultivation.remote <remote-name-or-url>
# (a remote name from `git remote add`, or just paste the vogsphere URL)
# unmap it once validated, so nothing can touch the graded repo:
#   git config --unset learner.OOP/PythonPiscine/CodeCultivation.remote
#
# which projects a command acts on:
#   no args, at repo root      → every mapped project
#   no args, in a category dir → every mapped project under it (OOP/, OOP/PythonPiscine/)
#   no args, inside a project  → that project, from any depth (ex3/ included)
#   args                       → mapped path, bare name (codecultivation), or a dir path
#
# submodules (ProgFund/Libnf) are already their own repo: the commit the
# monorepo pins gets pushed as-is, no split.

# sets top (monorepo root) + rel (where you are in it) — works from inside a submodule too
_learner_ctx() {
  local sup
  top=$(git rev-parse --show-toplevel) || return 1
  rel=$(git rev-parse --show-prefix); rel=${rel%/}
  sup=$(git rev-parse --show-superproject-working-tree)
  if [[ -n $sup ]]; then
    rel=${top#$sup/}${rel:+/$rel}
    top=$sup
  fi
}

# appends the projects to act on to the caller's `targets`
_learner_dirs() {
  setopt localoptions extendedglob
  local -a mapped hits
  local a p
  mapped=(${${${(f)"$(git -C $top config --name-only --get-regexp '^learner\..*\.remote$')"}#learner.}%.remote})

  # a repo-relative spot → the project it sits in, or everything mapped below it
  _learner_pick() {
    local q=$1
    [[ -z $1 ]] && { targets+=($mapped); return }
    while [[ $q != . ]]; do
      (( ${mapped[(Ie)$q]} )) && { targets+=($q); return }
      q=${q:h}
    done
    targets+=(${(M)mapped:#$1/*})
  }

  (( $# )) || { _learner_pick "$rel"; return }
  for a; do
    if (( ${mapped[(Ie)$a]} )); then targets+=($a); continue; fi
    hits=(${(M)mapped:#(#i)(*/|)$a})
    if   (( $#hits == 1 )); then targets+=($hits)
    elif (( $#hits > 1 ));  then print -u2 "learner: '$a' is ambiguous: $hits"
    elif [[ -d $a ]];       then p=${${a:A}#${top:A}}; _learner_pick "${p#/}"
    else                         print -u2 "learner: '$a' isn't mapped"
    fi
  done
}

# fetches the learner repo and compares; sets remote url repo head tip ahead behind
_learner_probe() {
  local dir=$1
  remote=$(git -C $top config "learner.$dir.remote") || { print "$dir: not mapped"; return 1 }
  url=$(git -C $top remote get-url "$remote" 2>/dev/null) || url=$remote

  if [[ $(git -C $top ls-files -s -- "$dir") == 160000* ]]; then
    repo=$top/$dir
    head=$(git -C $top rev-parse -q --verify "main:$dir") || { print "$dir: submodule not on main"; return 1 }
  else
    repo=$top
    [[ -n $(git -C $top log -1 --format=%h main -- "$dir") ]] || { print "$dir: nothing committed"; return 1 }
    head=$(git -C $top subtree split -q --prefix="$dir" main 2>/dev/null) || { print "$dir: split failed"; return 1 }
  fi

  tip= ahead=0 behind=0
  if git -C $repo fetch -q "$url" "+refs/heads/main:refs/learner/$dir" 2>/dev/null; then
    tip=$(git -C $repo rev-parse "refs/learner/$dir")
    read ahead behind <<< "$(git -C $repo rev-list --left-right --count "$head...$tip")"
  elif git ls-remote -q "$url" >/dev/null 2>&1; then
    ahead=$(git -C $repo rev-list --count "$head")    # reachable, just empty
  else
    print "$dir: can't reach $remote"; return 1
  fi
}

# lstatus [project...]  → is each learner repo in sync with the monorepo?
lstatus() {
  local top rel dir remote url repo head tip ahead behind
  local -aU targets
  _learner_ctx || return 1
  _learner_dirs "$@"
  (( $#targets )) || { print "lstatus: nothing mapped here"; return 1 }

  for dir in $targets; do
    _learner_probe "$dir" || continue
    if   [[ -z $tip ]];          then print "∅ $dir → $remote: empty, $ahead to push"
    elif (( !ahead && !behind )); then print "✓ $dir → $remote: in sync"
    elif (( !behind ));           then print "↑ $dir → $remote: $ahead to push"
    else                               print "✗ $dir → $remote: $behind on learner not in monorepo — diverged, don't force"
    fi
  done
}

# lpush [project...]    → push monorepo origin, then each learner repo that's behind
lpush() {
  local top rel dir remote url repo head tip ahead behind
  local -aU targets
  _learner_ctx || return 1
  _learner_dirs "$@"
  (( $#targets )) || { print "lpush: nothing mapped here"; return 1 }

  # refuses if a submodule commit the monorepo pins was never pushed to its own origin
  git -C $top push --recurse-submodules=check origin main || return 1

  for dir in $targets; do
    _learner_probe "$dir" || continue
    if (( behind )); then
      print "✗ $dir → $remote: $behind on learner not in monorepo — diverged, not touching it"
    elif (( !ahead )); then
      print "✓ $dir → $remote: already in sync"
    else
      print "── $dir → $remote ($ahead)"
      git -C $repo push "$url" "${head}:refs/heads/main"
    fi
  done
}
