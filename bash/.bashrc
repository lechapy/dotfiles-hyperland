#
# ~/.bashrc  (versionado en ~/Informatica/dotfiles-hyperland/bash)
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# ---------------------------------------------------------------- entorno ---
export EDITOR=nvim
export VISUAL=nvim
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/go/bin:$PATH"
command -v bat >/dev/null && export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT="-c"

# --------------------------------------------------------------- historial ---
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize cdspell autocd globstar
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# ---------------------------------------------------------- autocompletado ---
[[ -r /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion

# ------------------------------------------------------------------- alias ---
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias ..='cd ..'
alias ...='cd ../..'

if command -v eza >/dev/null; then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -lah --icons=auto --group-directories-first --git'
    alias lt='eza --tree --level=2 --icons=auto'
else
    alias ls='ls --color=auto'
    alias ll='ls -lah --color=auto'
fi
command -v bat     >/dev/null && alias cat='bat --paging=never --style=plain'
command -v nvim    >/dev/null && alias v='nvim'
command -v lazygit >/dev/null && alias lg='lazygit'
command -v trash-put >/dev/null && alias del='trash-put'   # borrar a la papelera

# Mantenimiento
alias update='yay -Syu'                                         # todo (repos + AUR)
alias cleanup='sudo pacman -Rns $(pacman -Qdtq) 2>/dev/null; sudo paccache -rk2; yay -Sc --noconfirm'
alias ports='ss -tulnp'
alias myip='curl -s https://ifconfig.me; echo'

# ----------------------------------------------------------------- prompt ---
# Respaldo si starship no está instalado
__git_branch() { local b; b=$(git symbolic-ref --short HEAD 2>/dev/null) && printf ' (%s)' "$b"; }
PS1='\[\e[1;32m\]\u@\h\[\e[0m\] \[\e[1;34m\]\w\[\e[0;33m\]$(__git_branch)\[\e[0m\]\$ '

# ------------------------------------------------- herramientas (si existen) ---
command -v starship >/dev/null && eval "$(starship init bash)"
command -v zoxide   >/dev/null && eval "$(zoxide init bash)"      # z <carpeta>, zi (interactivo)
command -v fzf      >/dev/null && eval "$(fzf --bash)"            # Ctrl+R historial, Ctrl+T archivos, Alt+C carpetas
command -v direnv   >/dev/null && eval "$(direnv hook bash)"      # .envrc por proyecto
command -v mise     >/dev/null && eval "$(mise activate bash)"    # versiones de node/python/etc. por proyecto

command -v fd >/dev/null && {
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
}
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border=rounded --info=inline'

# fastfetch con la imagen del fondo al abrir kitty (no en subshells)
if [[ $TERM == xterm-kitty && -z ${FASTFETCH_SHOWN:-} ]] && command -v fastfetch >/dev/null; then
    export FASTFETCH_SHOWN=1
    fastfetch
fi

# Yazi: `y` abre el gestor de archivos y al salir te deja en la carpeta donde estabas
y() {
    local tmp cwd
    tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    yazi "$@" --cwd-file="$tmp"
    cwd="$(command cat -- "$tmp")"
    [[ -n "$cwd" && "$cwd" != "$PWD" ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}
