
# Colors ($fg[...]) and prompt-time expansion of ${__PROMPT_DYNAMIC}.
autoload -U colors
colors
setopt PROMPT_SUBST

PREFIX_FILE="/tmp/.prompt_prefix"

__prompt () {

  # Static parts (gerber call) rebuild only on dir change.
  if [[ $__CURRENT_DIR_CACHE != $PWD ]] then
    __CURRENT_DIR_CACHE=$PWD

    PROMPT="
%{$fg[yellow]%}%n%{$reset_color%} at %{$fg[yellow]%}%m%{$reset_color%} in %{$fg[yellow]%}%~%{$reset_color%}"

    # Expanded at render time via PROMPT_SUBST; rebuilt below every precmd.
    PROMPT+='${__PROMPT_DYNAMIC}'

    GERBER_WORDS=$(~/src/github.com/fffinkel/gerber/gerber words 2>/dev/null)
    if [[ -n $GERBER_WORDS ]] then
      PROMPT+="

%{$fg[cyan]%}${GERBER_WORDS}%{$reset_color%}
"
    fi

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
