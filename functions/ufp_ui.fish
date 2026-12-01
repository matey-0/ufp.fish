function ufp_ui --description 'Print a styled ufp message'
    set -l kind $argv[1]
    set -l text ''
    if test (count $argv) -gt 1
        set text (string join ' ' -- $argv[2..-1])
    end

    if test "$UFP_QUIET" = 1; and contains -- $kind info step success dim
        return 0
    end

    set -l color normal
    switch $kind
        case error
            set color red
        case warn
            set color yellow
        case info
            set color cyan
        case success
            set color green
        case step
            set color magenta
        case dim
            set color ''
    end

    set -l fd 1
    if contains -- $kind error warn
        set fd 2
    end

    set -l enabled 0
    switch "$UFP_COLOR"
        case never
            set enabled 0
        case always
            set enabled 1
        case '*'
            if test -t $fd
                set enabled 1
            end
    end

    set -l open ''
    set -l close ''
    if test $enabled = 1
        if test "$kind" = dim
            set open (set_color --dim)
        else
            set open (set_color $color)
        end
        set close (set_color normal)
    end

    if test $fd = 2
        printf '%s%s%s\n' $open "$text" $close >&2
    else
        printf '%s%s%s\n' $open "$text" $close
    end
end
