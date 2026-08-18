
source ~/.zsh/git-prompt/zshrc.sh

ZSH_THEME_GIT_PROMPT_PREFIX=" "
ZSH_THEME_GIT_PROMPT_SUFFIX=""
ZSH_THEME_GIT_PROMPT_SEPARATOR=""
ZSH_THEME_GIT_PROMPT_BRANCH=""
ZSH_THEME_GIT_PROMPT_CACHE=true
GIT_PROMPT_EXECUTABLE="python3"

PREFIX_FILE="/tmp/.prompt_prefix"

__prompt () {

  # Static parts (gerber call, git repo check) rebuild only on dir change.
  if [[ $__CURRENT_DIR_CACHE != $PWD ]] then
    __CURRENT_DIR_CACHE=$PWD

    PROMPT="
%{$fg[yellow]%}%n%{$reset_color%} at %{$fg[yellow]%}%m%{$reset_color%} in %{$fg[yellow]%}%~%{$reset_color%}"

    IN_A_REPO_BABY=`git rev-parse --is-inside-work-tree 2>/dev/null`
    [ $IN_A_REPO_BABY ] && PROMPT+=' on%{$fg[yellow]%}`git_super_status`%{$reset_color%}'

    GERBER_WORDS=$(~/src/github.com/fffinkel/gerber/gerber words 2>/dev/null)
    if [[ -n $GERBER_WORDS ]] then
      PROMPT+="
%{$fg[cyan]%}${GERBER_WORDS}%{$reset_color%}"
    fi

    # Expanded at render time via PROMPT_SUBST; rebuilt below every precmd.
    PROMPT+='${__PROMPT_DYNAMIC}'

    PROMPT+="
[%T] %% "

  fi

  # Dynamic parts stay live without a rebuild.
  __PROMPT_DYNAMIC=""

  if [[ -a $PREFIX_FILE ]] then
    __PROMPT_DYNAMIC+="
%{$fg[red]%}$(<$PREFIX_FILE)%{$reset_color%}"
  fi

  if [[ -n $KUBECONFIG ]] then
    __PROMPT_DYNAMIC+="
%{$fg[green]%}KUBECONFIG=$KUBECONFIG%{$reset_color%}"
  fi

  if [[ -n $KNAMESPACE ]] then
    __PROMPT_DYNAMIC+="
%{$fg[green]%}KNAMESPACE=$KNAMESPACE%{$reset_color%}"
  fi

  if [[ -n $WORKSPACE ]] then
    __PROMPT_DYNAMIC+="
%{$fg[green]%}WORKSPACE=$WORKSPACE%{$reset_color%}"
  fi

  if [[ -n $AWS_PROFILE ]] then
    __PROMPT_DYNAMIC+="
%{$fg[green]%}AWS_PROFILE=$AWS_PROFILE%{$reset_color%}"
  fi

}

precmd() { __prompt; }
