function ufp_backend_supports --description 'Check whether the active backend supports a verb'
    set -l verb $argv[1]
    set -l raw (ufp_backend capabilities 2>/dev/null | string collect | string trim)
    if test -z "$raw"
        return 1
    end
    set -l caps (string split ' ' -- $raw)
    contains -- $verb $caps
end
