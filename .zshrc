# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="nuts"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

unsetopt SHARE_HISTORY
unsetopt INC_APPEND_HISTORY
setopt APPEND_HISTORY

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

export VISUAL=nvim
export EDITOR=nvim

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
# Your token will be expired at 11:00 12/31/2023

# Source any secrets/tokens to be injected into the session
source "$HOME/secrets.sh"

function save_logseq ()
{
  local date=$(date '+%Y-%m-%d')
  local local_message=${1:-"dump"}
  local commit_message=$(echo "$date $local_message")

  pushd $LOGSEQ_DEV_NOTES_DIR 1>/dev/null
    git add -A
    git commit -m "$commit_message"
    git push origin master

  popd 1>/dev/null
}

function mnt_gdrive() {
  local folder=$1
  rclone mount gdrive:/$folder ~/mnt/$folder -vvv
}

# tmux create or attach to a session with the same name as the current directory
alias tmux-session-dir='tmux new-session -A -s "$(basename $PWD)"'

export PATH="$PATH:$HOME/download/nvim-linux64/bin/"
# alias git='sudo git'

# https://docs.brew.sh/Analytics
export HOMEBREW_NO_ANALYTICS=1

function container_id() {
    local dir image matches

    dir=$(basename "$PWD")

    matches=$(
        docker ps --format '{{.ID}} {{.Image}}' |
        awk -v dir="$dir" '$2 ~ dir'
    )

    local count
    count=$(printf '%s\n' "$matches" | grep -c .)

    case "$count" in
        0)
            echo 'no matches'
            return 1
            ;;
        1)
            printf '%s\n' "$matches" | awk '{print $1}'
            ;;
        *)
            printf '%s\n' "$matches"
            ;;
    esac
}

function container_enter() {
  local workdir=/workspaces
  if [[ ! -f .devcontainer/docker-compose.yml ]]; then
    local dir=$(basename "$PWD")
    workdir="$workdir/$dir"
  fi


  docker exec -it --workdir "$workdir" "$(container_id)" /usr/bin/env bash
}


if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
fi 

# Auto-activate venv in new tmux panes
if [[ -n "$TMUX" ]] && [[ -z "$VIRTUAL_ENV" ]]; then
    if [[ -f "./.venv/bin/activate" ]]; then
        source "./.venv/bin/activate"
    fi
fi

if [ -e ~/.nix-profile/etc/profile.d/nix.sh ]; then . ~/.nix-profile/etc/profile.d/nix.sh; fi # added by Nix installer
# Auto-activate venv in new tmux panes
if [[ -n "$TMUX" ]] && [[ -f "shell.nix" ]]; then
  nix-shell
fi

# for pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"

## nvm
export NVM_DIR="$HOME/.nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
    \. "$NVM_DIR/nvm.sh" # git install
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
else
    [ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && \. "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" # This loads nvm
    [ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && \. "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" # This loads nvm bash_completion
fi

# zig-wol
export PATH="$HOME/.zig-wol:$PATH"

