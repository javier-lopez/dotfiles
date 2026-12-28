#===============================================================================
#================================= General =====================================
#===============================================================================

#do nothing if not running interactively
[ -z "${PS1}" ] && return

#path, add a dir only if it exists and is not there yet, so nested shells
#don't pile up copies of it
_rc_path_prepend() {
    [ -d "${1}" ] || return 0
    case ":${PATH}:" in *":${1}:"*) ;; *) export PATH="${1}${PATH:+:${PATH}}" ;; esac
}
_rc_path_append() {
    [ -d "${1}" ] || return 0
    case ":${PATH}:" in *":${1}:"*) ;; *) export PATH="${PATH:+${PATH}:}${1}" ;; esac
}

#WSL performance hack START ====================================================
_rc_winpath=""
case ":${PATH}:" in *:/mnt/*)
    _rc_path=""; _rc_ifs="${IFS}"; IFS=":"
    for _rc_d in ${PATH}; do
        case "${_rc_d}" in
            /mnt/*) _rc_winpath="${_rc_winpath:+${_rc_winpath}:}${_rc_d}" ;;
            *)      _rc_path="${_rc_path:+${_rc_path}:}${_rc_d}" ;;
        esac
    done
    IFS="${_rc_ifs}"; unset _rc_d _rc_ifs
    [ -n "${_rc_winpath}" ] && PATH="${_rc_path}"
    unset _rc_path ;;
esac
#===============================================================================

set -o vi #this is sparta!
[ -t 0 ] && stty -ctlecho #don't show ^C when pressing Ctrl+C

#http://www.gnu.org/software/bash/manual/html_node/The-Shopt-Builtin.html
[ "${BASH_VERSINFO}" -ge "4" ] && shopt -s autocd cdspell dirspell
shopt -s checkhash checkwinsize cmdhist expand_aliases histreedit mailwarn
shopt -s hostcomplete histappend histverify

bind "set match-hidden-files off"     #don't match hidden files
bind "set bind-tty-special-chars on"  #punctuations are not word delimiters
bind "set show-all-if-ambiguous on"   #enable single tab completion
bind "set completion-ignore-case on"

if [ -z "${BASH_COMPLETION_VERSINFO-}" ] && ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi

#/etc/terminfo/*
#export TERM="xterm-color"
#export TERM="xterm-256color"

#===============================================================================
#=============================== Environment  ==================================
#===============================================================================

_rc_path_prepend "${HOME}/bin"
_rc_path_prepend "${HOME}/.local/bin"
_rc_path_prepend "${HOME}/.bin"

#gpg
export GPGKEY="6ACFB9D8"
export GPG_TTY="$(tty)"

#random vars
export EDITOR="editor"
export CSCOPE_EDITOR="$EDITOR"
[ -d /mnt/wslg ] || export BROWSER="x-www-browser"
#export LC_ALL=C

#fix java ugliness
export _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true -Dswing.defaultlaf=com.sun.java.swing.plaf.gtk.GTKLookAndFeel -Dswing.crossplatformlaf=com.sun.java.swing.plaf.gtk.GTKLookAndFeel"

# ruby dev
#[ -f "${HOME}/.rvm/bin" ] && export PATH="${PATH}:${HOME}/.rvm/bin"
#[ -f "$HOME/.rvm/scripts/rvm" ] && source "$HOME/.rvm/scripts/rvm" # Load RVM into a shell session *as a function*

# node
export NVM_DIR="$HOME/.nvm" #hack to improve nvm load time
if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh" --no-use
    _nvm_want="$(cat "${NVM_DIR}/alias/default" 2>/dev/null)"
    _nvm_hops=0
    while [ -n "${_nvm_want}" ] && [ ! -d "${NVM_DIR}/versions/node/${_nvm_want}" ] && [ "${_nvm_hops}" -lt 4 ]; do
        _nvm_want="$(cat "${NVM_DIR}/alias/${_nvm_want}" 2>/dev/null)"
        _nvm_hops=$(( _nvm_hops + 1 ))
    done
    if [ -d "${NVM_DIR}/versions/node/${_nvm_want}/bin" ]; then
        _rc_path_prepend "${NVM_DIR}/versions/node/${_nvm_want}/bin"
    else #the alias did not lead anywhere: pay the half second rather than
         #leave a shell with no node in it
        nvm use --silent default >/dev/null 2>&1
    fi
    unset _nvm_want _nvm_hops
fi
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

#ubuntu dev
export DEBEMAIL="javier-lopez@ubuntu.com"
export DEBFULLNAME="Javier López"
export QUILT_PATCHES="debian/patches"
export QUILT_PUSH_ARGS="--color=auto"
export QUILT_DIFF_ARGS="--no-timestamps --no-index -p ab --color=auto"
export QUILT_REFRESH_ARGS="--no-timestamps --no-index -p ab"
export QUILT_DIFF_OPTS='-p'

if command -v "ccache" >/dev/null 2>&1; then
    _rc_path_append "/usr/lib/ccache"
    export CCACHE_DIR="${HOME}/.ccache"
    export CCACHE_SIZE="2G"
fi

# claude, feeds the official GitHub MCP server (plugin:github:github)
export GITHUB_PERSONAL_ACCESS_TOKEN="$(gh auth token)"

#===============================================================================
#================================= Plugins =====================================
#===============================================================================

if [ -f ~/.shundle/bundle/shundle/shundle ]; then
    .  ~/.shundle/bundle/shundle/shundle
    Bundle='javier-lopez/shundle'
        #SHUNDLE_ENV_VERBOSE="0"
        #SHUNDLE_ENV_DEBUG="0"
        SHUNDLE_ENV_COLOR="1"
    Bundle="gh:javier-lopez/shundle-plugins/eternalize"
        PostInstall='wget -qO- \
            https://github.com/junegunn/fzf/releases/download/v0.74.4/fzf-0.74.4-linux_amd64.tar.gz | \
            tar xz -C ~/.local/bin fzf && chmod +x ~/.local/bin/fzf'
        ETERNALIZE_PATH="${HOME}/.eternalize-data"
        ETERNALIZE_IGNORE="cd,cd *,ls,ls *,pwd,exit,clear,history,history *"
        ETERNALIZE_BIND='"\C-r"' #control-r gets overrided for history search
    Bundle="javier-lopez/shundle-plugins/aliazator.git"
        #ALIAZATOR_PLUGINS="none"
        #ALIAZATOR_PLUGINS="minimal"
        ALIAZATOR_PLUGINS="installed"
        ALIAZATOR_OVERRIDE="cd gs size install play"
        #ALIAZATOR_PLUGINS="all"
        #ALIAZATOR_PLUGINS="custom:minimal,git,apt-get,vagrant,vim"
    Bundle="github:javier-lopez/shundle-plugins/colorize"
        COLORIZE_THEME="default-dark"
        COLORIZE_PS="yujie"
        COLORIZE_UTILS="sky"
        COLORIZE_GITPROMPT="branch" #'dirty' marks changes, at one git per prompt
        #COLORIZE_ELAPSED_MIN="60"  #how many seconds a command must take to be timed
    Bundle="gh:javier-lopez/shundle-plugins/autocd"
        #AUTOCD_FILE="/tmp/autocd.59YlpZ50"
    Bundle="gh:javier-lopez/shundle-plugins/runner"
        #RUNNER_NAME="r"
        #RUNNER_FILES="scripts/run.sh run.sh justfile Makefile package.json"
    #Bundle='javier-lopez/shundle-plugins/todo-rememberator'
        #REMEMBERATOR_EVERY="5"

    Bundle="gh:javier-lopez/learn"  #repository of commands
        PostInstall='sh/tools/wcd --update && sh/tools/wcd --cron'
        #only where they make sense: skipped, not failed, on any other machine
        PostInstall='[ ! -d /mnt/wslg ] || ! command -v rscode >/dev/null || sh/tools/rscode-restore --cron'
        PostInstall='[ ! -f ~/.config/recargas-telcel/config ] || sh/tools/recargas-telcel --cron'
                    #wcd --no-cron #after rm ~/.shundle/bundle/learn

        #SHUNDLE_BIN="${HOME}/.bin" #where Expose links their commands
        Expose="sh/tools"
        Expose="perl: diff-so-fancy gcal keepn rmdup sentry"
        Expose="python/tools: mailgun simple-*"
        #export WCD_LS_MAX="80"

        command -v fuck >/dev/null 2>&1 && eval "$(fuck --hook bash)"
    Bundle="gh:javier-lopez/cmdfound" #runs what isn't installed, fuck hands it the missing commands
        Expose="cmdfound"
else
    alias shundle-install='git clone --depth=1 \
    https://github.com/javier-lopez/shundle ~/.shundle/bundle/shundle && \
    . ~/.bashrc && ~/.shundle/bundle/shundle/bin/shundle install   && \
    bash'
fi

#wsl performance hack END ======================================================
[ -n "${_rc_winpath}" ] && PATH="${PATH}:${_rc_winpath}"
unset _rc_winpath
export PATH
_rc_path_append "/mnt/c/Program Files/MPV Player" #mpv.exe, for aliazator's play
unset -f _rc_path_prepend _rc_path_append
#===============================================================================

[ -f ~/.credentials ] && . ~/.credentials
