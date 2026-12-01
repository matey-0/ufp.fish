function ufp_cmd_rollback --description 'Undo the last package transaction'
    if test (count $argv) -gt 0
        ufp_ui error 'rollback takes no arguments'
        return 2
    end

    if not ufp_multi_enabled
        ufp_require_verb rollback; or return
        ufp_backend rollback
        return
    end

    set -l candidates
    for backend in (ufp_backends)
        if ufp_backend_supports_named $backend rollback
            set -a candidates $backend
        end
    end

    if test (count $candidates) -eq 0
        ufp_ui error 'no backend supports rollback'
        return 3
    end

    if test (count $candidates) -eq 1
        ufp_dispatch $candidates[1] rollback
        return
    end

    set -l records
    for backend in $candidates
        set -a records (ufp_record $backend $backend '' '' '')
    end
    set -l chosen (ufp_choose rollback rollback $records)
    test -n "$chosen"; or return 1
    ufp_dispatch (ufp_record_field $chosen 1) rollback
end
