function ufp_resolve_command --description 'Resolve command aliases'
    switch $argv[1]
        case install i
            echo install
        case remove rm uninstall r
            echo remove
        case search find s
            echo search
        case info show q
            echo info
        case update up u
            echo update
        case upgrade U
            echo upgrade
        case list ls l
            echo list
        case clean c
            echo clean
        case self-update
            echo self_update
        case help h
            echo help
        case version v
            echo version
        case '*'
            echo $argv[1]
    end
end
