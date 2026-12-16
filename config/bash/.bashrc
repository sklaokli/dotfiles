# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=20000
HISTFILESIZE=50000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    #alias grep='grep --color=auto'
    #alias fgrep='fgrep --color=auto'
    #alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
#alias ll='ls -l'
#alias la='ls -A'
#alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi


# >>> Codex installer >>>
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) [ -d "$HOME/.local/bin" ] && PATH="$HOME/.local/bin:$PATH" ;;
esac
# <<< Codex installer <<<
export PATH

# Default editor and pager behavior
export EDITOR=vim
export VISUAL=vim
export LESS='-iFRX'
export LESSHISTFILE='-'

# Dynamic tab-completion for ctl subcommands
_ctl_complete() {
    local ctl_bin cmd_dir cur_dir i word entry name
    ctl_bin="$(command -v ctl 2>/dev/null)" || return 0
    cmd_dir="$(dirname -- "$(readlink -f -- "$ctl_bin")")/cmd"
    [[ -d "$cmd_dir" ]] || return 0

    cur_dir="$cmd_dir"
    for (( i = 1; i < COMP_CWORD; i++ )); do
        word="${COMP_WORDS[i]}"
        if (( i == 1 )) && [[ "$word" == "help" ]]; then
            continue
        elif [[ -d "$cur_dir/$word" ]]; then
            cur_dir="$cur_dir/$word"
        elif [[ -f "$cur_dir/$word" ]]; then
            COMPREPLY=()
            return 0
        else
            COMPREPLY=()
            return 0
        fi
    done

    local -a candidates=()
    for entry in "$cur_dir"/*; do
        [[ -e "$entry" ]] || continue
        name="$(basename -- "$entry")"
        [[ "$name" == .* ]] && continue
        if [[ -d "$entry" || ( -f "$entry" && -x "$entry" ) ]]; then
            candidates+=("$name")
        fi
    done
    (( COMP_CWORD == 1 )) && candidates+=("help")

    local IFS=$'\n'
    COMPREPLY=( $(compgen -W "${candidates[*]}" -- "${COMP_WORDS[COMP_CWORD]}") )
}
complete -o default -F _ctl_complete ctl

# Machine-local overrides (untracked)
if [ -f "$HOME/.bashrc.local" ]; then
    . "$HOME/.bashrc.local"
fi

# Startup banner once per terminal session (mute via CTL_NO_BANNER=1 in ~/.bashrc.local)
if [[ $- == *i* && -z "${CTL_NO_BANNER:-}" && -z "${CTL_BANNER_SHOWN:-}" ]] && command -v ctl >/dev/null 2>&1; then
    export CTL_BANNER_SHOWN=1
    ctl sys banner
fi
