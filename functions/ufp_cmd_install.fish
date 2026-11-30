function ufp_cmd_install --description 'Install packages'
    if test (count $argv) -eq 0
        ufp_ui error 'install: no packages given'
        return 2
    end
    ufp_require_verb install; or return
    ufp_backend install $argv
end
