function ufp_cmd_search --description 'Search for packages'
    if test (count $argv) -eq 0
        ufp_ui error 'search: no search terms given'
        return 2
    end
    ufp_require_verb search; or return
    ufp_backend search $argv
end
