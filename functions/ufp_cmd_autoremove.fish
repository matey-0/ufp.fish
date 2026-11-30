function ufp_cmd_autoremove --description 'Remove unused dependencies'
    if test (count $argv) -gt 0
        ufp_ui error 'autoremove takes no arguments'
        return 2
    end
    ufp_require_verb autoremove; or return
    ufp_backend autoremove
end
