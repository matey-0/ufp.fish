function ufp_backend_name --description 'Return the active backend name'
    if set -q UFP_BACKEND; and test -n "$UFP_BACKEND"
        echo $UFP_BACKEND
    else
        ufp_os_family
    end
end
