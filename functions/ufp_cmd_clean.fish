function ufp_cmd_clean --description 'Clear package caches'
    if test (count $argv) -gt 0
        ufp_ui error 'clean takes no arguments'
        return 2
    end
    ufp_require_verb clean; or return
    ufp_backend clean
end
