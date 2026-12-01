function ufp_record_field --description 'Print one field from a backend record'
    set -l record $argv[1]
    set -l index $argv[2]
    set -l fields (string split \t -- $record)

    test (count $fields) -ge $index; or return 1
    echo $fields[$index]
end
