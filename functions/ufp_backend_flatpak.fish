function ufp_backend_flatpak --description 'Flatpak backend'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade clean list refresh

        case install
            ufp_run -- flatpak install --user (ufp_yes_flag -y) $args

        case remove
            ufp_run -- flatpak uninstall --user (ufp_yes_flag -y) $args

        case search
            ufp_run -- flatpak search $args

        case info
            ufp_run -- flatpak info $args

        case update
            if test (count $args) -gt 0
                ufp_run -- flatpak update --user (ufp_yes_flag -y) $args
            else
                ufp_run -- flatpak update --user (ufp_yes_flag -y)
            end

        case upgrade
            ufp_run -- flatpak update --user (ufp_yes_flag -y)

        case clean
            ufp_run -- flatpak uninstall --unused --user (ufp_yes_flag -y)

        case list
            ufp_run -- flatpak list --user

        case refresh
            ufp_run -- flatpak update --appstream

        case '*'
            ufp_ui error "flatpak backend: unknown verb '$verb'"
            return 3
    end
end
