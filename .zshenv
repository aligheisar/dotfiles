# XDG Base Directory Specification
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# Shared tool homes for interactive shells and noninteractive build commands.
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export GRADLE_USER_HOME="$XDG_DATA_HOME/gradle"

# Fontconfig
export FONTCONFIG_PATH=/etc/fonts

# Gpu
export GBM_BACKEND=nvidia-drm
export __GLX_VENDOR_LIBRARY_NAME=nvidia

# Qt wayland
export QT_QPA_PLATFORM="wayland;xcb"

# Editors
export EDITOR="vim"
export VISUAL="vim"

# Pager
export PAGER="less"

# zsh
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# less history
export LESSHISTFILE="$XDG_CACHE_HOME/less/history"

# Browser (fallback)
export BROWSER="zen-browser"

# PATH additions
export PATH="$HOME/.local/bin:$PATH"

# Other Apps
export DOTNET_CLI_HOME="$XDG_DATA_HOME"/dotnet
export NPM_CONFIG_INIT_MODULE="$XDG_CONFIG_HOME"/npm/config/npm-init.js
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME"/npm
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME"/npm/npmrc
export PARALLEL_HOME="$XDG_CONFIG_HOME"/parallel 
. "$CARGO_HOME/env"

# Ollama
export OLLAMA_FLASH_ATTENTION=1
export OLLAMA_KV_CACHE_TYPE=q8_0
