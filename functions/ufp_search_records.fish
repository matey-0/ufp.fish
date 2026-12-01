function ufp_search_records --description 'Search one backend and store normalized records'
    set -l multi 0
    if test "$argv[1]" = --multi
        set multi 1
        set -e argv[1]
    end

    set -l backend $argv[1]
    set -e argv[1]

    set -g __UFP_SEARCH_TOTAL 0
    set -g __UFP_SEARCH_SHOWN 0
    set -g __UFP_SEARCH_LIMITED 0
    set -g __UFP_SEARCH_RECORDS
    set -g __UFP_SEARCH_RAW
    set -g __UFP_SEARCH_LIMIT_USED 0

    set -l limit 25
    if set -q UFP_SEARCH_LIMIT; and string match -qr '^[0-9]+$' -- "$UFP_SEARCH_LIMIT"
        set limit $UFP_SEARCH_LIMIT
    end
    set -g __UFP_SEARCH_LIMIT_USED $limit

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
            set -l tab (printf '\t')
            for line in (string split \n -- $stderr_text)
                test -n "$line"; and printf '  %s\n' (string replace -a -- $tab ' ' $line) >&2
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
        set -g __UFP_SEARCH_TOTAL (count $records)
        set -g __UFP_SEARCH_SHOWN (count $records)
        if test $limit -gt 0; and test (count $records) -gt $limit
            set -g __UFP_SEARCH_RECORDS $records[1..$limit]
            set -g __UFP_SEARCH_SHOWN $limit
            set -g __UFP_SEARCH_LIMITED 1
        else
            set -g __UFP_SEARCH_RECORDS $records
        end
        set result 0
    else if test (count $raw) -gt 0
        # Unknown format: let the caller decide how to present it.
        set -g __UFP_SEARCH_TOTAL (count $raw)
        set -g __UFP_SEARCH_SHOWN (count $raw)
        if test $limit -gt 0; and test (count $raw) -gt $limit
            set -g __UFP_SEARCH_RAW $raw[1..$limit]
            set -g __UFP_SEARCH_SHOWN $limit
            set -g __UFP_SEARCH_LIMITED 1
        else
            set -g __UFP_SEARCH_RAW $raw
        end
        set result 2
    end

    if test "$UFP_VERBOSE" = 1; and test $st -eq 0; and test -n "$stderr_text"
        printf '  %s\n' "$backend diagnostics:" >&2
        printf '%s\n' $stderr_text >&2
    end

    command rm -f $out_file $err_file 2>/dev/null
    return $result
end
