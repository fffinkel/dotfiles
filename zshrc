autoload -Uz compinit

# Full compinit (with compaudit security scan) at most once a day; -C trusts
# the existing dump and skips the audit, which costs ~1s per shell otherwise.
if [[ -n ~/.zcompdump(#qN.mh-24) ]]; then
  compinit -C
else
  compinit
fi

autoload -U edit-command-line

bindkey -v
bindkey '^R' history-incremental-search-backward
bindkey '^F' history-incremental-search-forward

zle -N edit-command-line
bindkey -M vicmd v edit-command-line

setopt histignorealldups sharehistory

source ~/.zsh/prompt.zsh
source ~/.zsh/aliases.zsh
source ~/.zsh/styles.zsh
source ~/.zsh/exports.zsh
source ~/.zsh/greeting.zsh
source ~/.zsh/ssh.zsh

WORKRC=$HOME/.zshrc.work
if [ -f $WORKRC ]; then
 source $WORKRC
fi

if [ -z $STY ]; then
  echo
  screen -ls
fi

(~/.zsh/repocheck.zsh &) 2>/dev/null

PATH=~/src/github.com/fffinkel/gerber/bin:$PATH

# Home flox environment (~/.flox, name "default"): tools that must exist in every
# shell regardless of cwd -- direnv, granted/assume, gh. Per-project flox envs are
# layered on top by direnv and take precedence inside a project.
# The guard keeps nested shells (tmux panes, flox subshells) from re-activating.
if command -v flox >/dev/null 2>&1 && [[ ":${FLOX_ENV_DIRS:-}:" != *":$HOME/.flox/run/"* ]]; then
  eval "$(flox activate -d "$HOME")"
fi

# Generate the direnv hook only AFTER the home env is on PATH. `direnv hook zsh`
# hardcodes the absolute path of the binary that generated it; the home env path
# is stable, whereas a worktree's .flox/run/... dies with the worktree.
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

export PATH="$HOME/.local/bin:$PATH"

if [ -f ~/.zsh/work.zsh ]; then
  source ~/.zsh/work.zsh
fi


export USE_FLOX=1

# JDK 25 for Dependency-Track builds (added 2026-07-31; moved to flox 2026-08-07).
# temurin-bin-25 lives in the home flox env; derive JAVA_HOME from wherever java
# resolves so the nix store hash is never hardcoded. Inside the monorepo, direnv
# activates environments/jdk/current afterwards and its JAVA_HOME (17) wins -- same
# precedence as the old homebrew line.
if (( $+commands[java] )); then
  export JAVA_HOME="${commands[java]:A:h:h}"
fi

# Docker/testcontainers via colima (added 2026-07-31)
export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"
export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
