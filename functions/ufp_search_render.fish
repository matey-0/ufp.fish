function ufp_search_render --description 'Render search records as a uniform table'
    set -l records $argv
    test (count $records) -gt 0; or return 1

    set -l width 100
    if set -q COLUMNS; and string match -qr '^[0-9]+$' -- $COLUMNS
        set width $COLUMNS
    else if test -t 1; and command -q tput
        set width (command tput cols 2>/dev/null)
    end
    string match -qr '^[0-9]+$' -- "$width"; or set width 100
    test $width -lt 50; and set width 50
    test $width -gt 200; and set width 200

    set -l ids
    set -l vers
    set -l sources
    set -l repos
    set -l descs
    set -l idw 7
    set -l verw 7
    set -l srcw 6
    set -l repow 4

    for record in $records
        set -l id (ufp_record_field $record 2)
        set -l ver (ufp_record_field $record 3)
        set -l source (ufp_record_field $record 1)
        set -l repo (ufp_record_field $record 4)
        set -l desc (ufp_record_field $record 5)
        set -a ids $id
        set -a vers $ver
        set -a sources $source
        set -a repos $repo
        set -a descs $desc
        set idw (math "max($idw, "(string length -- $id)")")
        set verw (math "max($verw, "(string length -- $ver)")")
        set srcw (math "max($srcw, "(string length -- $source)")")
        set repow (math "max($repow, "(string length -- $repo)")")
    end

    # Keep the layout stable: every backend uses the same five columns.
    set idw (math "min($idw, 34)")
    set verw (math "min($verw, 18)")
    set srcw (math "min($srcw, 12)")
    set repow (math "min($repow, 16)")

    set -l gaps 8
    set -l descw (math "$width - $idw - $verw - $srcw - $repow - $gaps")
    if test $descw -lt 12
        set idw (math "min($idw, 18)")
        set verw (math "min($verw, 12)")
        set srcw (math "min($srcw, 10)")
        set repow (math "min($repow, 10)")
        set descw (math "$width - $idw - $verw - $srcw - $repow - $gaps")
    end
    test $descw -lt 8; and set descw 8

    set -l enabled 0
    switch "$UFP_COLOR"
        case never
            set enabled 0
        case always
            set enabled 1
        case '*'
            test -t 1; and set enabled 1
    end

    set -l bold ''
    set -l dim ''
    set -l header_style ''
    set -l cyan ''
    set -l magenta ''
    set -l reset ''
    if test $enabled = 1
        set bold (set_color --bold)
        set dim (set_color --dim)
        set header_style (set_color --bold green)
        set cyan (set_color cyan)
        set magenta (set_color magenta)
        set reset (set_color normal)
    end

    set -l h_pkg (string pad -r -w $idw -- Package)
    set -l h_ver (string pad -r -w $verw -- Version)
    set -l h_src (string pad -r -w $srcw -- Source)
    set -l h_repo (string pad -r -w $repow -- Repo)
    printf '%s%s%s  %s%s%s  %s%s%s  %s%s%s  %s%s%s\n' \
        $header_style $h_pkg $reset \
        $header_style $h_ver $reset \
        $header_style $h_src $reset \
        $header_style $h_repo $reset \
        $header_style Description $reset

    for i in (seq (count $records))
        set -l id (ufp_truncate $ids[$i] $idw)
        set -l ver $vers[$i]
        set -l source $sources[$i]
        set -l repo $repos[$i]
        test -z "$ver"; and set ver -
        test -z "$repo"; and set repo -

        set -l c_id (string pad -r -w $idw -- $id)
        set -l c_ver (string pad -r -w $verw -- (ufp_truncate $ver $verw))
        set -l c_src (string pad -r -w $srcw -- (ufp_truncate $source $srcw))
        set -l c_repo (string pad -r -w $repow -- (ufp_truncate $repo $repow))
        set -l c_desc (ufp_truncate $descs[$i] $descw)

        printf '%s%s%s  %s%s%s  %s%s%s  %s%s%s  %s\n' \
            $bold $c_id $reset \
            $dim $c_ver $reset \
            $magenta $c_src $reset \
            $cyan $c_repo $reset \
            $c_desc
    end
end
