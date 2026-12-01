function ufp_config_load --description 'Source the user config once and remember its defaults'
    if set -q __UFP_CONFIG_LOADED
        return 0
    end
    set -g __UFP_CONFIG_LOADED 1

    set -l cfg $UFP_CONFIG
    test -n "$cfg"; or set cfg $__fish_config_dir/ufp/config.fish
    if test -r "$cfg"
        source "$cfg"
    end

    # CLI flags are per-invocation; remember what the config asked for.
    set -g __UFP_DEFAULT_ASSUME_YES $UFP_ASSUME_YES
    set -g __UFP_DEFAULT_DRY_RUN $UFP_DRY_RUN
    set -g __UFP_DEFAULT_VERBOSE $UFP_VERBOSE
    set -g __UFP_DEFAULT_QUIET $UFP_QUIET
    set -g __UFP_DEFAULT_NO_SUDO $UFP_NO_SUDO
    set -g __UFP_DEFAULT_COLOR $UFP_COLOR
    set -g __UFP_DEFAULT_LOG_LEVEL $UFP_LOG_LEVEL
    set -g __UFP_DEFAULT_EXTRAS $UFP_EXTRAS
    set -g __UFP_DEFAULT_BACKEND $UFP_BACKEND
    set -g __UFP_DEFAULT_BACKENDS $UFP_BACKENDS
    set -g __UFP_DEFAULT_PRIORITY $UFP_PRIORITY
    set -g __UFP_DEFAULT_AUR $UFP_AUR
    set -g __UFP_DEFAULT_PROMPT $UFP_PROMPT
    set -g __UFP_DEFAULT_TUI $UFP_TUI
    set -g __UFP_DEFAULT_SEARCH_LIMIT $UFP_SEARCH_LIMIT
    set -g __UFP_DEFAULT_FLATPAK_SCOPE $UFP_FLATPAK_SCOPE
    return 0
end
