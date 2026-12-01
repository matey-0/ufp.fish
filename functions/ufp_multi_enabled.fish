function ufp_multi_enabled --description 'True when no single backend is forced'
    if not set -q UFP_BACKEND
        return 0
    end
    if test -z "$UFP_BACKEND"; or test "$UFP_BACKEND" = auto
        return 0
    end
    return 1
end
