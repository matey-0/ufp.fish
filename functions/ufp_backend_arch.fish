function ufp_backend_arch --description 'Arch Linux backend (pacman + optional AUR helper)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    set -l aur_helper
    if command -q paru
        set aur_helper paru
    else if command -q yay
        set aur_helper yay
    end

    # The AUR is used by default when a helper is installed. An explicit
    # --aur makes the helper mandatory; otherwise fall back to pacman.
    set -l use_aur 0
    if test "$UFP_AUR" = 1
        if test -n "$aur_helper"
            set use_aur 1
        else if test "$UFP_AUR_REQUIRE" = 1
            ufp_ui error 'no AUR helper found (install paru or yay)'
            return 3
        end
    end

    switch $verb
        case capabilities
            echo install remove purge search info update upgrade clean autoremove orphans list owns refresh

        case install
            if test $use_aur = 1
                ufp_run -- $aur_helper -S --needed (ufp_yes_flag --noconfirm) $args
            else
                ufp_run --sudo -- pacman -S --needed (ufp_yes_flag --noconfirm) $args
            end

        case remove
            ufp_run --sudo -- pacman -Rs (ufp_yes_flag --noconfirm) $args

        case purge
            ufp_run --sudo -- pacman -Rns (ufp_yes_flag --noconfirm) $args

        case search
            if test $use_aur = 1
                ufp_run --capture-stderr --fail-msg 'no results' -- $aur_helper -Ss $args
            else
                ufp_run --capture-stderr --fail-msg 'no results' -- pacman -Ss $args
            end

        case info
            for pkg in $args
                if command -q pacman; and pacman -Qq $pkg >/dev/null 2>&1
                    ufp_run -- pacman -Qi $pkg
                else if test $use_aur = 1
                    ufp_run -- $aur_helper -Si $pkg
                else
                    ufp_run -- pacman -Si $pkg
                end
            end

        case update
            if test $use_aur = 1
                if test (count $args) -gt 0
                    ufp_run -- $aur_helper -S --needed (ufp_yes_flag --noconfirm) $args
                else
                    ufp_run -- $aur_helper -Syu (ufp_yes_flag --noconfirm)
                end
            else
                if test (count $args) -gt 0
                    if test "$UFP_DRY_RUN" = 1
                        ufp_run --sudo -- pacman -S --needed (ufp_yes_flag --noconfirm) $args
                    else
                        set -l installed
                        set -l missing
                        for pkg in $args
                            if command -q pacman; and pacman -Qq $pkg >/dev/null 2>&1
                                set -a installed $pkg
                            else
                                set -a missing $pkg
                            end
                        end
                        if test (count $missing) -gt 0
                            ufp_ui warn "not installed, skipping: $missing"
                        end
                        if test (count $installed) -gt 0
                            ufp_run --sudo -- pacman -S --needed (ufp_yes_flag --noconfirm) $installed
                        end
                    end
                else
                    ufp_run --sudo -- pacman -Syu (ufp_yes_flag --noconfirm)
                end
            end

        case upgrade
            if test $use_aur = 1
                ufp_run -- $aur_helper -Syu (ufp_yes_flag --noconfirm)
            else
                ufp_run --sudo -- pacman -Syu (ufp_yes_flag --noconfirm)
            end

        case clean
            ufp_run --sudo -- pacman -Sc (ufp_yes_flag --noconfirm)

        case autoremove
            set -l orphans
            if command -q pacman
                set orphans (pacman -Qdtq 2>/dev/null)
            end
            if test (count $orphans) -eq 0
                ufp_ui info 'no orphaned packages'
                return 0
            end
            ufp_run --sudo -- pacman -Rns (ufp_yes_flag --noconfirm) $orphans

        case orphans
            set -l orphans
            if command -q pacman
                set orphans (pacman -Qdtq 2>/dev/null)
            end
            if test (count $orphans) -eq 0
                ufp_ui info 'no orphaned packages'
                return 0
            end
            printf '%s\n' $orphans

        case list
            ufp_run -- pacman -Q

        case owns
            ufp_run -- pacman -Qo $args

        case refresh
            ufp_run --sudo -- pacman -Sy

        case '*'
            ufp_ui error "arch backend: unknown verb '$verb'"
            return 3
    end
end
