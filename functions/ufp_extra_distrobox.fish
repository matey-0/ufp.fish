function ufp_extra_distrobox --description 'Update every distrobox'
    ufp_require distrobox; or return
    ufp_require distrobox-enter; or return
    ufp_require awk; or return

    # distrobox list columns: ID | NAME | STATUS | IMAGE
    set -l boxes (distrobox list 2>/dev/null | awk -F'|' 'NR > 1 { gsub(/^[ \t]+|[ \t]+$/, "", $2); if ($2 != "") print $2 }')
    if test (count $boxes) -eq 0
        ufp_ui info 'no distroboxes found'
        return 0
    end

    set -l inner 'ufp update'
    if test "$UFP_ASSUME_YES" = 1
        set inner 'ufp update --yes'
    end

    if test "$UFP_DRY_RUN" = 1
        for box in $boxes
            ufp_ui dim "[dry-run] distrobox-enter -n $box -- fish -c \"$inner\""
        end
        return 0
    end

    set -l failed 0
    for box in $boxes
        ufp_ui info "updating distrobox: $box"
        distrobox-enter -n $box -- fish -c "if functions -q ufp; $inner; else; echo 'ufp is not installed in this box'; end"
        or set failed 1
    end
    return $failed
end
