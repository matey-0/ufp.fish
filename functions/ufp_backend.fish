function ufp_backend --description 'Dispatch a verb to the active package backend'
    set -l verb $argv[1]
    set -l rest $argv[2..-1]
    set -l name (ufp_backend_name)
    set -l fn ufp_backend_$name

    if not functions -q $fn
        ufp_ui error "unknown backend: $name"
        return 3
    end
    $fn $verb $rest
end
