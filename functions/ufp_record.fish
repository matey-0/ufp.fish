function ufp_record --description 'Emit a tab-separated backend record'
    set -l backend $argv[1]
    set -l id $argv[2]
    set -l ver ''
    set -l origin ''
    set -l desc ''

    test (count $argv) -ge 3; and set ver $argv[3]
    test (count $argv) -ge 4; and set origin $argv[4]
    test (count $argv) -ge 5; and set desc $argv[5]

    test -n "$backend"; or return 1
    test -n "$id"; or return 1

    set -l tab (printf '\t')
    set -l nl (printf '\n')
    set id (string replace -a -- $tab ' ' $id)
    set id (string replace -a -- $nl ' ' $id)
    set ver (string replace -a -- $tab ' ' $ver)
    set ver (string replace -a -- $nl ' ' $ver)
    set origin (string replace -a -- $tab ' ' $origin)
    set origin (string replace -a -- $nl ' ' $origin)
    set desc (string replace -a -- $tab ' ' $desc)
    set desc (string replace -a -- $nl ' ' $desc)

    printf '%s\t%s\t%s\t%s\t%s\n' $backend $id $ver $origin $desc
end
