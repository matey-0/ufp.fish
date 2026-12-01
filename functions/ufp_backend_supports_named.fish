function ufp_backend_supports_named --description 'Check whether a named backend supports a verb'
    set -l name $argv[1]
    set -l verb $argv[2]
    set -l fn ufp_backend_$name

    functions -q $fn; or return 1
    set -l raw ($fn capabilities 2>/dev/null | string collect | string trim)
    test -n "$raw"; or return 1

    set -l caps (string split ' ' -- $raw)
    contains -- $verb $caps
end
