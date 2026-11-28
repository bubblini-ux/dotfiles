export PATH="$HOME/go/bin:$PATH"
# ==============================================================================
# ~/.zshrc — SLEEK FUTURISTIC TERMUX ZSH CONFIGURATION
# Managed via ~/DEV/PROJECTS/dotfiles/termux/.zshrc
# ==============================================================================

# --- Environment & TrueColor ---
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less -RF"
[ "$TERM" != "dumb" ] && export COLORTERM="truecolor"

# Deduplicated PATH
typeset -U path PATH
path=(
    "$HOME/.local/bin"
    "$HOME/bin"
    "$HOME/.cargo/bin"
    "$PREFIX/bin"
    $path
)
export PATH

# --- System Hardening & Defensive Shell Settings ---
umask 077
ulimit -c 0 2>/dev/null
setopt NO_CLOBBER

# Preserve Termux libtermux-exec preload for #!/usr/bin/env shebangs, strip anything else
if [ -n "${LD_PRELOAD:-}" ]; then
    case "$LD_PRELOAD" in
        /data/data/com.termux/files/usr/lib/libtermux-exec*) ;;
        *) unset LD_PRELOAD 2>/dev/null ;;
    esac
fi

# Scrub dead ephemeral codex termux-http-proxy vars (e.g. inherited from a tmux server started inside codex)
_codex_proxy="${HTTPS_PROXY:-${HTTP_PROXY:-${https_proxy:-${http_proxy:-${all_proxy:-}}}}}"
case "$_codex_proxy" in
    http://codex:*@127.0.0.1:*)
        _codex_port="${${_codex_proxy##*:}%%/*}"
        if zmodload -F zsh/net/tcp b:ztcp 2>/dev/null; then
            if ztcp 127.0.0.1 "$_codex_port" 2>/dev/null; then
                ztcp -c "$REPLY" 2>/dev/null
            else
                unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy
            fi
        else
            unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy
        fi
        ;;
esac
unset _codex_proxy _codex_port

export PYTHONDONTWRITEBYTECODE=1
export PIP_DISABLE_PIP_VERSION_CHECK=1

# Load personal secrets vault if present
[ -f "$HOME/.secrets" ] && source "$HOME/.secrets"

# --- Zsh History (Hardened & Secret-Filtered) ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt EXTENDED_HISTORY

zshaddhistory() {
    local line="${1%%$'\n'}"
    case "$line" in
        clear|exit|history) return 1 ;;
        *secret*|*token*|*password*|*passwd*|*api_key*|*API_KEY*) return 1 ;;
    esac
    return 0
}

# --- Zsh Ergonomics ---
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt EXTENDED_GLOB
setopt NO_BEEP
setopt PROMPT_SUBST

# --- Cyber OLED LS_COLORS & EZA_COLORS ---
[ -f "$HOME/DEV/PROJECTS/dotfiles/shared/ls-colors.sh" ] && source "$HOME/DEV/PROJECTS/dotfiles/shared/ls-colors.sh"

# --- Completions (Fast Cached compinit + Interactive Menu) ---
if [ -d "$PREFIX/share/zsh/site-functions" ]; then
    fpath=("$PREFIX/share/zsh/site-functions" $fpath)
fi
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
    compinit
else
    compinit -C
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
if [ -n "${LS_COLORS:-}" ]; then
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
else
    zstyle ':completion:*' list-colors 'di=1;36:ln=1;35:so=1;32:pi=33:ex=1;32:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'
fi
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#ffd166}── %d ──%f'
zstyle ':completion:*:warnings' format '%F{#ff3366}✖ no matches: %d%f'
zstyle ':completion:*' squeeze-slashes true

# --- Keybindings ---
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search      # Up arrow
bindkey '^[[B' down-line-or-beginning-search    # Down arrow
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line                # Home
bindkey '^[[F' end-of-line                      # End
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char                     # Delete
bindkey '^[[1;5C' forward-word                  # Ctrl+Right
bindkey '^[[1;5D' backward-word                 # Ctrl+Left

