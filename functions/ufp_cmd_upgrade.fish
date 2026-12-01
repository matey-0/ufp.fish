function ufp_cmd_upgrade --description 'Perform a full system upgrade'
    if test (count $argv) -gt 0
        ufp_ui error 'upgrade takes no arguments; use "ufp update <pkg>" for named packages'
        return 2
    end

    if not ufp_multi_enabled
        ufp_require_verb upgrade; or return
        ufp_backend upgrade; or return
    else
        set -l backends (ufp_backends)
        if test (count $backends) -eq 0
            ufp_ui error 'no supported backends available'
            return 3
        end

        set -l rc 0
        for backend in $backends
            ufp_ui step "upgrading with $backend"
            ufp_dispatch $backend upgrade; or set rc 1
        end
        test $rc -eq 0; or return $rc
    end

    if test "$UFP_EXTRAS_ON_UPGRADE" = 1
        ufp_cmd_extras --all
    end
end
