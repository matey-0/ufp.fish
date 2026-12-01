function ufp_backend_alpine --description 'Alpine backend (apk)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade list owns refresh

        case install
            ufp_run --sudo -- apk add $args

        case remove
            ufp_run --sudo -- apk del $args

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- apk search $args

        case info
            ufp_run -- apk info -a $args

        case update
            if test (count $args) -gt 0
                ufp_run --sudo -- apk upgrade $args
            else
                ufp_run --sudo -- apk update; or return
                ufp_run --sudo -- apk upgrade
            end

        case upgrade
            ufp_run --sudo -- apk update; or return
            ufp_run --sudo -- apk upgrade

        case list
            ufp_run -- apk info

        case owns
            ufp_run -- apk info --who-owns $args

        case refresh
            ufp_run --sudo -- apk update

        case '*'
            ufp_ui error "alpine backend: unknown verb '$verb'"
            return 3
    end
end
