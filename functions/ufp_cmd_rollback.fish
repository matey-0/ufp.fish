function ufp_cmd_rollback --description 'Undo the last package transaction'
    if test (count $argv) -gt 0
        ufp_ui error 'rollback takes no arguments'
        return 2
    end
    ufp_require_verb rollback; or return
    ufp_backend rollback
end