# --- Termux command-not-found ---
if [ -x "$PREFIX/libexec/termux/command-not-found" ]; then
    command_not_found_handler() {
        "$PREFIX/libexec/termux/command-not-found" "$1"
    }
fi

# --- Cached init helper: eval "$(tool init)" once, re-generate only when the binary changes ---
_zcache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-init"
[ -d "$_zcache_dir" ] || mkdir -p "$_zcache_dir"
_cached_init() {  # usage: _cached_init <name> <cmd...>
    local name="$1"; shift
    local bin; bin="$(command -v "$1")" || return 0
    local f="$_zcache_dir/$name.zsh"
    if [[ ! -s "$f" || "$bin" -nt "$f" ]]; then
        "$@" >| "$f" 2>/dev/null || { rm -f "$f"; return 0; }
    fi
    source "$f"
}

# --- FZF Sleek Cyber OLED Theme & Keybindings ---
export FZF_DEFAULT_OPTS="\
--height=45% --layout=reverse --border=rounded --margin=1 --padding=1 \
--prompt='❯ ' --pointer='▸' --marker='◆' \
--color=bg+:#101c2a,bg:#07090d,spinner:#00e5ff,hl:#ffd166 \
--color=fg:#c5d4e3,header:#00e5ff,info:#00f5a0,pointer:#00e5ff \
--color=marker:#ff3366,fg+:#f5faff,prompt:#00f5a0,hl+:#ffd166 \
--color=border:#223042"

if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
_cached_init fzf fzf --zsh

# --- Zoxide Smart Directory Jump ---
_cached_init zoxide zoxide init zsh

# --- Modern CLI Aliases (eza / bat / rg) ---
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

if command -v bat >/dev/null 2>&1; then
    export BAT_THEME="ansi"
    alias cat='bat --style=plain --paging=never'
    alias catp='bat --style=numbers,changes'
    alias catraw='/data/data/com.termux/files/usr/bin/cat'
fi

alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias c='clear'

# --- Proot-Distro Aliases ---
alias d='proot-distro login debian'
alias u='proot-distro login ubuntu'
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

# --- Termux Package Management ---
alias update='pkg update && pkg upgrade -y'
alias install='pkg install -y'
alias search='pkg search'
alias remove='pkg uninstall -y'

# --- SSH & Reverse Tunnel Aliases ---
alias ssh196='ssh -p 8022 192.168.0.196'
alias rtunnel='ssh -fN -o BatchMode=yes -o ConnectTimeout=10 -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -R 127.0.0.1:2222:127.0.0.1:8022 -p 8022 192.168.0.196'
alias rtunnel-status="pgrep -af '^ssh -fN.*192\.168\.0\.196' || echo 'No active reverse tunnel'"
alias rtunnel-stop="pkill -f '^ssh -fN.*192\.168\.0\.196' && echo 'Reverse tunnel stopped' || echo 'No active reverse tunnel'"

# --- Utility Commands ---
extract() {
    emulate -L zsh
    if (( $# != 1 )); then
        print -u2 'Usage: extract <archive>'
        return 2
    fi

    local archive="${1:a}"
    if [[ ! -f "$archive" ]]; then
        print -ru2 -- "extract: file not found: $1"
        return 1
    fi

    case "${archive:l}" in
        *.tar|*.tar.gz|*.tgz|*.tar.bz2|*.tbz2|*.tbz|*.tar.xz|*.txz|*.tar.zst|*.tzst)
            command tar -xf "$archive" ;;
        *.zip) command unzip "$archive" ;;
        *.7z|*.rar) command 7z x "$archive" ;;
        *.gz) command gzip -dk -- "$archive" ;;
        *.bz2) command bzip2 -dk -- "$archive" ;;
        *.xz) command xz -dk -- "$archive" ;;
        *.zst) command zstd -dk -- "$archive" ;;
        *)
            print -ru2 -- "extract: unsupported archive format: $1"
            return 1 ;;
    esac
}

