function ufp_search_render --description 'Render search records as a compact table'
    set -l backend $argv[1]
    set -e argv[1]
    set -l records $argv
    test (count $records) -gt 0; or return 1

    set -l width 100
    if set -q COLUMNS; and string match -qr '^[0-9]+$' -- $COLUMNS
        set width $COLUMNS
    else if test -t 1; and command -q tput
        set width (command tput cols 2>/dev/null)
    end
    string match -qr '^[0-9]+$' -- "$width"; or set width 100
    test $width -lt 48; and set width 48
    test $width -gt 160; and set width 160

    set -l ids
    set -l vers
    set -l origins
    set -l descs
    set -l idw 0
    set -l verw 0
    set -l origw 0
    set -l has_version 0
    set -l has_origin 0

    for record in $records
        set -l id (ufp_record_field $record 2)
        set -l ver (ufp_record_field $record 3)
        set -l origin (ufp_record_field $record 4)
        set -l desc (ufp_record_field $record 5)
        set -a ids $id
        set -a vers $ver
        set -a origins $origin
        set -a descs $desc
        set idw (math "max($idw, "(string length -- $id)")")
        set verw (math "max($verw, "(string length -- $ver)")")
        set origw (math "max($origw, "(string length -- $origin)")")
        test -n "$ver"; and set has_version 1
        test -n "$origin"; and set has_origin 1
    end

    # If every row comes from the same origin, put it in the heading instead
    # of repeating it on every line.
    set -l common_origin ''
    if test $has_origin = 1
        set common_origin $origins[1]
        for origin in $origins[2..-1]
            if test "$origin" != "$common_origin"
                set common_origin ''
                break
            end
        end
    end
    test -n "$common_origin"; and set has_origin 0

    test $has_version = 0; and set verw 0
    test $has_origin = 0; and set origw 0

    set idw (math "min($idw, 36)")
    test $has_version = 1; and set verw (math "min($verw, 20)")
    test $has_origin = 1; and set origw (math "min($origw, 12)")

    set -l fixed (math "2 + $idw")
    test $has_version = 1; and set fixed (math "$fixed + 2 + $verw")
    test $has_origin = 1; and set fixed (math "$fixed + 2 + $origw")
    set -l descw (math "$width - $fixed")

    # On narrow terminals, drop optional columns before squeezing descriptions.
    if test $descw -lt 16; and test $has_origin = 1
        set has_origin 0
        set origw 0
        set fixed (math "2 + $idw")
        test $has_version = 1; and set fixed (math "$fixed + 2 + $verw")
        set descw (math "$width - $fixed")
    end
    if test $descw -lt 16; and test $has_version = 1
        set has_version 0
        set verw 0
        set fixed (math "2 + $idw")
        set descw (math "$width - $fixed")
    end
    test $descw -lt 8; and set descw 8

    set -l heading $backend
    test -n "$common_origin"; and set heading "$backend ($common_origin)"
    ufp_ui step $heading

    for i in (seq (count $records))
        set -l id (ufp_truncate $ids[$i] $idw)
        set -l line (string pad -r -w $idw -- $id)

        if test $has_version = 1
            set -l ver (ufp_truncate $vers[$i] $verw)
            set line "$line  "(string pad -r -w $verw -- $ver)
        end
        if test $has_origin = 1
            set -l origin (ufp_truncate $origins[$i] $origw)
            set line "$line  "(string pad -r -w $origw -- $origin)
        end

        set -l desc (ufp_truncate $descs[$i] $descw)
        test -n "$desc"; and set line "$line  $desc"
        printf '  %s\n' $line
    end
end
