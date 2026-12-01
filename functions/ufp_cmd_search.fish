function ufp_cmd_search --description 'Search for packages'
    if test (count $argv) -eq 0
        # A bare `ufp --tui search` can ask for the term itself.
        if test "$UFP_TUI" = 1; and test "$UFP_DRY_RUN" != 1; and ufp_multi_enabled; and ufp_interactive
            ufp_tui_search
            return $status
        end
        ufp_ui error 'search: no search terms given'
        return 2
    end

    set -l multi 1
    set -l backends
    if not ufp_multi_enabled
        set multi 0
        ufp_require_verb search; or return
        set backends (ufp_backend_name)
    else
        set backends (ufp_backends)
        if test (count $backends) -eq 0
            ufp_ui error 'no supported backends available'
            return 3
        end
    end

    # The TUI needs a terminal and live results, so dry-run stays as-is.
    if test "$UFP_TUI" = 1; and test "$UFP_DRY_RUN" != 1; and test $multi = 1; and ufp_interactive
        ufp_tui_search $argv
        return $status
    end

    # Dry-run keeps the raw backend output so the exact commands stay visible.
    if test "$UFP_DRY_RUN" = 1
        set -l rc 0
        for backend in $backends
            test $multi = 1; and ufp_ui step "search with $backend"
            ufp_dispatch $backend search $argv; or set rc 1
        end
        return $rc
    end

    set -l term (string join ' ' -- $argv)
    test $multi = 1; and ufp_ui dim "searching for '$term' in "(string join ', ' -- $backends)
    test $multi = 1; and printf '\n'

    set -g __UFP_SEARCH_PRINTED 0
    set -l records
    set -l total 0
    set -l shown_total 0
    set -l matched 0
    set -l limited 0
    set -l rc 0

    for backend in $backends
        if not ufp_backend_supports_named $backend search
            continue
        end

        set -l multi_flag
        test $multi = 1; and set multi_flag --multi

        ufp_search_records $multi_flag $backend $argv
        set -l st $status

        if test $st -eq 0
            set -a records $__UFP_SEARCH_RECORDS
            set total (math $total + $__UFP_SEARCH_TOTAL)
            set shown_total (math $shown_total + $__UFP_SEARCH_SHOWN)
            test "$__UFP_SEARCH_LIMITED" = 1; and set limited 1
            set matched (math $matched + 1)
        else if test $st -eq 1
            # The backend succeeded but had nothing to show.
        else if test $st -eq 2
            # Unknown format: show it as the backend printed it.
            ufp_ui step "$backend"
            printf '%s\n' $__UFP_SEARCH_RAW
            set total (math $total + $__UFP_SEARCH_TOTAL)
            set shown_total (math $shown_total + $__UFP_SEARCH_SHOWN)
            test "$__UFP_SEARCH_LIMITED" = 1; and set limited 1
            set matched (math $matched + 1)
            set -g __UFP_SEARCH_PRINTED 1
        else if test $st -eq 4; and test $multi = 1
            set rc 4
        else if test $multi = 0
            return $st
        end
    end

    if test (count $records) -gt 0
        test "$__UFP_SEARCH_PRINTED" = 1; and printf '\n'
        ufp_search_render $records
        set -g __UFP_SEARCH_PRINTED 1
    end

    test "$__UFP_SEARCH_PRINTED" = 1; and printf '\n'

    if test $total -eq 0
        test $rc -eq 0; and ufp_ui info "no matches for '$term'"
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

    return $rc
end
