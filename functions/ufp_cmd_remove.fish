function ufp_cmd_remove --description 'Remove packages'
    if test (count $argv) -eq 0
        ufp_ui error 'remove: no packages given'
        return 2
    end

    set -l verb remove
    if test "$UFP_PURGE" = 1
        if ufp_backend_supports purge
            set verb purge
        else
            ufp_ui warn 'this backend does not support purge; removing normally'
        end
    end

    ufp_require_verb $verb; or return
    ufp_backend $verb $argv
end
