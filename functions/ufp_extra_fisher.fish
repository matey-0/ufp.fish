function ufp_extra_fisher --description 'Update Fisher plugins'
    if not functions -q fisher
        ufp_ui error 'fisher is not installed'
        return 3
    end
    if test "$UFP_DRY_RUN" = 1
        ufp_ui dim '[dry-run] fisher update'
        return 0
    end

    ufp_log info 'run: fisher update'
    fisher update
    set -l st $status
    ufp_log info "exit: $st (fisher update)"
    return $st
end
