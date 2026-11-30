function ufp_os_family --description 'Return the cached OS family'
    if set -q __UFP_FAMILY; and test -n "$__UFP_FAMILY"
        echo $__UFP_FAMILY
        return 0
    end
    set -l fam (ufp_os_detect)
    set -g __UFP_FAMILY $fam
    echo $fam
end
