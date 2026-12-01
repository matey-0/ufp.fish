function ufp_run --description 'Run an external command with sudo, dry-run and logging'
    set -l use_sudo 0
    set -l allow_fail 0
    set -l capture_stderr 0
    set -l fail_msg
    set -l cwd

    while test (count $argv) -gt 0
        switch $argv[1]
            case --sudo
                set use_sudo 1
                set -e argv[1]
            case --allow-fail
                set allow_fail 1
                set -e argv[1]
            case --capture-stderr
                set capture_stderr 1
                set -e argv[1]
            case --fail-msg
                set fail_msg $argv[2]
                set -e argv[1]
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

    set -l errfile
    if test $capture_stderr = 1; and command -q mktemp
        set errfile (command mktemp 2>/dev/null)
    end

    if test $use_sudo = 1; and test "$UFP_NO_SUDO" != 1
        if test -n "$errfile"
            command sudo $cmd 2>$errfile
        else
            command sudo $cmd
        end
    else
        if test -n "$errfile"
            command $cmd 2>$errfile
        else
            command $cmd
        end
    end
    set -l st $status

    set -l stderr_text ''
    if test -n "$errfile"
        set stderr_text (string collect <$errfile)
        command rm -f $errfile 2>/dev/null
    end

    if test -n "$previous_pwd"
        builtin cd $previous_pwd
    end

    ufp_log info "exit: $st ($display)"

    if test -n "$stderr_text"
        printf '%s\n' "$stderr_text" >&2
    end

    if test $st -ne 0; and test $allow_fail = 0
        if test $capture_stderr = 1; and test -z "$stderr_text"; and test -n "$fail_msg"
            ufp_ui error "$fail_msg"
        end
        return 4
    end
    return $st
end
