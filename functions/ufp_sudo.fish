function ufp_sudo --description 'Cache sudo credentials once per invocation'
    if test "$UFP_NO_SUDO" = 1
        return 0
    end
    if command -q id; and test (id -u) = 0
        return 0
    end
    if set -q __UFP_SUDO_OK; and test "$__UFP_SUDO_OK" = 1
        return 0
    end
    if not command -q sudo
        ufp_ui error 'sudo is required but was not found'
        return 1
    end

    command sudo -v
    or return 1
    set -g __UFP_SUDO_OK 1
    return 0
end
