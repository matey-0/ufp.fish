function ufp_cmd_remove --description 'Remove packages'
    if test (count $argv) -eq 0
        ufp_ui error 'remove: no packages given'
        return 2
    end

    if not ufp_multi_enabled
        set -l verb remove
        if test "$UFP_PURGE" = 1
            if ufp_backend_supports purge
                set verb purge
            else
                ufp_ui warn 'this backend does not support purge; removing normally'
            end
        end
        ufp_require_verb $verb; or return
        set -l active (ufp_backend_name)
        if test "$active" = flatpak
            ufp_backend $verb (ufp_resolve_ids flatpak owned $argv)
        else
            ufp_backend $verb $argv
        end
        return
    end

    set -l backends (ufp_backends)
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    if test "$UFP_DRY_RUN" = 1
        ufp_dispatch $backends[1] remove $argv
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

        set -l record (ufp_choose remove $pkg $records)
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

        set -l verb remove
        if test "$UFP_PURGE" = 1
            if ufp_backend_supports_named $backend purge
                set verb purge
            else
                ufp_ui warn "$backend does not support purge; removing normally"
            end
        end

        ufp_ui step "removing with $backend: $ids"
        ufp_dispatch $backend $verb $ids; or set rc 1
    end

    if test (count $missing) -gt 0
        ufp_ui error "not installed in any backend: $missing"
        set rc 1
    end
    return $rc
end
