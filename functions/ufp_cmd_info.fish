function ufp_cmd_info --description 'Show package details'
    if test (count $argv) -eq 0
        ufp_ui error 'info: no packages given'
        return 2
    end
    ufp_require_verb info; or return
    ufp_backend info $argv
end
