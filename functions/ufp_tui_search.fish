function ufp_tui_search --description 'Interactive backend-first search'
    set -l terms $argv
    set -l term (string join ' ' -- $terms)
    if test -z "$term"
        set -l entered
        read -l -P 'search: ' entered
        or return 2
        set term (string trim -- $entered)
        test -n "$term"; or return 2
        set terms
        for word in (string split ' ' -- $term)
            test -n "$word"; and set -a terms $word
        end
    end

    set -l backends
    for backend in (ufp_backends)
        ufp_backend_supports_named $backend search; and set -a backends $backend
    end
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    set -l labels
    for backend in $backends
        set -a labels (ufp_tui_backend_label $backend)
    end
    set -a labels 'All backends'

    ufp_tui_pick "Search '$term' in:" $labels
    or begin
        ufp_ui dim cancelled
        return 1
    end

    set -l choice $__UFP_TUI_INDEX
    set -l all (math (count $backends) + 1)

    if test $choice -eq $all
        # Hand back to the normal multi-backend view.
        set -g UFP_TUI 0
        ufp_cmd_search $terms
        return $status
    end

    set -g __UFP_SEARCH_PRINTED 0
    set -l total 0
    set -l shown_total 0
    set -l matched 0
    set -l limited 0
    set -l selected $backends[$choice]
    set -l remaining $backends
    set -e remaining[$choice]

    while true
        ufp_ui step (ufp_tui_backend_label $selected)
        printf '\n'
        ufp_search_backend --multi $selected $terms
        set -l st $status

        if test $st -eq 0
            set total (math $total + $__UFP_SEARCH_TOTAL)
            set shown_total (math $shown_total + $__UFP_SEARCH_SHOWN)
            test "$__UFP_SEARCH_LIMITED" = 1; and set limited 1
            set matched (math $matched + 1)
            break
        else if test $st -eq 4
            return 4
        end

        test (count $remaining) -eq 0; and break

        set -l labels
        for backend in $remaining
            set -a labels 'Check '(ufp_tui_backend_label $backend)
        end
        set -a labels 'Check all remaining'
        set -a labels Done

        ufp_tui_pick "Nothing in "(ufp_tui_backend_label $selected)". Check another backend?" $labels
        or break

        set -l next $__UFP_TUI_INDEX
        set -l last (math (count $remaining) + 2)

        if test $next -eq $last
            break
        else if test $next -eq (math $last - 1)
            # Check every remaining backend so the user sees the full picture.
            for backend in $remaining
                ufp_ui step (ufp_tui_backend_label $backend)
                printf '\n'
                ufp_search_backend --multi $backend $terms
                set st $status
                if test $st -eq 0
                    set total (math $total + $__UFP_SEARCH_TOTAL)
                    set shown_total (math $shown_total + $__UFP_SEARCH_SHOWN)
                    test "$__UFP_SEARCH_LIMITED" = 1; and set limited 1
                    set matched (math $matched + 1)
                else if test $st -eq 4
                    return 4
                end
            end
            break
        else
            set selected $remaining[$next]
            set -e remaining[$next]
        end
    end

    test "$__UFP_SEARCH_PRINTED" = 1; and printf '\n'

    if test $total -eq 0
        ufp_ui info "no matches for '$term'"
    else
        set -l result_word results
        test $total -eq 1; and set result_word result
        set -l backend_word backends
        test $matched -eq 1; and set backend_word backend
        if test $limited = 1
            ufp_ui dim "showing $shown_total of $total $result_word from $matched $backend_word"
            ufp_ui dim "limit: $__UFP_SEARCH_LIMIT_USED per backend (set UFP_SEARCH_LIMIT=0 to show all)"
        else
            ufp_ui dim "$total $result_word from $matched $backend_word"
        end
    end

    return 0
end
