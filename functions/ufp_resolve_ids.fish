function ufp_resolve_ids --description 'Map package names to backend-native ids'
    set -l backend $argv[1]
    set -l mode $argv[2]
    set -e argv[1..2]
    set -l out

    for name in $argv
        set -l record
        switch $mode
            case owned
                set record (ufp_owned $backend $name 2>/dev/null)
            case '*'
                set record (ufp_probe $backend $name 2>/dev/null)
        end

        if test -n "$record"
            set -a out (ufp_record_field $record 2)
        else
            set -a out $name
        end
    end

    test (count $out) -gt 0; and printf '%s\n' $out
    return 0
end
