function ufp_backend_macos --description 'macOS backend (Homebrew)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade clean autoremove list orphans refresh

        case install
            ufp_run -- brew install $args

        case remove
            ufp_run -- brew uninstall $args

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- brew search $args

        case info
            ufp_run -- brew info $args

        case update
            if test (count $args) -gt 0
                ufp_run -- brew upgrade $args
            else
                ufp_run -- brew update; or return
                ufp_run -- brew upgrade
            end

        case upgrade
            ufp_run -- brew update; or return
            ufp_run -- brew upgrade

        case clean
            ufp_run -- brew cleanup

        case autoremove
            ufp_run -- brew autoremove

        case list
            ufp_run -- brew list

        case orphans
            ufp_run --allow-fail -- brew autoremove --dry-run

        case refresh
            ufp_run -- brew update

        case '*'
            ufp_ui error "macos backend: unknown verb '$verb'"
            return 3
    end
end
