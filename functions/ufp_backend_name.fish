function ufp_backend_name --description 'Return the active backend name'
    if set -q UFP_BACKEND; and test -n "$UFP_BACKEND"; and test "$UFP_BACKEND" != auto
        if test "$UFP_BACKEND" = native
            ufp_os_family
        else
            echo $UFP_BACKEND
        end
        return 0
    end
    ufp_os_family
end
