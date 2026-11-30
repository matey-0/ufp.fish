function ufp_require --description 'Ensure an external command is available'
    set -l cmd $argv[1]
    set -l hint $argv[2]

    if not command -q $cmd
        ufp_ui error "required command not found: $cmd"
        if test -n "$hint"
            ufp_ui dim "  hint: $hint"
        end
        return 3
    end
    return 0
end
