function ufp_cmd_version --description 'Show the ufp version'
    if test (count $argv) -gt 0
        ufp_ui error 'version takes no arguments'
        return 2
    end
    echo "ufp "(ufp_version_string)
end
