function ufp_require_verb --description 'Fail unless the active backend supports a verb'
    set -l verb $argv[1]
    set -l name (ufp_backend_name)

    if not functions -q ufp_backend_$name
        ufp_ui error "unknown backend: $name"
        return 3
    end
    if not ufp_backend_supports $verb
        ufp_ui error "the $name backend does not support '$verb'"
        return 3
    end
    return 0
end
