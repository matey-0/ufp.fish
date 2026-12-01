function ufp_cmd_doctor --description 'Diagnose the ufp environment'
    if test (count $argv) -gt 0
        ufp_ui error 'doctor takes no arguments'
        return 2
    end

    set -l family (ufp_os_family)
    set -l backend (ufp_backend_name)

    printf '%-14s %s\n' 'ufp' (ufp_version_string)
    printf '%-14s %s\n' 'os family' $family
    printf '%-14s %s\n' 'backend' $backend
    if ufp_multi_enabled
        printf '%-14s %s\n' 'mode' 'multi'
    else
        printf '%-14s %s\n' 'mode' 'single'
    end
    printf '%-14s %s\n' 'backends' (string join ', ' -- (ufp_backends))
    printf '%-14s %s\n' 'config' $UFP_CONFIG
    printf '%-14s %s\n' 'dry-run' $UFP_DRY_RUN
    printf '%-14s %s\n' 'assume-yes' $UFP_ASSUME_YES
    printf '%-14s %s\n' 'tui' $UFP_TUI

    if command -q id; and test (id -u) = 0
        printf '%-14s %s\n' 'privileges' 'root'
    else
        printf '%-14s %s\n' 'privileges' 'user'
    end

    printf '\n%s\n' 'capabilities'
    for verb in install remove purge search info update upgrade clean autoremove orphans list owns rollback refresh
        if ufp_backend_supports $verb
            printf '  %-12s %s\n' $verb 'yes'
        else
            printf '  %-12s %s\n' $verb 'no'
        end
    end

    printf '\n%s\n' 'tools'
    for tool in sudo flatpak fwupdmgr distrobox nix nix-channel hblock brew dnf pacman apt emerge zypper apk
        if command -q $tool
            printf '  %-12s %s\n' $tool (command -s $tool)
        end
    end
    if functions -q fisher
        printf '  %-12s %s\n' fisher 'function'
    end
end
