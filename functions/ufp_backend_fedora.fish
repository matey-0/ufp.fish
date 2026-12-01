function ufp_backend_fedora --description 'Fedora/RHEL backend (dnf)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade clean autoremove list owns refresh rollback

        case install
            ufp_run --sudo -- dnf install (ufp_yes_flag -y) $args

        case remove
            ufp_run --sudo -- dnf remove (ufp_yes_flag -y) $args

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- dnf search $args

        case info
            ufp_run -- dnf info $args

        case update
            if test (count $args) -gt 0
                ufp_run --sudo -- dnf upgrade (ufp_yes_flag -y) $args
            else
                ufp_run --sudo -- dnf upgrade (ufp_yes_flag -y) --refresh
            end

        case upgrade
            ufp_run --sudo -- dnf upgrade (ufp_yes_flag -y) --refresh

        case clean
            ufp_run --sudo -- dnf clean all

        case autoremove
            ufp_run --sudo -- dnf autoremove (ufp_yes_flag -y)

        case list
            ufp_run -- dnf list --installed

        case owns
            ufp_run -- rpm -qf $args

        case refresh
            ufp_run --sudo -- dnf makecache

        case rollback
            ufp_run --sudo -- dnf history undo last

        case '*'
            ufp_ui error "fedora backend: unknown verb '$verb'"
            return 3
    end
end
