function ufp_cmd_install --description 'Install packages'
    if test (count $argv) -eq 0
        ufp_ui error 'install: no packages given'
        return 2
    end

    # The TUI needs a terminal and live probes, so dry-run stays as-is.
    if test "$UFP_TUI" = 1; and test "$UFP_DRY_RUN" != 1; and ufp_multi_enabled; and ufp_interactive
        ufp_tui_install $argv
        return $status
    end

    if not ufp_multi_enabled
        ufp_require_verb install; or return
        set -l active (ufp_backend_name)
        if test "$active" = flatpak; or test "$active" = nix
            # Accept short names such as `firefox` for id-based backends.
            ufp_backend install (ufp_resolve_ids $active probe $argv)
        else
            ufp_backend install $argv
        end
        return
    end

    set -l backends (ufp_backends)
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    # A probe needs live metadata, so --dry-run uses the first backend.
    if test "$UFP_DRY_RUN" = 1
        ufp_dispatch $backends[1] install $argv
        return
    end

    # One backend only: nothing to choose.
    if test (count $backends) -eq 1
        ufp_dispatch $backends[1] install $argv
        return
    end

    set -l selected
    set -l missing
    for pkg in $argv
        set -l records (ufp_candidates probe $pkg)
        if test (count $records) -eq 0
            set -a missing $pkg
            continue
        end

        set -l record (ufp_choose install $pkg $records)
        if test -z "$record"
            ufp_ui error aborted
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

        ufp_ui step "installing with $backend: $ids"
        ufp_dispatch $backend install $ids; or set rc 1
    end

    if test (count $missing) -gt 0
        ufp_ui error "not found in any backend: $missing"
        set rc 1
    end
    return $rc
end
