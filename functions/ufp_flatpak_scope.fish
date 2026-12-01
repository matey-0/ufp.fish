function ufp_flatpak_scope --description 'Flatpak installation scope (system or user)'
    if set -q UFP_FLATPAK_SCOPE; and test "$UFP_FLATPAK_SCOPE" = user
        echo user
    else
        echo system
    end
end
