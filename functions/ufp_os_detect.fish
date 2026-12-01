function ufp_os_detect --description 'Detect the OS family'
    set -l kernel
    if command -q uname
        set kernel (uname 2>/dev/null)
    end
    if test "$kernel" = Darwin
        echo macos
        return 0
    end

    set -l id
    set -l like
    if test -r /etc/os-release; and command -q cat
        for line in (cat /etc/os-release)
            switch $line
                case 'ID=*'
                    set id (string replace -r '^ID=' '' -- $line | string trim -c '"')
                case 'ID_LIKE=*'
                    set like (string replace -r '^ID_LIKE=' '' -- $line | string trim -c '"')
            end
        end
    end

    test -n "$id"; and set id (string lower -- $id)
    test -n "$like"; and set like (string lower -- $like)

    set -l candidates $id
    if test -n "$like"
        set -a candidates (string split ' ' -- $like)
    end

    for candidate in $candidates
        switch $candidate
            case arch cachyos manjaro endeavouros garuda artix arcolinux
                echo arch; return 0
            case debian ubuntu kali linuxmint pop elementary zorin raspbian devuan mx
                echo debian; return 0
            case fedora rhel centos rocky almalinux alma nobara amzn
                echo fedora; return 0
            case gentoo funtoo
                echo gentoo; return 0
            case opensuse-tumbleweed opensuse-leap opensuse suse sled sles
                echo suse; return 0
            case alpine postmarketos
                echo alpine; return 0
        end
    end

    for pair in 'dnf:fedora' 'pacman:arch' 'apt:debian' 'emerge:gentoo' 'zypper:suse' 'apk:alpine' 'brew:macos'
        set -l parts (string split ':' -- $pair)
        if command -q $parts[1]
            echo $parts[2]
            return 0
        end
    end

    echo unknown
    return 1
end
