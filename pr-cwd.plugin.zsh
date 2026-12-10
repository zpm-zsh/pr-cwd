#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

if [[ $PMSPEC != *f* ]] {
  fpath+=( "${0:h}/functions" )
}

[ -z "$XDG_CONFIG_HOME" ] && export XDG_CONFIG_HOME="$HOME/.config"

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
  zpm load zpm-zsh/helpers
fi

autoload -Uz pr_cwd_get_bookmark pr_cwd_is_special pr_cwd_get_regular_dir

typeset -g pr_cwd
typeset -g _pr_cwd_key=''

: ${PR_CWD_BOOKMARK_SYMBOL:=}
: ${PR_CWD_LOCK_SYMBOL:=}

function _pr_cwd() {
  local local_cwd='' last_part first_part lock_icon=''

  if [[ ! -w "$PWD" ]]; then
    lock_icon="%{${c[red]}${c[dim]}%}${PR_CWD_LOCK_SYMBOL//\%/%%}%{${c[reset]}%} "
  fi

  last_part="$(pr_cwd_is_special $PWD)"
  if [[ -n "$last_part" ]]; then
    local_cwd="$last_part"
  else
    last_part="$(pr_cwd_get_regular_dir $PWD)"
    first_part="$(pr_cwd_is_special "${PWD:h}")"
    if [[ -n "$first_part" ]]; then
      local_cwd="${first_part}%{${c[red]}${c[bold]}%}/%{${c[reset]}%}${last_part}"
    else
      first_part="$(pr_cwd_get_regular_dir ${PWD:h})"

      local is_root=''
      if [[ "${PWD:h}" == '/'* && "${PWD:h}" != '/'*'/'* && -n "${first_part}" ]]; then
        is_root="%{${c[red]}${c[bold]}%}/%{${c[reset]}%}"
      fi

      local_cwd="${is_root}${first_part}%{${c[red]}${c[bold]}%}/%{${c[reset]}%}${last_part}"
    fi
  fi

  _pr_cwd_key="$PWD|$PR_CWD_BOOKMARK_SYMBOL|$PR_CWD_LOCK_SYMBOL|$(( ${#lock_icon} == 0 ))"
  pr_cwd=" ${lock_icon}%{${c[blue]}${c[bold]}%}${local_cwd}%{${c[reset]}%}"
}

# chpwd always recomputes; precmd recomputes only when the inputs changed.
function _pr_cwd_precmd() {
  local writable=0
  [[ -w "$PWD" ]] && writable=1
  local key="$PWD|$PR_CWD_BOOKMARK_SYMBOL|$PR_CWD_LOCK_SYMBOL|$writable"
  [[ $key == "$_pr_cwd_key" ]] && return 0
  _pr_cwd
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _pr_cwd
add-zsh-hook precmd _pr_cwd_precmd
_pr_cwd
