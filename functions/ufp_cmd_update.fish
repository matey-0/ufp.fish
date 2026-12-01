function ufp_cmd_update --description 'Refresh metadata and upgrade all or named packages'
    if not ufp_multi_enabled
        ufp_require_verb update; or return
        set -l active (ufp_backend_name)
        if test "$active" = flatpak; and test (count $argv) -gt 0
            ufp_backend update (ufp_resolve_ids flatpak owned $argv)
        else
            ufp_backend update $argv
        end
        return
    end

    set -l backends (ufp_backends)
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    # No packages: upgrade everything on every backend.
    if test (count $argv) -eq 0
        set -l rc 0
        for backend in $backends
            ufp_ui step "updating with $backend"
            ufp_dispatch $backend update; or set rc 1
        end
        return $rc
    end

    # Named packages need live ownership checks; --dry-run uses the first backend.
    if test "$UFP_DRY_RUN" = 1
        ufp_dispatch $backends[1] update $argv
        return
    end

    set -l selected
    set -l missing
    for pkg in $argv
        set -l records (ufp_candidates owned $pkg)
        if test (count $records) -eq 0
            set -a missing $pkg
            continue
        end

        set -l record (ufp_choose update $pkg $records)
        if test -z "$record"
            ufp_ui error 'aborted'
            return 1
        end
        set -a selected $record
    end

    set -l rc 0
    for backend in $backends
        set -l ids
        for record in $selected
            if test (ufp_record_field $record 1) = $backend
                set -a ids (ufp_record_field $record 2)
            end
        end
        test (count $ids) -eq 0; and continue

        ufp_ui step "updating with $backend: $ids"
        ufp_dispatch $backend update $ids; or set rc 1
    end

    if test (count $missing) -gt 0
        ufp_ui error "not installed in any backend: $missing"
        set rc 1
    end
    return $rc
end
