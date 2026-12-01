function ufp_cmd_info --description 'Show package details'
    if test (count $argv) -eq 0
        ufp_ui error 'info: no packages given'
        return 2
    end

    if not ufp_multi_enabled
        ufp_require_verb info; or return
        set -l active (ufp_backend_name)
        if test "$active" = flatpak
            ufp_backend info (ufp_resolve_ids flatpak probe $argv)
        else
            ufp_backend info $argv
        end
        return
    end

    set -l backends (ufp_backends)
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    if test "$UFP_DRY_RUN" = 1
        ufp_dispatch $backends[1] info $argv
        return
    end

    set -l rc 0
    for pkg in $argv
        set -l records (ufp_candidates probe $pkg)
        if test (count $records) -eq 0
            # Fall back to the detected backend for installed-only packages.
            set -l fallback (ufp_backend_name)
            if test -z "$fallback"; or test "$fallback" = unknown; or not functions -q ufp_backend_$fallback
                set fallback $backends[1]
            end
            ufp_dispatch $fallback info $pkg; or set rc 1
            continue
        end

        for record in $records
            set -l backend (ufp_record_field $record 1)
            set -l id (ufp_record_field $record 2)
            ufp_ui step "$backend: $id"
            ufp_dispatch $backend info $id; or set rc 1
        end
    end
    return $rc
end
