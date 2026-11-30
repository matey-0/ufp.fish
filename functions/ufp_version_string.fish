function ufp_version_string --description 'Return the ufp version'
    if set -q UFP_VERSION; and test -n "$UFP_VERSION"
        echo $UFP_VERSION
    else
        echo unknown
    end
end
