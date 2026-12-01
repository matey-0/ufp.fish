function ufp_backend_gentoo --description 'Gentoo backend (emerge)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade clean autoremove list owns refresh

        case install
            if test "$UFP_ASSUME_YES" = 1
                ufp_run --sudo -- emerge $args
            else
                ufp_run --sudo -- emerge --ask $args
            end

        case remove
            if test "$UFP_ASSUME_YES" = 1
                ufp_run --sudo -- emerge --unmerge $args
            else
                ufp_run --sudo -- emerge --ask --unmerge $args
            end

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- emerge --search $args

        case info
            ufp_run -- emerge --pretend --verbose $args

        case update
            if test (count $args) -gt 0
                if test "$UFP_ASSUME_YES" = 1
                    ufp_run --sudo -- emerge --update --oneshot $args
                else
                    ufp_run --sudo -- emerge --ask --update --oneshot $args
                end
            else
                ufp_run --sudo -- emerge --sync; or return
                if test "$UFP_ASSUME_YES" = 1
                    ufp_run --sudo -- emerge --update --deep --newuse @world
                else
                    ufp_run --sudo -- emerge --ask --update --deep --newuse @world
                end
            end

        case upgrade
            ufp_run --sudo -- emerge --sync; or return
            if test "$UFP_ASSUME_YES" = 1
                ufp_run --sudo -- emerge --update --deep --newuse @world
            else
                ufp_run --sudo -- emerge --ask --update --deep --newuse @world
            end

        case clean
            if command -q eclean-dist
                ufp_run --sudo -- eclean-dist
            else
                ufp_ui error 'eclean-dist not found (install app-portage/gentoolkit)'
                return 3
            end

        case autoremove
            if test "$UFP_ASSUME_YES" = 1
                ufp_run --sudo -- emerge --depclean
            else
                ufp_run --sudo -- emerge --ask --depclean
            end

        case list
            if command -q qlist
                ufp_run -- qlist -I
            else
                ufp_ui error 'qlist not found (install app-portage/portage-utils)'
                return 3
            end

        case owns
            if command -q qfile
                ufp_run -- qfile $args
            else
                ufp_ui error 'qfile not found (install app-portage/portage-utils)'
                return 3
            end

        case refresh
            ufp_run --sudo -- emerge --sync

        case '*'
            ufp_ui error "gentoo backend: unknown verb '$verb'"
            return 3
    end
end
