function ufp_backends --description 'List available backends in priority order'
    set -l family (ufp_os_family 2>/dev/null)

    set -l source $UFP_PRIORITY
    if set -q UFP_BACKENDS; and test -n "$UFP_BACKENDS"
        set source $UFP_BACKENDS
    end
    test -n "$source"; or set source 'native flatpak nix'

    # `native` stands for whatever family this OS detected.
    set -l ordered
    for entry in (string split ' ' -- $source)
        test -n "$entry"; or continue
        if test "$entry" = native
            if test -n "$family"; and test "$family" != unknown
                set -a ordered $family
            end
        else
            set -a ordered $entry
        end
    end

    set -l seen
    for backend in $ordered
        contains -- $backend $seen; and continue
        set -a seen $backend
        test "$backend" = unknown; and continue

        switch $backend
            case flatpak
                command -q flatpak; or continue
            case nix
                command -q nix; or continue
        end

        functions -q ufp_backend_$backend; or continue
        echo $backend
    end
end
