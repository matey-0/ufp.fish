function ufp_extra_nix --description 'Update Nix profile packages'
    ufp_require nix; or return
    ufp_dispatch nix upgrade
end
