function ufp_backend_suse --description 'openSUSE backend (zypper)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade clean list owns refresh orphans

        case install
            ufp_run --sudo -- zypper install (ufp_yes_flag -y) $args

        case remove
            ufp_run --sudo -- zypper remove (ufp_yes_flag -y) $args

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- zypper search $args

        case info
            ufp_run -- zypper info $args

        case update
            if test (count $args) -gt 0
                ufp_run --sudo -- zypper update (ufp_yes_flag -y) $args
            else
                ufp_run --sudo -- zypper refresh; or return
                ufp_run --sudo -- zypper update (ufp_yes_flag -y)
            end

        case upgrade
            ufp_run --sudo -- zypper refresh; or return
            ufp_run --sudo -- zypper dup (ufp_yes_flag -y)

        case clean
            ufp_run --sudo -- zypper clean --all

        case list
            ufp_run -- zypper packages --installed-only

        case owns
            ufp_run -- rpm -qf $args

        case refresh
            ufp_run --sudo -- zypper refresh

        case orphans
            ufp_run --allow-fail -- zypper packages --unneeded

        case '*'
            ufp_ui error "suse backend: unknown verb '$verb'"
            return 3
    end
end
