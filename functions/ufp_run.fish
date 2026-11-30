function ufp_run --description 'Run an external command with sudo, dry-run and logging'
    set -l use_sudo 0
    set -l allow_fail 0
    set -l cwd

    while test (count $argv) -gt 0
        switch $argv[1]
            case --sudo
                set use_sudo 1
                set -e argv[1]
            case --allow-fail
                set allow_fail 1
                set -e argv[1]
            case --cwd
                set cwd $argv[2]
                set -e argv[1]
                set -e argv[1]
            case --
                set -e argv[1]
                break
            case '*'
                break
        end
    end

    if test (count $argv) -eq 0
        ufp_ui error 'ufp_run: no command given'
        return 2
    end

    set -l cmd $argv
    set -l display_parts
    if test $use_sudo = 1; and test "$UFP_NO_SUDO" != 1
        set -a display_parts sudo
    end
    set -a display_parts $cmd
    set -l display (string join ' ' -- $display_parts)

    if test "$UFP_DRY_RUN" = 1
        if test "$UFP_QUIET" = 1
            printf '%s\n' "[dry-run] $display"
        else
            ufp_ui dim "[dry-run] $display"
        end
        ufp_log info "dry-run: $display"
        return 0
    end

    if test "$UFP_VERBOSE" = 1
        ufp_ui dim "-> $display"
    end
    ufp_log info "run: $display"

    if test $use_sudo = 1
        ufp_sudo; or begin
            ufp_ui error 'sudo authentication failed'
            return 4
        end
    end

    set -l previous_pwd
    if test -n "$cwd"
        set previous_pwd $PWD
        builtin cd $cwd; or return 4
    end

    if test $use_sudo = 1; and test "$UFP_NO_SUDO" != 1
        command sudo $cmd
    else
        command $cmd
    end
    set -l st $status

    if test -n "$previous_pwd"
        builtin cd $previous_pwd
    end

    ufp_log info "exit: $st ($display)"

    if test $st -ne 0; and test $allow_fail = 0
        ufp_ui error "command failed ($st): $display"
        return 4
    end
    return $st
end
