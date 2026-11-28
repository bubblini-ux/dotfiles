# ~/.bashrc: Termux environment configuration
alias ubu-th-st='proot-distro login ubuntu --termux-home --shared-tmp'
alias ubu-st='proot-distro login ubuntu --shared-tmp'
alias ubu='proot-distro login ubuntu'
alias deb='proot-distro login debian'
alias arc-th-st='proot-distro login archlinuxarm --termux-home --shared-tmp'
alias alp-th-st='proot-distro login alpine --termux-home --shared-tmp'
alias deb-th-st='proot-distro login debian --termux-home --shared-tmp'
alias arc-st='proot-distro login archlinuxarm --shared-tmp'
alias alp-st='proot-distro login alpine --shared-tmp'
alias deb-st='proot-distro login debian --shared-tmp'
alias arc='proot-distro login archlinuxarm'
alias alp='proot-distro run alpine'
alias fed='proot-distro login fedora'
alias kal='proot-distro login kali'
alias opc='opencode'
alias suse='proot-distro login opensuse'
alias nix='proot-distro login nix'
alias void='proot-distro login void-musl'

# Termux package management (pkg)
alias update='pkg update && pkg upgrade -y'
alias install='pkg install -y'
alias search='pkg search'
alias remove='pkg uninstall -y'

# --- System Hardening & Defensive Shell Settings ---
umask 077
ulimit -c 0 2>/dev/null
set -o noclobber

# History hardening
export HISTCONTROL=ignoreboth:erasedups
export HISTSIZE=5000
export HISTFILESIZE=5000
export HISTTIMEFORMAT="%F %T "
export HISTIGNORE="clear:exit:history:*secret*:*token*:*password*:*key*:*passwd*"
shopt -s histappend 2>/dev/null

# Runtime hardening
unset LD_PRELOAD 2>/dev/null
export PYTHONDONTWRITEBYTECODE=1
export PIP_DISABLE_PIP_VERSION_CHECK=1

export PATH="/data/data/com.termux/files/home/.local/bin:/data/data/com.termux/files/home/bin:/data/data/com.termux/files/usr/bin:$PATH"
[ -f "$HOME/.secrets" ] && . "$HOME/.secrets"

PS1='\[\033[01;32m\][termux]\[\033[00m\] \u@\h:\[\033[01;34m\]\w\[\033[00m\]\$ '

[ -f "$HOME/DEV/PROJECTS/dotfiles/shared/ls-colors.sh" ] && . "$HOME/DEV/PROJECTS/dotfiles/shared/ls-colors.sh"

if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first --color=auto'
    alias ll='eza -la --icons --git --group-directories-first --color=auto --color-scale=all --time-style=relative'
    alias la='eza -a --icons --group-directories-first --color=auto'
    alias l='eza -F --icons --group-directories-first --color=auto'
    alias lt='eza --tree --level=2 --icons --group-directories-first --color=auto'
else
    alias ls='ls --color=auto'
    alias ll='ls -laF --color=auto'
    alias la='ls -A --color=auto'
    alias l='ls -CF --color=auto'
fi
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias config='git --git-dir=$HOME/.lst/ --work-tree=$HOME'
