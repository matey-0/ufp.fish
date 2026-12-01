function ufp_flatpak_remote --description 'Preferred Flatpak remote for the configured scope'
    set -l scope (ufp_flatpak_scope)
    set -l remotes (command flatpak remotes --$scope --columns=name 2>/dev/null)

    contains -- flathub $remotes; and echo flathub; and return 0
    if test (count $remotes) -gt 0
        echo $remotes[1]
        return 0
    end
    echo flathub
end
