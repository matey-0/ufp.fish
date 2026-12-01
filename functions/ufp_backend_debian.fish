function ufp_backend_debian --description 'Debian/Ubuntu backend (apt)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove purge search info update upgrade clean autoremove list owns refresh

        case install
            ufp_run --sudo -- apt install (ufp_yes_flag -y) $args

        case remove
            ufp_run --sudo -- apt remove (ufp_yes_flag -y) $args

        case purge
            ufp_run --sudo -- apt purge (ufp_yes_flag -y) $args

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- apt search $args

        case info
            ufp_run -- apt show $args

        case update
            if test (count $args) -gt 0
                ufp_run --sudo -- apt install --only-upgrade (ufp_yes_flag -y) $args
            else
                ufp_run --sudo -- apt update; or return
                ufp_run --sudo -- apt full-upgrade (ufp_yes_flag -y)
            end

        case upgrade
            ufp_run --sudo -- apt update; or return
            ufp_run --sudo -- apt full-upgrade (ufp_yes_flag -y)

        case clean
            ufp_run --sudo -- apt clean

        case autoremove
            ufp_run --sudo -- apt autoremove (ufp_yes_flag -y)

        case list
            ufp_run -- dpkg-query -W -f='${Package}\n'

        case owns
            ufp_run -- dpkg -S $args

        case refresh
            ufp_run --sudo -- apt update

        case '*'
            ufp_ui error "debian backend: unknown verb '$verb'"
            return 3
    end
end
