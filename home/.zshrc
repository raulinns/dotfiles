# Show system information once in the top-level interactive terminal.
# Shells opened inside tmux should stay clean.
if [[ -o interactive && -z ${TMUX:-} && -z ${FASTFETCH_SHOWN:-} ]]; then
  export FASTFETCH_SHOWN=1
  command -v fastfetch >/dev/null 2>&1 && fastfetch
fi

# Auto-start tmux (disabled)
# if command -v tmux &>/dev/null && [[ -z ${TMUX:-} ]]; then
#   tmux new-session -A -s main
# fi

# Keep PATH entries unique, including entries added later by tool initializers.
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/.opencode/bin"
  "$HOME/.bun/bin"
  "$HOME/.local/share/pnpm"
  "$HOME/go/bin"
  $path
)
export PATH

export EDITOR="nvim"
export VISUAL="nvim"
export EZA_COLORS="da=36"
export PNPM_HOME="$HOME/.local/share/pnpm"

# Zinit is never installed or cloned automatically during shell startup.
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [[ -r "$ZINIT_HOME/zinit.zsh" ]]; then
  source "$ZINIT_HOME/zinit.zsh"

  zinit light zsh-users/zsh-completions
  zinit light zsh-users/zsh-autosuggestions
  zinit light Aloxaf/fzf-tab

  zinit snippet OMZP::git
  zinit snippet OMZP::sudo
  zinit snippet OMZP::archlinux
  zinit snippet OMZP::aws
  zinit snippet OMZP::kubectl
  zinit snippet OMZP::kubectx
  zinit snippet OMZP::command-not-found

  # Syntax highlighting should be the last Zsh plugin loaded.
  zinit light zsh-users/zsh-syntax-highlighting
else
  print -u2 "Zinit tidak ditemukan: $ZINIT_HOME"
  print -u2 "Plugin Zsh dilewati; instal Zinit secara manual bila diperlukan."
fi

# History
HISTSIZE=5000
HISTFILE="$HOME/.zsh_history"
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# Autocompletion
autoload -Uz compinit && compinit
(( $+functions[zinit] )) && zinit cdreplay -q

bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

# Shell integrations
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v fzf >/dev/null 2>&1 && eval "$(fzf --zsh)"

# Aliases
alias zsc="nvim ~/.zshrc"
alias ohmyzsh="nvim ~/.oh-my-zsh"
alias n="nvim"
alias ls="eza --icons --color=always"
alias ll="eza -la --icons --git"
alias lt="eza --git -a --tree --icons -L 2"
alias np="npx quartz sync"
alias t="sesh picker"
alias lg="lazygit"
alias stirling="docker run -p 8080:8080 docker.stirlingpdf.com/stirlingtools/stirling-pdf"
# alias kimi='/home/raulin/Documents/Important/Kuliah/Projek/kimi-2-6-code/cli'

# thefuck (disabled)
# eval "$(thefuck --alias)"

# Language and tool environments
[[ -f "$HOME/.ghcup/env" ]] && source "$HOME/.ghcup/env"

export NVM_DIR="$HOME/.nvm"
[[ -r /usr/share/nvm/init-nvm.sh ]] && source /usr/share/nvm/init-nvm.sh

export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && path=("$PYENV_ROOT/bin" $path)
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init -)"

# Superfile wrapper: when cd_on_quit is enabled in Superfile, leaving it can
# update the current shell directory.
spf() {
  local spf_last_dir="${XDG_STATE_HOME:-$HOME/.local/state}/superfile/lastdir"

  mkdir -p "${spf_last_dir:h}"
  export SPF_LAST_DIR="$spf_last_dir"

  command spf "$@"
  local spf_status=$?

  if [[ -f "$spf_last_dir" ]]; then
    source "$spf_last_dir"
    rm -f -- "$spf_last_dir"
  fi

  unset SPF_LAST_DIR
  return $spf_status
}

# Atuin owns Ctrl-R but leaves Up Arrow and the existing Ctrl-P/Ctrl-N
# history bindings unchanged.
if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init zsh --disable-up-arrow)"
fi

# Keep prompt initialization last. Starship works with its defaults until
# ~/.config/starship.toml is configured later.
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Shell for coding agents: no aliases, so g(), t() and $(ls ...) work. The glob option is in ~/.zshenv.
if [[ -n ${CLAUDECODE:-}${AGENT_SHELL:-} ]]; then
  unalias -a
fi
