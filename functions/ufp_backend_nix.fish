function ufp_backend_nix --description 'Nix profile backend'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove search info update upgrade list rollback

        case install
            if test (count $args) -eq 0
                return 2
            end
            set -l refs
            for a in $args
                if string match -q 'nixpkgs#*' -- $a
                    set -a refs $a
                else
                    set -a refs "nixpkgs#$a"
                end
            end
            ufp_run -- nix profile install --impure $refs

        case remove
            for a in $args
                ufp_run -- nix profile remove -- $a; or return
            end

        case search
            ufp_run --capture-stderr --fail-msg 'no results' -- nix search nixpkgs $args

        case info
            for a in $args
                set -l name (string replace -r '^nixpkgs#' '' -- $a | string trim -c '"')
                ufp_run -- nix eval --raw "nixpkgs#$name" --apply 'x: "Name: ${x.name or ""}\nVersion: ${x.version or ""}\nDescription: ${x.meta.description or ""}\n"'
            end

        case update
            if test (count $args) -gt 0
                set -l names
                for a in $args
                    set -a names (string replace -r '^nixpkgs#' '' -- $a | string trim -c '"')
                end
                ufp_run -- nix profile upgrade --impure $names
            else
                if command -q nix-channel
                    ufp_run --allow-fail -- nix-channel --update
                end
                ufp_run -- nix profile upgrade --impure --all
            end

        case upgrade
            if command -q nix-channel
                ufp_run --allow-fail -- nix-channel --update
            end
            ufp_run -- nix profile upgrade --impure --all

        case list
            ufp_run -- nix profile list

        case rollback
            ufp_run -- nix profile rollback

        case '*'
            ufp_ui error "nix backend: unknown verb '$verb'"
            return 3
    end
end
