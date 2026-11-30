function ufp_log --description 'Append a line to the ufp state log'
    set -l level $argv[1]
    set -l msg ''
    if test (count $argv) -gt 1
        set msg (string join ' ' -- $argv[2..-1])
    end

    if test "$UFP_LOG_LEVEL" = off
        return 0
    end
    if test "$UFP_LOG_LEVEL" = error; and test "$level" != error
        return 0
    end
    if not command -q mkdir; or not command -q dirname; or not command -q date
        return 0
    end

    set -l dir $XDG_STATE_HOME
    test -n "$dir"; or set dir $HOME/.local/state
    set -l file $dir/ufp/ufp.log
    command mkdir -p (dirname $file) 2>/dev/null
    or return 0
    set -l stamp (date '+%Y-%m-%dT%H:%M:%S' 2>/dev/null)
    printf '%s [%s] %s\n' "$stamp" "$level" "$msg" >>$file 2>/dev/null
    return 0
end
