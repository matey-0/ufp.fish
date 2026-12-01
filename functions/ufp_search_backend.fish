function ufp_search_backend --description 'Search one backend and render its results'
    set -l multi 0
    if test "$argv[1]" = --multi
        set multi 1
        set -e argv[1]
    end

    set -l backend $argv[1]
    set -e argv[1]

    # Callers accumulate these; the helper only fills in this backend's count.
    set -g __UFP_SEARCH_TOTAL 0
    set -q __UFP_SEARCH_PRINTED; or set -g __UFP_SEARCH_PRINTED 0

    set -l tmpdir $TMPDIR
    test -n "$tmpdir"; or set tmpdir /tmp
    set -l base $tmpdir/ufp-search-$fish_pid-(random)
    set -l out_file $base.out
    set -l err_file $base.err

    ufp_dispatch $backend search $argv >$out_file 2>$err_file
    set -l st $status
    set -l stderr_text (string collect <$err_file)

    # In single-backend mode the backend's own message is the whole story.
    if test $st -ne 0; and test $multi = 0
        test -n "$stderr_text"; and printf '%s\n' "$stderr_text" >&2
        command rm -f $out_file $err_file 2>/dev/null
        return $st
    end

    if test $st -ne 0; and test $multi = 1
        if test -z "$stderr_text"; or string match -qi -- 'no results*' $stderr_text
            # A backend with no hits is not an error when several were queried.
        else
            ufp_ui warn "$backend: search failed"
            for line in (string split \n -- $stderr_text)
                test -n "$line"; and ufp_ui dim "  $line"
            end
            command rm -f $out_file $err_file 2>/dev/null
            return 4
        end
    end

    set -l records (ufp_search_parse $backend < $out_file)
    set -l raw
    while read -l line
        set -l t (string trim -- $line)
        test -z "$t"; and continue
        string match -qi -- 'no matches found*' $t; and continue
        string match -qi -- 'no matching items found*' $t; and continue
        string match -qi -- 'no packages found*' $t; and continue
        string match -qi -- 'error: no formulae or casks found*' $t; and continue
        string match -qi -- 'error: no formula or cask found*' $t; and continue
        set -a raw $line
    end <$out_file

    set -l result 1
    if test (count $records) -gt 0
        test "$__UFP_SEARCH_PRINTED" = 1; and printf '\n'
        if ufp_search_render $backend $records
            set result 0
            set -g __UFP_SEARCH_TOTAL (count $records)
            set -g __UFP_SEARCH_PRINTED 1
        end
    else if test (count $raw) -gt 0
        # Unknown format: show the backend's own output rather than hiding it.
        test "$__UFP_SEARCH_PRINTED" = 1; and printf '\n'
        ufp_ui step "$backend"
        printf '%s\n' $raw
        set result 0
        set -g __UFP_SEARCH_TOTAL (count $raw)
        set -g __UFP_SEARCH_PRINTED 1
    end

    if test "$UFP_VERBOSE" = 1; and test $st -eq 0; and test -n "$stderr_text"
        ufp_ui dim "$backend diagnostics:"
        printf '%s\n' $stderr_text
    end

    command rm -f $out_file $err_file 2>/dev/null
    return $result
end
