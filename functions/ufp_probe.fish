function ufp_probe --description 'Probe one backend for a package and print a record'
    set -l backend $argv[1]
    set -l name $argv[2]

    test -n "$backend"; or return 1
    test -n "$name"; or return 1

    # Probing is a read-only query, but it must not run during --dry-run.
    if test "$UFP_DRY_RUN" = 1
        return 1
    end

    switch $backend
        case arch
            __ufp_probe_arch $name
        case debian
            __ufp_probe_debian $name
        case fedora
            __ufp_probe_fedora $name
        case gentoo
            __ufp_probe_gentoo $name
        case suse
            __ufp_probe_suse $name
        case alpine
            __ufp_probe_alpine $name
        case macos
            __ufp_probe_macos $name
        case flatpak
            __ufp_probe_flatpak $name
        case nix
            __ufp_probe_nix $name
        case '*'
            return 1
    end
end

function __ufp_probe_arch
    set -l name $argv[1]
    set -l out
    set -l helper
    if test "$UFP_AUR" = 1
        if command -q paru
            set helper paru
        else if command -q yay
            set helper yay
        end
    end
    if test -n "$helper"
        set out (command $helper -Si --color=never -- $name 2>/dev/null)
    else if command -q pacman
        set out (command pacman -Si -- $name 2>/dev/null)
    end
    test -n "$out"; or return 1

    set -l repo ''
    set -l pkg $name
    set -l ver ''
    set -l desc ''
    for line in $out
        if string match -qr '^Repository\s*:' -- $line
            set repo (string replace -r '^Repository\s*:\s*' '' -- $line)
        else if string match -qr '^Name\s*:' -- $line
            set pkg (string replace -r '^Name\s*:\s*' '' -- $line)
        else if string match -qr '^Version\s*:' -- $line
            set ver (string replace -r '^Version\s*:\s*' '' -- $line)
        else if string match -qr '^Description\s*:' -- $line
            set desc (string replace -r '^Description\s*:\s*' '' -- $line)
        end
    end
    test -n "$pkg"; or set pkg $name
    test -n "$repo"; or set repo repo
    ufp_record arch $pkg $ver $repo $desc
end

function __ufp_probe_debian
    set -l name $argv[1]
    command -q apt-cache; or return 1
    set -l out (command apt-cache show -- $name 2>/dev/null)
    test -n "$out"; or return 1

    set -l pkg ''
    set -l ver ''
    set -l desc ''
    for line in $out
        if test -z "$pkg"; and string match -qr '^Package\s*:' -- $line
            set pkg (string replace -r '^Package\s*:\s*' '' -- $line)
        else if test -z "$ver"; and string match -qr '^Version\s*:' -- $line
            set ver (string replace -r '^Version\s*:\s*' '' -- $line)
        else if test -z "$desc"; and string match -qr '^Description(-en)?\s*:' -- $line
            set desc (string replace -r '^Description(-en)?\s*:\s*' '' -- $line)
        end
    end
    test -n "$pkg"; or set pkg $name
    ufp_record debian $pkg $ver repo $desc
end

function __ufp_probe_fedora
    set -l name $argv[1]
    command -q dnf; or return 1
    set -l out (command dnf -q info -- $name 2>/dev/null)
    test -n "$out"; or return 1

    set -l pkg ''
    set -l ver ''
    set -l desc ''
    for line in $out
        if test -z "$pkg"; and string match -qr '^Name\s*:' -- $line
            set pkg (string replace -r '^Name\s*:\s*' '' -- $line)
        else if test -z "$ver"; and string match -qr '^Version\s*:' -- $line
            set ver (string replace -r '^Version\s*:\s*' '' -- $line)
        else if test -z "$desc"; and string match -qr '^Summary\s*:' -- $line
            set desc (string replace -r '^Summary\s*:\s*' '' -- $line)
        end
    end
    test -n "$pkg"; or set pkg $name
    ufp_record fedora $pkg $ver repo $desc
end

function __ufp_probe_gentoo
    set -l name $argv[1]
    command -q emerge; or return 1
    set -l out (command emerge --search -- $name 2>/dev/null)
    test -n "$out"; or return 1

    set -l pkg ''
    set -l ver ''
    set -l desc ''
    for line in $out
        if test -z "$pkg"; and string match -qr '^\*\s+\S+/' -- $line
            set pkg (string trim -- (string replace -r '^\*\s+' '' -- $line))
        else if test -z "$ver"; and string match -qr 'Latest version available\s*:' -- $line
            set ver (string replace -r '^.*Latest version available\s*:\s*' '' -- $line)
        else if test -z "$desc"; and string match -qr '^\s*Description\s*:' -- $line
            set desc (string replace -r '^\s*Description\s*:\s*' '' -- $line)
        end
    end
    test -n "$pkg"; or return 1
    ufp_record gentoo $pkg $ver portage $desc
