function ufp_tui_install --description 'Interactive backend-first install'
    if test (count $argv) -eq 0
        ufp_ui error 'install: no packages given'
        return 2
    end

    set -l backends
    for backend in (ufp_backends)
        ufp_backend_supports_named $backend install; and set -a backends $backend
    end
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    set -l selected_records
    set -l missing

    for pkg in $argv
        set -l labels
        for backend in $backends
            set -a labels (ufp_tui_backend_label $backend)
        end
        set -a labels 'Search all backends'

        ufp_tui_pick "Install '$pkg' from:" $labels
        or begin
            ufp_ui error aborted
            return 1
        end

        set -l choice $__UFP_TUI_INDEX
        set -l all (math (count $backends) + 1)

        if test $choice -eq $all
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
            set -a selected_records $record
            continue
        end

        set -l selected $backends[$choice]
        set -l remaining $backends
        set -e remaining[$choice]
        set -l record

        while true
            set record (ufp_probe $selected $pkg)
            test -n "$record"; and break

            test (count $remaining) -eq 0; and break

            set -l labels
            for backend in $remaining
                set -a labels 'Check '(ufp_tui_backend_label $backend)
            end
            set -a labels 'Check all remaining'
            set -a labels 'Give up'

            ufp_tui_pick "Nothing in "(ufp_tui_backend_label $selected)". Check another backend?" $labels
            or break

            set -l next $__UFP_TUI_INDEX
            set -l last (math (count $remaining) + 2)

            if test $next -eq $last
                break
            else if test $next -eq (math $last - 1)
                for backend in $remaining
                    set record (ufp_probe $backend $pkg)
                    if test -n "$record"
                        set selected $backend
                        break
                    end
                end
                break
            else
                set selected $remaining[$next]
                set -e remaining[$next]
            end
        end

        if test -z "$record"
            set -a missing $pkg
        else
            set -l id (ufp_record_field $record 2)
            set -l ver (ufp_record_field $record 3)
            set -l desc (ufp_record_field $record 5)
            ufp_ui dim "found "(ufp_tui_backend_label $selected)": $id $ver"
            test -n "$desc"; and ufp_ui dim "  $desc"
            set -a selected_records $record
        end
    end

    set -l rc 0
    for backend in $backends
        set -l ids
        for record in $selected_records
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
