function ufp_cmd_extras --description 'Run optional extras'
    set -l names $argv

    if test (count $names) -eq 0
        ufp_ui step 'available extras'
        for extra in distrobox flatpak nix hblock fisher
            set -l path
            if test $extra = fisher
                if functions -q fisher
                    set path 'fisher (function)'
                end
            else if command -q $extra
                set path (command -s $extra)
            end
            if test -n "$path"
                printf '  %-12s %s\n' $extra $path
            else
                printf '  %-12s %s\n' $extra 'not installed'
            end
        end
        ufp_ui dim 'run: ufp extras <name>   or: ufp extras --all'
        return 0
    end

    if contains -- --all $names
        set names $UFP_EXTRAS
    end

    set -l failed 0
    for extra in $names
        set -l fn ufp_extra_$extra
        if not functions -q $fn
            ufp_ui error "unknown extra: $extra"
            set failed 1
            continue
        end
        ufp_ui step "extra: $extra"
        $fn; or set failed 1
    end
    return $failed
end
