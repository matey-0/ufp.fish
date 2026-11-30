function ufp_cmd_list --description 'List installed packages'
    if test (count $argv) -gt 0
        ufp_ui error 'list takes no arguments'
        return 2
    end
    ufp_require_verb list; or return
    ufp_backend list
end
