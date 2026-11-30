function ufp_cmd_owns --description 'Show which package owns a path'
    if test (count $argv) -eq 0
        ufp_ui error 'owns: no path given'
        return 2
    end
    ufp_require_verb owns; or return
    ufp_backend owns $argv
end
