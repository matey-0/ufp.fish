function ufp_cmd_help --description 'Show help'
    set -l topic $argv[1]

    if test -n "$topic"
        switch $topic
            case install
                printf '%s\n' 'Usage: ufp install [--no-aur|--aur] [--tui] <pkg...>' '' 'Install one or more packages. When several backends have a package, ufp asks where to install it. On Arch, paru/yay is used automatically when installed; --no-aur uses pacman only and --aur requires the helper. With --tui, pick the backend first and offer to check the others when a package is missing.'
                return 0
            case remove
                printf '%s\n' 'Usage: ufp remove [--purge] <pkg...>' '' 'Remove packages from the backend that owns them. --purge also removes configuration files where supported.'
                return 0
            case search
                printf '%s\n' 'Usage: ufp search [--tui] <term...>' '' 'Search every available backend (native, Flatpak, Nix). Results are grouped by backend and truncated to the terminal width; --verbose shows backend diagnostics. With --tui, pick one backend first and offer to check the others when it has no matches.'
                return 0
            case info
                printf '%s\n' 'Usage: ufp info <pkg...>' '' 'Show detailed package information from every backend that has it.'
                return 0
            case update
                printf '%s\n' 'Usage: ufp update [pkg...]' '' 'Refresh metadata and upgrade all installed packages, or only the named ones, on every backend.'
                return 0
            case upgrade
                printf '%s\n' 'Usage: ufp upgrade [--extras]' '' 'Perform a full system upgrade on every backend. --extras also runs the configured extras.'
                return 0
            case extras
                printf '%s\n' 'Usage: ufp extras [name|--all]' '' 'List extras, run one by name, or run all configured extras.'
                return 0
            case self-update self_update
                printf '%s\n' 'Usage: ufp self-update' '' 'Update ufp with fisher.'
                return 0
            case doctor
                printf '%s\n' 'Usage: ufp doctor' '' 'Show the detected OS, backend, capabilities and available tools.'
                return 0
            case '*'
                ufp_ui error "no help for '$topic'"
                return 2
        end
    end

    printf '%s\n' \
        "ufp "(ufp_version_string)" - Unified Fish Packager" \
        '' \
        'Usage: ufp [options] <command> [args...]' \
        '' \
        'Commands:' \
        '  install <pkg...>     Install packages' \
        '  remove <pkg...>      Remove packages (--purge to remove config)' \
        '  search <term...>     Search every backend' \
        '  info <pkg...>        Show package details' \
        '  update [pkg...]      Upgrade all or named packages on every backend' \
        '  upgrade              Full system upgrade on every backend' \
        '  clean                Clear package caches' \
        '  autoremove           Remove unused dependencies' \
        '  orphans              List orphaned packages' \
        '  list                 List installed packages' \
        '  owns <path>          Show which package owns a path' \
        '  refresh              Refresh package metadata' \
        '  rollback             Undo the last transaction (where supported)' \
        '  firmware             Update firmware via fwupdmgr' \
        '  extras [name|--all]  Run optional extras' \
        '  doctor               Diagnose the environment' \
        '  self-update          Update ufp via fisher' \
        '  help [command]       Show help' \
        '  version              Show version' \
        '' \
        'Options:' \
        '  -y, --yes            Assume yes / non-interactive' \
        '  -n, --dry-run        Print commands without running them' \
        '      --verbose        Show each command as it runs' \
        '      --quiet          Suppress ufp status output' \
        '      --no-sudo        Never invoke sudo' \
        '      --purge          Remove configuration files too (remove)' \
        '      --aur            Require the AUR helper (Arch)' \
        '      --no-aur         Use pacman only, skip the AUR (Arch)' \
        '      --flatpak        Use the Flatpak backend' \
        '  -B, --backend NAME   Force one backend: auto, native, arch, debian,' \
        '                       fedora, gentoo, suse, alpine, macos, flatpak, nix' \
        '      --extras         Run enabled extras after upgrade' \
        '      --tui            Pick a backend interactively (install, search)' \
        '      --no-tui         Disable interactive backend picking' \
        '  -h, --help           Show help' \
        '  -v, --version        Show version' \
        '' \
        'Short aliases: -i install, -r remove, -s search, -q info, -u update,' \
        '               -U upgrade, -l list, -c clean' \
        '' \
        'Backends:' \
        '  By default ufp checks every available backend (native, flatpak, nix).' \
        '  install and remove prompt when more than one has the package; search,' \
        '  info, update and upgrade use all of them. Set UFP_PROMPT=never or pass' \
        '  --backend NAME to skip the prompt.' \
        '' \
        'Run "ufp help <command>" for command-specific help.'
end
