function ufp_cmd_orphans --description 'List orphaned packages'
    if test (count $argv) -gt 0
        ufp_ui error 'orphans takes no arguments'
        return 2
    end
    ufp_require_verb orphans; or return
    ufp_backend orphans
end
