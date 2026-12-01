# ufp defaults. Sourced at shell startup; must not run external commands.

set -q UFP_VERSION; or set -g UFP_VERSION 2.3.1
set -q UFP_ASSUME_YES; or set -g UFP_ASSUME_YES 0
set -q UFP_DRY_RUN; or set -g UFP_DRY_RUN 0
set -q UFP_VERBOSE; or set -g UFP_VERBOSE 0
set -q UFP_QUIET; or set -g UFP_QUIET 0
set -q UFP_NO_SUDO; or set -g UFP_NO_SUDO 0
set -q UFP_COLOR; or set -g UFP_COLOR auto
set -q UFP_LOG_LEVEL; or set -g UFP_LOG_LEVEL info
set -q UFP_EXTRAS; or set -g UFP_EXTRAS distrobox flatpak nix hblock fisher
set -q UFP_CONFIG; or set -g UFP_CONFIG $__fish_config_dir/ufp/config.fish
set -q UFP_BACKEND; or set -g UFP_BACKEND ''
set -q UFP_BACKENDS; or set -g UFP_BACKENDS ''
set -q UFP_PRIORITY; or set -g UFP_PRIORITY 'native flatpak nix'
set -q UFP_AUR; or set -g UFP_AUR 1
set -q UFP_PROMPT; or set -g UFP_PROMPT auto
set -q UFP_TUI; or set -g UFP_TUI 0
set -q UFP_SEARCH_LIMIT; or set -g UFP_SEARCH_LIMIT 25
set -q UFP_FLATPAK_SCOPE; or set -g UFP_FLATPAK_SCOPE system
