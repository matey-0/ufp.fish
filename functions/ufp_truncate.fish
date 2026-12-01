function ufp_truncate --description 'Truncate text to a width, adding an ellipsis'
    set -l text $argv[1]
    set -l width $argv[2]

    string match -qr '^[0-9]+$' -- "$width"; or return 1
    test $width -le 0; and return 0

    if test (string length -- $text) -le $width
        printf '%s' $text
        return 0
    end

    if test $width -le 1
        printf '%s' '…'
        return 0
    end

    printf '%s…' (string sub -l (math $width - 1) -- $text)
end
