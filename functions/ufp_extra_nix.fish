function ufp_extra_nix --description 'Update Nix profile packages'
    ufp_require nix; or return
    if command -q nix-channel
        ufp_run --allow-fail -- nix-channel --update
    end
    ufp_run -- nix profile upgrade --all
end
