function ufp_flatpak_ensure_remote --description 'Ensure the preferred Flatpak remote exists'
    set -l scope (ufp_flatpak_scope)

    if test "$UFP_DRY_RUN" = 1
        return 0
    end
    command -q flatpak; or return 1

    set -l remotes (command flatpak remotes --$scope --columns=name 2>/dev/null)
    contains -- flathub $remotes; and return 0

    ufp_ui warn "flathub is not configured for the $scope installation; adding it"
    if test "$scope" = system
        ufp_run --sudo -- flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    else
        ufp_run -- flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    end
end
