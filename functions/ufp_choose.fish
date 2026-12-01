function ufp_choose --description 'Choose one backend record, prompting when needed'
    set -l action $argv[1]
    set -l name $argv[2]
    set -e argv[1..2]
    set -l records $argv
    set -l count (count $records)

    test $count -gt 0; or return 1

    # Exactly one source: no ceremony.
    if test $count -eq 1
        echo $records[1]
        return 0
    end

    set -l verb 'Choose'
    switch $action
        case install
            set verb 'Install from'
        case remove
            set verb 'Remove via'
        case update upgrade
            set verb 'Upgrade via'
    end

    if not ufp_interactive
        set -l labels
        for record in $records
            set -a labels (ufp_record_field $record 1)
        end
        ufp_ui info "'$name' found in "(string join ', ' -- $labels)"; using $labels[1]"
        echo $records[1]
        return 0
    end

    printf '%s\n' "'$name' is available from $count backends:"
    set -l i 0
    for record in $records
        set i (math $i + 1)
        set -l backend (ufp_record_field $record 1)
        set -l id (string sub -l 30 -- (ufp_record_field $record 2))
        set -l ver (string sub -l 14 -- (ufp_record_field $record 3))
        set -l origin (string sub -l 8 -- (ufp_record_field $record 4))
        set -l desc (ufp_record_field $record 5)
        printf '  [%d] %-8s %-30s %-14s %-8s %s\n' $i $backend $id $ver $origin $desc
    end

    set -l prompt "$verb? [1-$count, i=info, q=abort] (1): "
    while true
        read -l -P $prompt choice
        or return 1
        set choice (string trim -- $choice)
        test -z "$choice"; and set choice 1

        if contains -- $choice q Q quit abort
            return 1
        end

        if string match -qr '^[iI]' -- $choice
            set -l target (string sub -s 2 -- $choice)
            set -l targets $records
            if test -n "$target"; and string match -qr '^\d+$' -- $target
                if test $target -ge 1; and test $target -le $count
                    set targets $records[$target]
                end
            end
            for record in $targets
                set -l backend (ufp_record_field $record 1)
                set -l id (ufp_record_field $record 2)
                ufp_ui step "$backend: $id"
                ufp_dispatch $backend info $id
            end
            continue
        end

        if string match -qr '^\d+$' -- $choice
            if test $choice -ge 1; and test $choice -le $count
                echo $records[$choice]
                return 0
            end
        end

        ufp_ui warn "enter 1-$count, 'i' for info, or 'q' to abort"
    end
end
