function ufp_pacman_verb --description 'Translate a pacman operation flag to a ufp command'
    set -l op $argv[1]

    switch $op
        case -S --sync
            echo install

        case '-S*'
            set -l flags (string sub -s 3 -- $op)
            if string match -q -r 's' -- $flags
                echo search
            else if string match -q -r 'i' -- $flags
                echo info
            else if string match -q -r 'c' -- $flags
                echo clean
            else if string match -q -r 'u' -- $flags
                echo upgrade
            else if string match -q -r 'y' -- $flags
                echo refresh
            end

        case -R --remove
            echo remove

        case '-R*'
            set -l flags (string sub -s 3 -- $op)
            if string match -q -r 'n' -- $flags
                echo purge
            else if string match -q -r '^[sc]+$' -- $flags
                echo remove
            end

        case -Q --query
            echo list

        case '-Q*'
            set -l flags (string sub -s 3 -- $op)
            if string match -q -r 'o' -- $flags
                echo owns
            else if string match -q -r 'i' -- $flags
                echo info
            else if string match -q -r 'd' -- $flags; and string match -q -r 't' -- $flags
                echo orphans
            else if string match -q -r '^q+$' -- $flags
                echo list
            end

        case -V --version
            echo version

        case --clean
            echo clean
    end
end
