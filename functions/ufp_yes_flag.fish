function ufp_yes_flag --description 'Emit a flag only when --yes is active'
    if test "$UFP_ASSUME_YES" = 1
        printf '%s\n' $argv[1]
    end
    return 0
end
