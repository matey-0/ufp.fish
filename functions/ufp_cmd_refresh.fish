function ufp_cmd_refresh --description 'Refresh package metadata'
    if test (count $argv) -gt 0
        ufp_ui error 'refresh takes no arguments'
        return 2
    end
    ufp_require_verb refresh; or return
    ufp_backend refresh
end
