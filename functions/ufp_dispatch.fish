function ufp_dispatch --description 'Dispatch a verb to a named backend'
    set -l name $argv[1]
    set -e argv[1]
    set -l fn ufp_backend_$name

    if not functions -q $fn
        ufp_ui error "unknown backend: $name"
        return 3
    end
    $fn $argv
end
