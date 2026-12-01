function ufp_tui_pick --description 'Pick one option with a short interactive menu'
    set -l prompt $argv[1]
    set -e argv[1]
    set -l options $argv
    set -l count (count $options)
    test $count -gt 0; or return 1

    set -g __UFP_TUI_INDEX 1

    # Pipes and tests get a plain numbered prompt instead of redraw escapes.
    if not test -t 0; or not test -t 1
        printf '%s\n' $prompt
        set -l i 0
        for opt in $options
            set i (math $i + 1)
            printf '  [%d] %s\n' $i $opt
        end

        while true
            read -l -P "select [1-$count] (1): " choice
            or return 1
            set choice (string trim -- $choice)
            test -z "$choice"; and set choice 1

            if string match -qr '^[0-9]+$' -- $choice
                if test $choice -ge 1; and test $choice -le $count
                    set -g __UFP_TUI_INDEX $choice
                    return 0
                end
            end
            printf 'enter a number between 1 and %d\n' $count
        end
    end

    set -l selected 1
    set -l chosen 0

    # The alternate screen keeps the menu self-contained and restores the
    # shell's scrollback when it closes.
    printf '\e[?1049h\e[?25l'
    while true
        printf '\e[H\e[2J'
        printf '%s\n\n' $prompt
        set -l i 0
        for opt in $options
            set i (math $i + 1)
            if test $i -eq $selected
                printf '  > %d  %s\n' $i $opt
            else
                printf '    %d  %s\n' $i $opt
            end
        end
        printf '\n  j/k move | enter select | q quit\n'

        read -n 1 -P '' key
        set -l st $status
        test $st -eq 0; or break

        switch $key
            case j J
                set selected (math "$selected % $count + 1")
            case k K
                set selected (math "($selected + $count - 2) % $count + 1")
            case q Q
                break
            case ''
                set chosen $selected
                break
            case '*'
                if string match -qr '^[0-9]$' -- $key
                    if test $key -ge 1; and test $key -le $count
                        set chosen $key
                        break
                    end
                end
        end
    end
    printf '\e[?25h\e[?1049l'

    test $chosen -gt 0; or return 1
    set -g __UFP_TUI_INDEX $chosen
    return 0
end
