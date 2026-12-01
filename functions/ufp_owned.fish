function ufp_owned --description 'Check whether a backend has a package installed'
    set -l backend $argv[1]
    set -l name $argv[2]

    test -n "$backend"; or return 1
    test -n "$name"; or return 1

    # Installed-state checks are read-only, but stay offline during --dry-run.
    if test "$UFP_DRY_RUN" = 1
        return 1
    end

    switch $backend
        case arch
            command -q pacman; or return 1
            set -l out (command pacman -Q -- $name 2>/dev/null)
            test -n "$out"; or return 1
            set -l f (string split ' ' -- $out)
            ufp_record arch $f[1] $f[2] installed ''

        case debian
            command -q dpkg-query; or return 1
            set -l ver (command dpkg-query -W -f='${Version}' -- $name 2>/dev/null)
            test -n "$ver"; or return 1
            ufp_record debian $name $ver installed ''

        case fedora
            command -q rpm; or return 1
            set -l ver (command rpm -q --qf '%{VERSION}-%{RELEASE}' -- $name 2>/dev/null)
            test -n "$ver"; or return 1
            ufp_record fedora $name $ver installed ''

        case suse
            command -q rpm; or return 1
            set -l ver (command rpm -q --qf '%{VERSION}-%{RELEASE}' -- $name 2>/dev/null)
            test -n "$ver"; or return 1
            ufp_record suse $name $ver installed ''

        case gentoo
            command -q qlist; or return 1
            set -l out (command qlist -Iv -- $name 2>/dev/null | head -1)
            test -n "$out"; or return 1
            set -l f (string split ' ' -- $out)
            ufp_record gentoo $f[1] $f[2] installed ''

        case alpine
            command -q apk; or return 1
            command apk info -e -- $name >/dev/null 2>&1; or return 1
            ufp_record alpine $name '' installed ''

        case macos
            command -q brew; or return 1
            set -l out (command brew list --versions -- $name 2>/dev/null)
            test -n "$out"; or return 1
            set -l f (string split ' ' -- $out)
            ufp_record macos $f[1] $f[2] installed ''

        case flatpak
            command -q flatpak; or return 1
            set -l list (command flatpak list --app --columns=application,version,installation 2>/dev/null)
            test -n "$list"; or return 1
            set -l lower (string lower -- $name)
            for line in $list
                set -l f (string split \t -- $line)
                set -l app $f[1]
                set -l last (string replace -r '^.*\.' '' -- $app)
                if test (string lower -- $app) = $lower; or test (string lower -- $last) = $lower
                    ufp_record flatpak $app $f[2] $f[3] ''
                    return 0
                end
            end
            return 1

        case nix
            command -q nix; or return 1
            set -l entries (__ufp_nix_entries)
            test -n "$entries"; or return 1
            for entry in $entries
                set -l f (string split \t -- $entry)
                if test "$f[1]" = "$name"
                    ufp_record nix $f[1] $f[2] profile ''
                    return 0
                end
            end
            return 1

        case '*'
            return 1
    end
end

function __ufp_nix_entries
    set -l text (command nix profile list 2>/dev/null)
    test -n "$text"; or return 1

    set -l name ''
    set -l store_path ''
    for line in $text
        set -l t (string replace -r '^\s+' '' -- $line)
        if test -z "$t"
            if test -n "$name"
                printf '%s\t%s\n' $name (__ufp_nix_version $store_path)
            end
            set name ''
            set store_path ''
            continue
        end
        if string match -qr '^Name\s*:' -- $t
            set name (string trim -- (string replace -r '^Name\s*:\s*' '' -- $t))
        else if string match -qr '^Flake attribute\s*:' -- $t; and test -z "$name"
            set -l attr (string trim -- (string replace -r '^Flake attribute\s*:\s*' '' -- $t))
            set name (string replace -r '^.*\.' '' -- $attr)
        else if string match -qr '^Store paths?\s*:' -- $t
            set -l paths (string trim -- (string replace -r '^Store paths?\s*:\s*' '' -- $t))
            set store_path (string split ' ' -- $paths)[1]
        end
    end
    if test -n "$name"
        printf '%s\t%s\n' $name (__ufp_nix_version $store_path)
    end
end

function __ufp_nix_version
    set -l path $argv[1]
    test -n "$path"; or return 0

    set -l base (basename -- $path)
    set base (string replace -r '^[a-z0-9]{32}-' '' -- $base)
    while string match -qr -- '-(bin|man|dev|doc|out|lib|info|static)$' $base
        set base (string replace -r -- '-(bin|man|dev|doc|out|lib|info|static)$' '' -- $base)
    end

    set -l ver (string replace -r '^.*-([0-9][^-]*)$' '$1' -- $base)
    if test "$ver" != "$base"
        echo $ver
    end
end
