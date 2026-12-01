function ufp_backend_flatpak --description 'Flatpak backend'
    set -l verb $argv[1]
    set -l args $argv[2..-1]
    set -l scope (ufp_flatpak_scope)

    switch $verb
        case capabilities
            echo install remove search info update upgrade clean list refresh

        case install
            ufp_flatpak_ensure_remote; or return
            if test "$scope" = system
                ufp_run --sudo -- flatpak install --system (ufp_yes_flag --noninteractive) $args
            else
                ufp_run -- flatpak install --user (ufp_yes_flag --noninteractive) $args
            end

        case remove
            # Remove each app from whichever installation owns it.
            set -l system_ids
            set -l user_ids
            set -l list (command flatpak list --app --columns=application,installation 2>/dev/null)
            for id in $args
                set -l where system
                for line in $list
                    set -l f (string split \t -- $line)
                    if test "$f[1]" = "$id"
                        set where $f[2]
                        break
                    end
                end
                if test "$where" = user
                    set -a user_ids $id
                else
                    set -a system_ids $id
                end
            end
            if test (count $system_ids) -gt 0
                ufp_run --sudo -- flatpak uninstall --system (ufp_yes_flag --noninteractive) $system_ids; or return
            end
            if test (count $user_ids) -gt 0
                ufp_run -- flatpak uninstall --user (ufp_yes_flag --noninteractive) $user_ids; or return
            end

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- flatpak search $args

        case info
            set -l remote (ufp_flatpak_remote)
            for id in $args
                if command -q flatpak; and flatpak info $id >/dev/null 2>&1
                    ufp_run -- flatpak info $id
                else
                    ufp_run -- flatpak remote-info --$scope $remote $id
                end
            end

        case update
            if test "$scope" = system
                ufp_run --sudo -- flatpak update --system (ufp_yes_flag --noninteractive) $args
            else
                ufp_run -- flatpak update --user (ufp_yes_flag --noninteractive) $args
            end

        case upgrade
            if test "$scope" = system
                ufp_run --sudo -- flatpak update --system (ufp_yes_flag --noninteractive)
            else
                ufp_run -- flatpak update --user (ufp_yes_flag --noninteractive)
            end

        case clean
            if test "$scope" = system
                ufp_run --sudo -- flatpak uninstall --unused --system (ufp_yes_flag --noninteractive)
            else
                ufp_run -- flatpak uninstall --unused --user (ufp_yes_flag --noninteractive)
            end

        case list
            ufp_run -- flatpak list --app

        case refresh
            if test "$scope" = system
                ufp_run --sudo -- flatpak update --system --appstream
            else
                ufp_run -- flatpak update --user --appstream
            end

        case '*'
            ufp_ui error "flatpak backend: unknown verb '$verb'"
            return 3
    end
end
