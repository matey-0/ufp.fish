function ufp_tui_backend_label --description 'Human-readable backend label for the TUI'
    set -l backend $argv[1]
    test -n "$backend"; or return 1

    set -l native (ufp_os_family 2>/dev/null)
    if test -n "$native"; and test "$backend" = "$native"
        printf 'Native (%s)\n' $backend
        return 0
    end

    switch $backend
        case flatpak
            echo Flatpak
        case nix
            echo Nix
        case '*'
            set -l first (string sub -l 1 -- $backend)
            set -l rest (string sub -s 2 -- $backend)
            printf '%s%s\n' (string upper -- $first) $rest
    end
end