end

function __ufp_probe_suse
    set -l name $argv[1]
    command -q zypper; or return 1
    set -l out (command zypper --non-interactive --quiet info -- $name 2>/dev/null)
    test -n "$out"; or return 1

    set -l pkg ''
    set -l ver ''
    set -l desc ''
    for line in $out
        if test -z "$pkg"; and string match -qr '^Name\s*:' -- $line
            set pkg (string replace -r '^Name\s*:\s*' '' -- $line)
        else if test -z "$ver"; and string match -qr '^Version\s*:' -- $line
            set ver (string replace -r '^Version\s*:\s*' '' -- $line)
        else if test -z "$desc"; and string match -qr '^Summary\s*:' -- $line
            set desc (string replace -r '^Summary\s*:\s*' '' -- $line)
        end
    end
    test -n "$pkg"; or set pkg $name
    ufp_record suse $pkg $ver repo $desc
end

function __ufp_probe_alpine
    set -l name $argv[1]
    command -q apk; or return 1
    set -l hit (command apk search -x -- $name 2>/dev/null | head -1)
    test -n "$hit"; or return 1

    set -l prefix "$name-"
    set -l ver ''
    if string match -q -- "$prefix*" $hit
        set ver (string sub -s (math (string length -- $prefix) + 1) -- $hit)
    end
    set -l desc (command apk info -d -- $name 2>/dev/null | head -1)
    ufp_record alpine $name $ver alpine $desc
end

function __ufp_probe_macos
    set -l name $argv[1]
    command -q brew; or return 1
    set -l out (command brew info -- $name 2>/dev/null)
    test -n "$out"; or return 1

    set -l ver ''
    if string match -qr 'stable\s+' -- $out[1]
        set ver (string replace -r '^.*stable\s+([^\s]+).*$' '$1' -- $out[1])
    end
    ufp_record macos $name $ver brew ''
end

function __ufp_probe_flatpak
    set -l name $argv[1]
    command -q flatpak; or return 1

    set -l scope (ufp_flatpak_scope)
    set -l remote (ufp_flatpak_remote)
    set -l lower (string lower -- $name)

    # A full application id can be asked about directly.
    if string match -q '*.*' -- $name
        set -l info (command flatpak remote-info --$scope $remote $name 2>/dev/null)
        if test -n "$info"
            set -l id $name
            set -l ver ''
            set -l title ''
            for line in $info
                set -l t (string trim -- $line)
                test -z "$t"; and continue
                if string match -qr '^ID\s*:' -- $t
                    set id (string replace -r '^ID\s*:\s*' '' -- $t)
                else if string match -qr '^Version\s*:' -- $t
                    set ver (string replace -r '^Version\s*:\s*' '' -- $t)
                else if test -z "$title"; and not string match -qr '^[A-Za-z][A-Za-z /]*:' -- $t
                    set title $t
                end
            end
            ufp_record flatpak $id $ver $remote $title
            return 0
        end
    end

    set -l hits (command flatpak search --columns=application,name,version,remotes,description $name 2>/dev/null)
    test -n "$hits"; or return 1

    set -l fallback ''
    for line in $hits
        set -l f (string split \t -- $line)
        test (count $f) -ge 5; or continue
        set -l app $f[1]
        set -l appname $f[2]
        set -l last (string replace -r '^.*\.' '' -- $app)

        if test (string lower -- $app) = $lower; or test (string lower -- $appname) = $lower
            ufp_record flatpak $app $f[3] (string split , -- $f[4])[1] $f[5]
            return 0
        end
        if test (string lower -- $last) = $lower; and test -z "$fallback"
            set fallback $line
        end
    end

    if test -n "$fallback"
        set -l f (string split \t -- $fallback)
        ufp_record flatpak $f[1] $f[3] (string split , -- $f[4])[1] $f[5]
        return 0
    end
    return 1
end

function __ufp_probe_nix
    set -l name (string replace -r '^nixpkgs#' '' -- $argv[1] | string trim -c '"')
    test -n "$name"; or return 1
    command -q nix; or return 1

    set -l out (command nix eval --raw "nixpkgs#$name" --apply 'x: "${x.name or ""}@@UFP@@${x.version or ""}@@UFP@@${x.meta.description or ""}"' 2>/dev/null)
    test -n "$out"; or return 1

    set -l f (string split '@@UFP@@' -- $out)
    set -l ver ''
    set -l desc ''
    test (count $f) -ge 2; and set ver $f[2]
    test (count $f) -ge 3; and set desc $f[3]
    ufp_record nix $name $ver nixpkgs $desc
end
