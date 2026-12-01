function ufp_interactive --description 'True when ufp should prompt the user'
    switch "$UFP_PROMPT"
        case never off no
            return 1
        case always on yes
            return 0
    end

    if test "$UFP_ASSUME_YES" = 1
        return 1
    end

    test -t 0
end
