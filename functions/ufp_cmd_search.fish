function ufp_cmd_search --description 'Search for packages'
    if test (count $argv) -eq 0
        ufp_ui error 'search: no search terms given'
        return 2
    end

    if not ufp_multi_enabled
        ufp_require_verb search; or return
        ufp_backend search $argv
        return
    end

    set -l backends (ufp_backends)
    if test (count $backends) -eq 0
        ufp_ui error 'no supported backends available'
        return 3
    end

    set -l rc 0
    for backend in $backends
        ufp_ui step "search with $backend"
        ufp_dispatch $backend search $argv; or set rc 1
    end
    return $rc
end
