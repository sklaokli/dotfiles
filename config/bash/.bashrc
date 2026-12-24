# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# Disable legacy XON/XOFF flow control so Ctrl+S works cleanly as tmux prefix
[[ -t 0 ]] && stty -ixon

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

# One-line pure-Bash Catppuccin Mocha Nerd Font prompt (ASCII fallback)
PROMPT_DIRTRIM=2
export VIRTUAL_ENV_DISABLE_PROMPT=1

__prompt_color=0
case "$TERM" in
    xterm-color|*-256color|xterm-ghostty|tmux*|screen*|alacritty|foot*|kitty*)
        __prompt_color=1
        ;;
esac

if (( __prompt_color )); then
    __p_ico_dir=$'\xee\x97\xbf'     #  (U+E5FF)
    __p_ico_git=$'\xee\x9c\xa5'     #  (U+E725)
    __p_ico_dur=$'\xf3\xb0\x94\x9f' # 󰔟 (U+F051F)
    __p_ico_job=$'\xef\x80\x93'     #  (U+F013)
    __p_ico_py=$'\xee\x9c\xbc'      #  (U+E73C)
    __p_ico_ssh=$'\xee\xac\xba'     #  (U+EB3A)
    __p_ico_chr=$'\xef\x92\x87'     #  (U+F487)

    # Catppuccin Mocha foreground colors (SOH/STX-delimited for PS1 vars)
    __p_c_reset=$'\001\e[0m\002'
    __p_c_subtext=$'\001\e[38;2;166;173;200m\002'
    __p_c_red=$'\001\e[1;38;2;243;139;168m\002'
    __p_c_peach=$'\001\e[38;2;250;179;135m\002'
    __p_c_teal=$'\001\e[38;2;148;226;213m\002'
    __p_c_mauve=$'\001\e[38;2;203;166;247m\002'
    __p_c_sky=$'\001\e[38;2;137;220;235m\002'
    __p_c_yellow=$'\001\e[38;2;249;226;175m\002'
    __p_c_green=$'\001\e[1;38;2;166;227;161m\002'
fi

