function ufp_cmd_self_update --description 'Update ufp with fisher'
    if test (count $argv) -gt 0
        ufp_ui error 'self-update takes no arguments'
        return 2
    end
    if not functions -q fisher
        ufp_ui error 'fisher is not installed'
        ufp_ui dim 'install it from https://github.com/jorgebucaran/fisher'
        return 3
    end
    if test "$UFP_DRY_RUN" = 1
        ufp_ui dim '[dry-run] fisher install matey-0/ufp.fish'
        return 0
    end

    ufp_log info 'run: fisher install matey-0/ufp.fish'
    fisher install matey-0/ufp.fish
    set -l st $status
    ufp_log info "exit: $st (fisher install)"
    return $st
end
