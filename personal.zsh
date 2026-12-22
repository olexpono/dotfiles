export BRANCH_PREFIX=olex

[[ -d /opt/homebrew/bin ]] && export PATH="/opt/homebrew/bin:$PATH"
[[ -d /usr/local/bin ]] && export PATH="/usr/local/bin:$PATH"

alias cl="claude --permission-mode=auto"
alias cx="claude"
alias bop="python3 $DOTFILES_DIR/.local/bin/pr-status.py"
alias syncmovies="rclone copy whatbox:files movies: --include '*.mkv' -P"

alias xcommit="git commit --no-gpg-sign"
alias branchpurge="git branch --merged | grep -v \"\*\" | xargs -n 1 git branch -d"
alias ack="noglob rg"
alias to="source ~/.zshrc"
alias tl="tmux list-sessions"
alias td="tmux detach"
alias gg="git status"
alias gsm="git checkout main; git pull; git checkout -"
alias nuke-reinstall="npm clean-install"
alias pip="nocorrect pip"

mux() {
    if ! command -v tmux &> /dev/null; then
        echo "Error: tmux is not installed"
        return 1
    fi

    # The dev environment wraps the terminal in its own tmux server
    # (socket named dev-* or stratus-*). Only that outer layer may be nested into.
    if [ -n "$TMUX" ]; then
        if [[ "${${TMUX%%,*}:t}" != (dev|stratus)-* ]]; then
            echo "Already inside a \e[33mmux\e[0m session"
            return 0
        fi
        local TMUX=  # unset for nested start; scoped to this function
    fi

    # If an argument is provided, use it as the session name
    local session_name="$1"

    # Help
    if [ "$session_name" = "-h" ] || [ "$session_name" = "--help" ]; then
        echo "mux [session]: Entry point into tmux"
        echo " $ mux            - connects to any running session, else creates [0]"
        echo " $ mux [session]  - attempts to connect to [session] if exists, else starts it"
        return 0
    fi

    if [ -n "$session_name" ]; then
        # Try to attach to named session, create if it doesn't exist
        tmux attach-session -t "$session_name" 2>/dev/null || tmux new-session -s "$session_name"
    else
        # No argument - attach to any existing session or create a new one
        if tmux list-sessions &> /dev/null; then
            tmux attach-session
        else
            tmux new-session
        fi
    fi
}

# gb was an alias until 2026-09; zsh expands aliases at parse time, so
# re-sourcing into a shell that still has it fails without this unalias.
unalias gb 2>/dev/null
gb() {
  emulate -L zsh
  local -A wt_fg=(
    teal    23
    blue    17
    magenta 53
    orange  94
    lime    22
    purple  54
  )
  local default_fg=147

  git rev-parse --is-inside-work-tree &>/dev/null || { echo "gb: not a git repo" >&2; return 1 }

  # branch -> worktree path, for branches checked out in some worktree
  local -A active_wt
  local branch wtpath
  while IFS='|' read -r branch wtpath; do
    [[ -z "$wtpath" ]] && continue
    active_wt[$branch]=$wtpath
  done < <(git for-each-ref --format='%(refname:short)|%(worktreepath)' refs/heads)

  for branch in "${(@ko)active_wt}"; do
    wtpath=${active_wt[$branch]}
    local fg=$default_fg name=""
    for name in teal blue magenta orange lime purple; do
      if [[ $wtpath == *$name* ]]; then
        fg=${wt_fg[$name]}
        break
      fi
    done
    printf -- '-> %s  \e[38;5;%sm%s\e[0m\n' "$branch" "$fg" "$wtpath"
  done

  # latest branches checked out (any worktree, any time on this machine),
  # excluding branches currently active in a worktree, newest first, max 8
  local -a wt_paths
  wt_paths=("${(@f)$(git worktree list --porcelain | awk '/^worktree /{print substr($0,10)}')}")

  local count=0
  local -A seen
  while IFS=' ' read -r _ branch; do
    [[ -z "$branch" ]] && continue
    [[ -n ${active_wt[$branch]} ]] && continue
    [[ -n ${seen[$branch]} ]] && continue
    git show-ref --verify --quiet "refs/heads/$branch" || continue
    seen[$branch]=1
    printf -- '   %s\n' "$branch"
    (( ++count >= 8 )) && break
  done < <(
    for wtpath in "${wt_paths[@]}"; do
      git -C "$wtpath" reflog show --date=unix HEAD 2>/dev/null
    done |
      sed -n 's/^[^ ]* HEAD@{\([0-9]*\)}: checkout: moving from .* to \(.*\)$/\1 \2/p' |
      sort -rn
  )
}

swib() {
  emulate -L zsh

  if (( $# != 1 )); then
    print -u2 "usage: swib <branch>"
    return 1
  fi

  git rev-parse --is-inside-work-tree &>/dev/null || {
    print -u2 "swib: not a git repo"
    return 1
  }

  local branch=${1#refs/heads/}
  local worktree_path
  worktree_path=$(git for-each-ref --format='%(worktreepath)' "refs/heads/$branch") || return 1

  if [[ -n $worktree_path ]]; then
    builtin cd -- "$worktree_path"
  else
    git switch "$branch"
  fi
}

function rootcommit() {
  git log -1 &> /dev/null
  if [ $? -eq 0 ];
  then
    echo 'No commit created, looks like this is a non-empty git repo.'
  else
    git reset *
    git commit --allow-empty -m "Root commit"
  fi;
}

function attach () { tmux attach -t "$@" }

function lf() {
    if [ -z "$1" ]
    then
      ll
    else
      ls -1 **/*"$@"*
    fi
}

function hgrep() {
    if [ -z "$1" ]
    then
        fc -l 1
    else
        fc -l 1 | grep "$@"
    fi
}

function bgrep() {
    if [ -z "$1" ]
    then
      git branch
    else
      git branch | grep "$@"
    fi
}

function poop() {
  if [[ -z $2 ]]
  then
    ps -alx | grep -v grep | grep "$@" | awk '{print $2, "💩   ", $15, $16}'
  else
    ps -alx | awk '{print $2}'
  fi
}

function signit() {
  if [[ `git log --format='%ae' -1` =~ (tholex|olex.pono)@gmail.com ]];
  then
    git commit --amend --author="Olex Ponomarenko <olex.pono@gmail.com>" --no-edit -n -S
  else
    echo 'Skip? commit by' `git log --format='%ae' -1`
  fi;
}

[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
[[ -d "$HOME/code/reduct" ]] && source $DOTFILES_DIR/music-tools.zsh