__prompt_command() {
    local exit_code=$?
    local cmd_ran=0

    # Command duration (only when a command actually ran via PS0 and took >= 3s)
    __p_dur=''
    if [[ -n "${__prompt_cmd_start:-}" ]]; then
        cmd_ran=1
        local elapsed=$(( EPOCHSECONDS - __prompt_cmd_start ))
        unset __prompt_cmd_start
        if (( elapsed >= 3 )); then
            local dur
            if (( elapsed >= 3600 )); then
                printf -v dur '%dh%02dm%02ds' \
                    $(( elapsed / 3600 )) $(( (elapsed % 3600) / 60 )) $(( elapsed % 60 ))
            elif (( elapsed >= 60 )); then
                printf -v dur '%dm%02ds' $(( elapsed / 60 )) $(( elapsed % 60 ))
            else
                dur="${elapsed}s"
            fi
            if (( __prompt_color )); then
                __p_dur=" ${__p_c_yellow}${__p_ico_dur} ${dur}${__p_c_reset}"
            else
                __p_dur=" ${dur}"
            fi
        fi
    fi

    # Context prefix: chroot, root, or SSH (local user@host omitted; tmux shows host)
    __p_ctx=''
    if [[ -n "${debian_chroot:-}" ]]; then
        if (( __prompt_color )); then
            __p_ctx+="${__p_c_subtext}${__p_ico_chr} ${debian_chroot}${__p_c_reset} "
        else
            __p_ctx+="(${debian_chroot}) "
        fi
    fi
    if (( EUID == 0 )); then
        if (( __prompt_color )); then
            __p_ctx+="${__p_c_red}# ${USER}@${HOSTNAME%%.*}${__p_c_reset} "
        else
            __p_ctx+="${USER}@${HOSTNAME%%.*} "
        fi
    elif [[ -n "${SSH_CONNECTION:-}${SSH_TTY:-}" ]]; then
        if (( __prompt_color )); then
            __p_ctx+="${__p_c_peach}${__p_ico_ssh} ${USER}@${HOSTNAME%%.*}${__p_c_reset} "
        else
            __p_ctx+="${USER}@${HOSTNAME%%.*} "
        fi
    fi

    # Python virtualenv (only when active)
    __p_venv=''
    if [[ -n "${VIRTUAL_ENV:-}" ]]; then
        if (( __prompt_color )); then
            __p_venv="${__p_c_teal}${__p_ico_py} ${VIRTUAL_ENV##*/}${__p_c_reset} "
        else
            __p_venv="(${VIRTUAL_ENV##*/}) "
        fi
    fi

    # Git branch & status (zero forks outside git repos; single git call inside)
    __p_git=''
    local _gd=$PWD _in_git=0
    while [[ -n "$_gd" ]]; do
        if [[ -e "$_gd/.git" ]]; then
            _in_git=1
            break
        fi
        _gd=${_gd%/*}
    done
    [[ -e "/.git" ]] && _in_git=1

    if (( _in_git )); then
        local _gline _goid='' _gbranch='' _gup='' _gunst='' _gstag='' _gstsh='' _guntr=''
        while IFS= read -r _gline; do
            case "$_gline" in
                '# branch.oid '*)
                    _goid=${_gline:13:7}
                    ;;
                '# branch.head '*)
                    _gbranch=${_gline:14}
                    [[ "$_gbranch" == "(detached)" ]] && _gbranch="(${_goid})"
                    ;;
                '# branch.ab '*)
                    local _ab=${_gline:12}
                    local _ahead=${_ab%% *}
                    local _behind=${_ab##* }
                    _ahead=${_ahead#+}
                    _behind=${_behind#-}
                    if (( _ahead > 0 && _behind > 0 )); then
                        _gup='<>'
                    elif (( _ahead > 0 )); then
                        _gup='>'
                    elif (( _behind > 0 )); then
                        _gup='<'
                    else
                        _gup='='
                    fi
                    ;;
                '# stash '*)
                    (( ${_gline:8} > 0 )) && _gstsh='$'
                    ;;
                '1 '*|'2 '*)
                    [[ "${_gline:2:1}" != '.' ]] && _gstag='+'
                    [[ "${_gline:3:1}" != '.' ]] && _gunst='*'
                    ;;
                'u '*)
                    _gstag='+'
                    _gunst='*'
                    ;;
                '? '*)
                    _guntr='%'
                    ;;
            esac
        done < <(git --no-optional-locks status --porcelain=v2 --branch --show-stash 2>/dev/null)

        if [[ -n "$_gbranch" ]]; then
            local _gflags="${_gunst}${_gstag}${_gstsh}${_guntr}${_gup}"
            local git_info="${_gbranch}${_gflags:+ ${_gflags}}"
            if (( __prompt_color )); then
                __p_git=" ${__p_c_mauve}${__p_ico_git} ${git_info}${__p_c_reset}"
            else
                __p_git=" (${git_info})"
            fi
        fi
    fi

    # Background / suspended jobs (only when > 0)
    __p_jobs=''
    local jobs_out
    jobs_out=$(jobs -p)
    if [[ -n "$jobs_out" ]]; then
        local -a job_pids=()
        readarray -t job_pids <<< "$jobs_out"
        if (( __prompt_color )); then
            __p_jobs=" ${__p_c_sky}${__p_ico_job} ${#job_pids[@]}${__p_c_reset}"
        else
            __p_jobs=" [${#job_pids[@]}j]"
        fi
    fi

    # Status dot color reflects exit status (green on 0/empty Enter, red on error)
    if (( cmd_ran && exit_code != 0 )); then
        if (( __prompt_color )); then
            __p_err=''
            __p_dot_color="${__p_c_red}"
        else
            __p_err=" [${exit_code}]"
        fi
    else
        __p_err=''
        if (( __prompt_color )); then
            __p_dot_color="${__p_c_green}"
        fi
    fi

    # Preserve exit status for downstream hooks (e.g., Ghostty shell integration)
    return "$exit_code"
}

# Record command start time before execution (zero forks, skipped on empty Enter)
__prompt_ps0_raw='${PS0:$((__prompt_cmd_start=EPOCHSECONDS,0)):0}'
PS0="${PS0//"${__prompt_ps0_raw}"/}"
PS0="${PS0%$'\n'}"
PS0="${PS0:-}${__prompt_ps0_raw}"
unset __prompt_ps0_raw

# Register __prompt_command without clobbering existing hooks
__prompt_hook_registered=0
for __hook in "${PROMPT_COMMAND[@]}"; do
    if [[ "$__hook" =~ (^|[;[:space:]])__prompt_command($|[;[:space:]]) ]]; then
        __prompt_hook_registered=1
        break
    fi
done
unset __hook

if (( ! __prompt_hook_registered )); then
    if [[ -z "${PROMPT_COMMAND[*]:-}" ]]; then
        if (( BASH_VERSINFO[0] > 5 || (BASH_VERSINFO[0] == 5 && BASH_VERSINFO[1] >= 1) )); then
            PROMPT_COMMAND=(__prompt_command)
        else
            PROMPT_COMMAND="__prompt_command"
        fi
    elif [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a "* ]]; then
        PROMPT_COMMAND+=(__prompt_command)
    else
        PROMPT_COMMAND="${PROMPT_COMMAND%;}; __prompt_command"
    fi
fi
unset __prompt_hook_registered

# Static PS1 so terminal shell integration (e.g., Ghostty OSC 133) stays intact
if (( __prompt_color )); then
    PS1='${__p_dot_color}●\[\e[0m\] ${__p_ctx}${__p_venv}\[\e[1;38;2;137;180;250m\]'"${__p_ico_dir} "'\w\[\e[0m\]${__p_git}${__p_jobs}${__p_dur} \[\e[38;2;166;173;200m\]\$\[\e[0m\] '
else
    PS1='${__p_ctx}${__p_venv}\w${__p_git}${__p_jobs}${__p_dur}${__p_err} \$ '
fi

# Set window title on xterm/rxvt when Ghostty's own title feature isn't active
if [[ "${GHOSTTY_SHELL_FEATURES:-}" != *title* ]]; then
    case "$TERM" in
        xterm*|rxvt*)
            PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
            ;;
    esac
fi

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    if [ -z "${LS_COLORS:-}" ]; then
        test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    fi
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
if command -v nvim >/dev/null 2>&1; then
    export EDITOR=nvim
    export VISUAL=nvim
else
    export EDITOR=vim
    export VISUAL=vim
fi
export LESS='-iFRX'
export LESSHISTFILE='-'

# Readline ergonomics: case-insensitive single-Tab completion & Up/Down prefix history search
if [[ -t 0 ]]; then
    bind 'set completion-ignore-case on'
    bind 'set show-all-if-ambiguous on'
    bind '"\e[A": history-search-backward'
    bind '"\e[B": history-search-forward'
fi

# fzf keybindings (Ctrl-R history, Ctrl-T files, Alt-C cd) and completion
if command -v fzf >/dev/null 2>&1; then
    export FZF_DEFAULT_OPTS="--reverse --prompt='❯ ' --color=bg+:#313244,bg:-1,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#89b4fa,hl+:#f38ba8,border:#89b4fa"
    if command -v fdfind >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND='fdfind --type d --hidden --follow --exclude .git'
    elif command -v fd >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    fi
    __fzf_bin=$(type -P fzf)
    __fzf_cache="${XDG_CACHE_HOME:-$HOME/.cache}/fzf-bash.sh"
    if [[ -r "$__fzf_cache" && ! "$__fzf_bin" -nt "$__fzf_cache" ]]; then
        . "$__fzf_cache"
    elif mkdir -p "${__fzf_cache%/*}" 2>/dev/null && fzf --bash > "${__fzf_cache}.tmp" 2>/dev/null; then
        mv -f "${__fzf_cache}.tmp" "$__fzf_cache" 2>/dev/null
        . "$__fzf_cache"
    else
        rm -f "${__fzf_cache}.tmp" 2>/dev/null
        if [ -f /usr/share/doc/fzf/examples/key-bindings.bash ]; then
            . /usr/share/doc/fzf/examples/key-bindings.bash
        fi
    fi
    unset __fzf_bin __fzf_cache
fi

# Machine-local overrides (untracked)
if [ -f "$HOME/.bashrc.local" ]; then
    . "$HOME/.bashrc.local"
fi
