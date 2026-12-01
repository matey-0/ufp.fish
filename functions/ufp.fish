function ufp --description 'Unified Fish Packager'
    ufp_config_load

    # Reset per-invocation state to the config defaults.
    set -g UFP_ASSUME_YES $__UFP_DEFAULT_ASSUME_YES
    set -g UFP_DRY_RUN $__UFP_DEFAULT_DRY_RUN
    set -g UFP_VERBOSE $__UFP_DEFAULT_VERBOSE
    set -g UFP_QUIET $__UFP_DEFAULT_QUIET
    set -g UFP_NO_SUDO $__UFP_DEFAULT_NO_SUDO
    set -g UFP_COLOR $__UFP_DEFAULT_COLOR
    set -g UFP_LOG_LEVEL $__UFP_DEFAULT_LOG_LEVEL
    set -g UFP_EXTRAS $__UFP_DEFAULT_EXTRAS
    set -g UFP_BACKEND $__UFP_DEFAULT_BACKEND
    set -g UFP_BACKENDS $__UFP_DEFAULT_BACKENDS
    set -g UFP_PRIORITY $__UFP_DEFAULT_PRIORITY
    set -g UFP_PROMPT $__UFP_DEFAULT_PROMPT
    set -g UFP_TUI $__UFP_DEFAULT_TUI
    set -g UFP_SEARCH_LIMIT $__UFP_DEFAULT_SEARCH_LIMIT
    set -g UFP_FLATPAK_SCOPE $__UFP_DEFAULT_FLATPAK_SCOPE
    set -g UFP_AUR $__UFP_DEFAULT_AUR

    set -g UFP_PURGE 0
    set -g UFP_AUR_REQUIRE 0
    set -g UFP_EXTRAS_ON_UPGRADE 0

    set -l args
    set -l stop 0
    set -l have_command 0
    set -l i 1

    while test $i -le (count $argv)
        set -l a $argv[$i]

        if test $stop = 1
            set -a args $a

        else if test $have_command = 0
            # Before the command: accept command aliases and global options.
            switch $a
                case -h --help
                    set -a args help
                    set have_command 1
                case -v --version
                    set -a args version
                    set have_command 1
                case -i
                    set -a args install
                    set have_command 1
                case -r
                    set -a args remove
                    set have_command 1
                case -s
                    set -a args search
                    set have_command 1
                case -q
                    set -a args info
                    set have_command 1
                case -u
                    set -a args update
                    set have_command 1
                case -U
                    set -a args upgrade
                    set have_command 1
                case -l
                    set -a args list
                    set have_command 1
                case -c
                    set -a args clean
                    set have_command 1
                case '-S*' '-R*' '-Q*' -V --sync --remove --query --clean
                    set -l pacman_command (ufp_pacman_verb $a)
                    if test -z "$pacman_command"
                        ufp_ui error "unsupported pacman option: $a"
                        ufp_ui dim "try 'ufp help'"
                        return 2
                    end
                    if test "$pacman_command" = purge
                        set -g UFP_PURGE 1
                        set pacman_command remove
                    end
                    set -a args $pacman_command
                    set have_command 1
                case -y --yes
                    set -g UFP_ASSUME_YES 1
                case -n --dry-run
                    set -g UFP_DRY_RUN 1
                case --verbose
                    set -g UFP_VERBOSE 1
                case --quiet
                    set -g UFP_QUIET 1
                case --no-sudo
                    set -g UFP_NO_SUDO 1
                case --purge
                    set -g UFP_PURGE 1
                case --aur -a
                    set -g UFP_AUR 1
                    set -g UFP_AUR_REQUIRE 1
                case --no-aur --repo
                    set -g UFP_AUR 0
                case --noconfirm
                    set -g UFP_ASSUME_YES 1
                case --confirm
                    set -g UFP_ASSUME_YES 0
                case --needed
                    # ufp already passes --needed where the backend supports it.
                case --extras
                    set -g UFP_EXTRAS_ON_UPGRADE 1
                case --tui
                    set -g UFP_TUI 1
                case --no-tui
                    set -g UFP_TUI 0
                case --flatpak
                    set -g UFP_BACKEND flatpak
                case -B --backend
                    set i (math $i + 1)
                    if test $i -gt (count $argv)
                        ufp_ui error '--backend requires a value'
                        return 2
                    end
                    set -g UFP_BACKEND $argv[$i]
                case '--backend=*'
                    set -g UFP_BACKEND (string replace -- '--backend=' '' $a)
                case --
                    set stop 1
                case '-*'
                    ufp_ui error "unknown option: $a"
                    ufp_ui dim "try 'ufp help'"
                    return 2
                case '*'
                    set -a args $a
                    set have_command 1
            end

        else
            # After the command: only global options; everything else is an argument.
            switch $a
                case -y --yes
                    set -g UFP_ASSUME_YES 1
                case -n --dry-run
                    set -g UFP_DRY_RUN 1
                case --verbose
                    set -g UFP_VERBOSE 1
                case --quiet
                    set -g UFP_QUIET 1
                case --no-sudo
                    set -g UFP_NO_SUDO 1
                case --purge
                    set -g UFP_PURGE 1
                case --aur -a
                    set -g UFP_AUR 1
                    set -g UFP_AUR_REQUIRE 1
                case --no-aur --repo
                    set -g UFP_AUR 0
                case --noconfirm
                    set -g UFP_ASSUME_YES 1
                case --confirm
                    set -g UFP_ASSUME_YES 0
                case --needed
                    # ufp already passes --needed where the backend supports it.
                case --extras
                    set -g UFP_EXTRAS_ON_UPGRADE 1
                case --tui
                    set -g UFP_TUI 1
                case --no-tui
                    set -g UFP_TUI 0
                case --flatpak
                    set -g UFP_BACKEND flatpak
                case -B --backend
                    set i (math $i + 1)
                    if test $i -gt (count $argv)
                        ufp_ui error '--backend requires a value'
                        return 2
                    end
                    set -g UFP_BACKEND $argv[$i]
                case '--backend=*'
                    set -g UFP_BACKEND (string replace -- '--backend=' '' $a)
                case --all
                    set -a args --all
                case --
                    set stop 1
                case '-*'
                    ufp_ui error "unknown option: $a"
                    ufp_ui dim "try 'ufp help'"
                    return 2
                case '*'
                    set -a args $a
            end
        end

        set i (math $i + 1)
    end

    if test (count $args) -eq 0
        ufp_cmd_help
        return 0
    end

    set -l cmd (ufp_resolve_command $args[1])
    set -e args[1]
    set -l fn ufp_cmd_$cmd

    if not functions -q $fn
        ufp_ui error "unknown command: $cmd"
        ufp_ui dim "try 'ufp help'"
        return 2
    end
    $fn $args
end