motd() {
    [ -x "$HOME/.termux/motd.sh" ] && "$HOME/.termux/motd.sh"
}

sysinfo() {
    command -v fastfetch >/dev/null 2>&1 && fastfetch || motd
}

theme() {
    local themes_dir="$HOME/.termux/themes"
    if [ -z "$1" ]; then
        local cur="$(cat "$HOME/.termux/.current_theme" 2>/dev/null || echo unknown)"
        printf '\033[1;38;2;0;229;255m◈ Active theme:\033[0m \033[1;38;2;255;209;102m%s\033[0m\n' "$cur"
        printf '\033[38;2;92;114;138mAvailable themes:\033[0m\n'
        for f in "$themes_dir"/*.properties(N); do
            local name="${f:t:r}"
            if [ "$name" = "$cur" ]; then
                printf '  \033[1;38;2;0;245;160m▸ %s (active)\033[0m\n' "$name"
            else
                printf '    %s\n' "$name"
            fi
        done
        printf '\nUsage: theme <name>\n'
        return 0
    fi

    local target="$themes_dir/$1.properties"
    if [ ! -f "$target" ]; then
        printf '\033[1;38;2;255;51;102m✖ Theme not found: %s\033[0m\n' "$1"
        return 1
    fi
    cp "$target" "$HOME/.termux/colors.properties"
    printf '%s\n' "$1" > "$HOME/.termux/.current_theme"
    command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings
    printf '\033[1;38;2;0;245;160m✔ Switched palette -> %s\033[0m\n' "$1"
}

reload() {
    source "$HOME/.zshrc"
    command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings
    printf '\033[1;38;2;0;245;160m✔ Reloaded shell & Termux settings.\033[0m\n'
}

# --- Zsh Autosuggestions ---
if [ -f "$HOME/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#4a5b70'
    ZSH_AUTOSUGGEST_STRATEGY=(history)   # 'completion' strategy spawns a zpty per keystroke = CPU burn
    ZSH_AUTOSUGGEST_MANUAL_REBIND=1      # skip widget re-binding on every prompt
    ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30
    source "$HOME/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# --- Zsh Syntax Highlighting (Cyber OLED Palette) ---
if [ -f "$HOME/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
    typeset -A ZSH_HIGHLIGHT_STYLES
    ZSH_HIGHLIGHT_STYLES[default]='fg=#e2ecf5'
    ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff3366,bold'
    ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#b366ff,bold'
    ZSH_HIGHLIGHT_STYLES[alias]='fg=#00f5a0,bold'
    ZSH_HIGHLIGHT_STYLES[builtin]='fg=#00f5a0,bold'
    ZSH_HIGHLIGHT_STYLES[function]='fg=#00f5a0,bold'
    ZSH_HIGHLIGHT_STYLES[command]='fg=#00f5a0,bold'
    ZSH_HIGHLIGHT_STYLES[precommand]='fg=#00e5ff,underline'
    ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#ffd166'
    ZSH_HIGHLIGHT_STYLES[path]='fg=#00e5ff,underline'
    ZSH_HIGHLIGHT_STYLES[globbing]='fg=#b366ff,bold'
    ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ffd166'
    ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ffd166'
    ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#ffd166'
    ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#66eaff'
    ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#66eaff'
    ZSH_HIGHLIGHT_STYLES[comment]='fg=#4a5b70'
    source "$HOME/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# --- Starship Prompt ---
[ "$TERM" != "dumb" ] && _cached_init starship starship init zsh



# bottom (Rust TUI monitor): native btm if installed (pkg install bottom), else bridge to Debian
if ! command -v btm >/dev/null 2>&1; then
    alias btm='proot-distro login debian -- btm'
fi
alias top='btm'
alias btop='btm --basic'
alias htop-mini='HTOPRC=$HOME/.config/htop/htoprc.mini htop'

# dotfiles repo: run git from anywhere (dot status, dot add -A, dot commit)
alias dot='git -C ~/DEV/PROJECTS/dotfiles'
alias config='git --git-dir=$HOME/.lst/ --work-tree=$HOME'
