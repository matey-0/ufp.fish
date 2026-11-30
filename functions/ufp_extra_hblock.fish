function ufp_extra_hblock --description 'Update hBlock filter lists'
    ufp_require hblock; or return
    set -l list $HOME/.config/hblock/deny.list
    if set -q UFP_HBLOCK_LIST; and test -n "$UFP_HBLOCK_LIST"
        set list $UFP_HBLOCK_LIST
    end
    ufp_run --sudo -- hblock -S $list
end
