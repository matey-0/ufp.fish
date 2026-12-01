function ufp_search_parse --description 'Normalize backend search output into records'
    set -l backend $argv[1]
    test -n "$backend"; or return 1

    switch $backend
        case arch
            set -l id ''
            set -l ver ''
            set -l origin ''
            set -l desc ''
            while read -l line
                if string match -qr '^[^/\s]+/\S+\s+\S+' -- $line
                    if test -n "$id"
                        ufp_record arch $id $ver $origin $desc
                    end
                    set id (string replace -r '^[^/]+/(\S+)\s+.*$' '$1' -- $line)
                    set ver (string replace -r '^\S+\s+(\S+).*$' '$1' -- $line)
                    set origin (string replace -r '^([^/]+)/.*$' '$1' -- $line)
                    set desc ''
                else if test -n "$id"; and string match -qr '^\s+\S' -- $line
                    set -l t (string trim -- $line)
                    if test -n "$t"
                        if test -n "$desc"
                            set desc "$desc $t"
                        else
                            set desc $t
                        end
                    end
                end
            end
            test -n "$id"; and ufp_record arch $id $ver $origin $desc

        case debian
            set -l id ''
            set -l ver ''
            set -l origin ''
            set -l desc ''
            while read -l line
                if string match -qr '^[^/\s]+/\S+\s+\S+' -- $line
                    if test -n "$id"
                        ufp_record debian $id $ver $origin $desc
                    end
                    set id (string replace -r '^([^/]+)/.*$' '$1' -- $line)
                    set ver (string replace -r '^\S+\s+(\S+).*$' '$1' -- $line)
                    set origin (string replace -r '^[^/]+/([^,\s]+).*$' '$1' -- $line)
                    set desc ''
                else if test -n "$id"; and string match -qr '^\s+\S' -- $line
                    set -l t (string trim -- $line)
                    if test -n "$t"
                        if test -n "$desc"
                            set desc "$desc $t"
                        else
                            set desc $t
                        end
                    end
                end
            end
            test -n "$id"; and ufp_record debian $id $ver $origin $desc

        case fedora
            while read -l line
                set -l t (string trim -- $line)
                test -z "$t"; and continue
                string match -q '=*' -- $t; and continue
                string match -qi -- 'last metadata expiration check*' $t; and continue
                string match -qi -- 'dependencies resolved*' $t; and continue
                string match -qi -- 'installed packages*' $t; and continue
                string match -qi -- 'available packages*' $t; and continue
                if string match -qr '^\S+\s*:\s*\S' -- $t
                    set -l id (string replace -r '^([^:\s]+)\s*:.*$' '$1' -- $t)
                    set id (string replace -r '\.(x86_64|noarch|i[3-6]86|aarch64|armv7hl|ppc64le|s390x)$' '' -- $id)
                    set -l desc (string replace -r '^[^:]+:\s*' '' -- $t)
                    ufp_record fedora $id '' '' $desc
                end
            end

        case gentoo
            set -l id ''
            set -l ver ''
            set -l desc ''
            while read -l line
                if string match -qr '^\*\s+\S+/\S+' -- $line
                    if test -n "$id"
                        ufp_record gentoo $id $ver '' $desc
                    end
                    set id (string replace -r '^\*\s+(\S+).*$' '$1' -- $line)
                    set ver ''
                    set desc ''
                else if test -n "$id"
                    if string match -qr '^\s*Latest version available:\s*' -- $line
                        set ver (string replace -r '^\s*Latest version available:\s*' '' -- $line)
                    else if string match -qr '^\s*Description:\s*' -- $line
                        set desc (string replace -r '^\s*Description:\s*' '' -- $line)
                    end
                end
            end
            test -n "$id"; and ufp_record gentoo $id $ver '' $desc

        case suse
            while read -l line
                string match -q '*|*' -- $line; or continue
                set -l f (string split '|' -- $line)
                test (count $f) -ge 3; or continue
                set -l name (string trim -- $f[2])
                set -l summary (string trim -- $f[3])
                test -z "$name"; and continue
                test "$name" = Name; and continue
                string match -qr '^-+$' -- $name; and continue
                ufp_record suse $name '' '' $summary
            end

        case alpine
            while read -l line
                set -l t (string trim -- $line)
                test -z "$t"; and continue
                set -l pkg $t
                set -l desc ''
                if string match -qr '^\S+\s+-\s+.+$' -- $t
                    set pkg (string replace -r '^(\S+)\s+-\s+.*$' '$1' -- $t)
                    set desc (string replace -r '^\S+\s+-\s+(.*)$' '$1' -- $t)
                else
                    set pkg (string split ' ' -- $t)[1]
                end
                set -l id (string replace -r -- '-[0-9][^-]*-r[0-9]+$' '' $pkg)
                set -l ver (string replace -r -- '^.*-([0-9][^-]*-r[0-9]+)$' '$1' $pkg)
                if test "$id" = "$pkg"; and test "$ver" = "$pkg"
                    set ver ''
                end
                ufp_record alpine $id $ver '' $desc
            end

        case macos
            set -l section ''
            while read -l line
                set -l t (string trim -- $line)
                test -z "$t"; and continue
                if string match -qr '^==>\s*' -- $t
                    set section (string replace -r '^==>\s*' '' -- $t)
                    continue
                end
                string match -qi -- 'error:*' $t; and continue
                string match -qi -- 'warning:*' $t; and continue
                string match -qi -- 'if you meant*' $t; and continue
                ufp_record macos $t '' brew $section
            end

        case flatpak
            while read -l line
                set -l f (string split \t -- $line)
                if test (count $f) -ge 6
                    set -l name $f[1]
                    set -l desc $f[2]
                    set -l id $f[3]
                    set -l ver $f[4]
                    test "$id" = 'Application ID'; and continue
                    set -l origin (string split , -- $f[6])[1]
                    set -l text $name
                    if test -n "$name"; and test -n "$desc"
                        set text "$name — $desc"
                    else if test -z "$name"
                        set text $desc
                    end
                    ufp_record flatpak $id $ver $origin $text
                else if test (count $f) -ge 5
                    set -l id $f[1]
                    set -l name $f[2]
                    set -l ver $f[3]
                    test "$id" = application; and continue
                    set -l origin (string split , -- $f[4])[1]
                    set -l desc $f[5]
                    set -l text $name
                    if test -n "$name"; and test -n "$desc"
                        set text "$name — $desc"
                    else if test -z "$name"
                        set text $desc
                    end
                    ufp_record flatpak $id $ver $origin $text
                end
            end

        case nix
            set -l id ''
            set -l ver ''
            set -l desc ''
            while read -l line
                if string match -qr '^\*\s+\S+\s+\([^)]*\)' -- $line
                    if test -n "$id"
                        ufp_record nix $id $ver nixpkgs $desc
                    end
                    set id (string replace -r '^\*\s+(\S+)\s+\([^)]*\).*$' '$1' -- $line)
                    set ver (string replace -r '^\*\s+\S+\s+\(([^)]*)\).*$' '$1' -- $line)
                    set id (string replace -r '^legacyPackages\.[^.]+\.' '' -- $id)
                    set id (string replace -r '^nixpkgs\.' '' -- $id)
                    set desc ''
                else if string match -qr '^\*\s+\S+\s*$' -- $line
                    if test -n "$id"
                        ufp_record nix $id $ver nixpkgs $desc
                    end
                    set id (string replace -r '^\*\s+(\S+)\s*$' '$1' -- $line)
                    set id (string replace -r '^legacyPackages\.[^.]+\.' '' -- $id)
                    set id (string replace -r '^nixpkgs\.' '' -- $id)
                    set ver ''
                    set desc ''
                else if test -n "$id"
                    set -l t (string trim -- $line)
                    if test -n "$t"
                        if test -n "$desc"
                            set desc "$desc $t"
                        else
                            set desc $t
                        end
                    end
                end
            end
            test -n "$id"; and ufp_record nix $id $ver nixpkgs $desc

        case '*'
            return 1
    end
end
