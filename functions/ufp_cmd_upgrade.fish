function ufp_cmd_upgrade --description 'Perform a full system upgrade'
    if test (count $argv) -gt 0
        ufp_ui error 'upgrade takes no arguments; use "ufp update <pkg>" for named packages'
        return 2
    end
    ufp_require_verb upgrade; or return
    ufp_backend upgrade; or return

    if test "$UFP_EXTRAS_ON_UPGRADE" = 1
        ufp_cmd_extras --all
    end
end
