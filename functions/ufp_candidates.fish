function ufp_candidates --description 'Collect backend records for a package'
    set -l mode $argv[1]
    set -l name $argv[2]
    set -l records

    for backend in (ufp_backends)
        set -l out
        switch $mode
            case owned
                set out (ufp_owned $backend $name 2>/dev/null)
            case '*'
                set out (ufp_probe $backend $name 2>/dev/null)
        end
        for line in $out
            test -n "$line"; and set -a records $line
        end
    end

    test (count $records) -gt 0; and printf '%s\n' $records
    return 0
end
