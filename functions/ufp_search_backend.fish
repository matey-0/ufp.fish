function ufp_search_backend --description 'Search one backend and render its results'
    set -l multi_flag
    if test "$argv[1]" = --multi
        set multi_flag --multi
        set -e argv[1]
    end

    set -l backend $argv[1]
    set -e argv[1]

    ufp_search_records $multi_flag $backend $argv
    set -l st $status

    if test $st -eq 0
        ufp_search_render $__UFP_SEARCH_RECORDS
        set -g __UFP_SEARCH_PRINTED 1
        return 0
    else if test $st -eq 2
        # Unknown format: show the backend's own output rather than hiding it.
        ufp_ui step "$backend"
        printf '%s\n' $__UFP_SEARCH_RAW
        set -g __UFP_SEARCH_PRINTED 1
        return 0
    end

    return $st
end
