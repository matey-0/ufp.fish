function ufp_cmd_update --description 'Refresh metadata and upgrade all or named packages'
    ufp_require_verb update; or return
    ufp_backend update $argv
end
