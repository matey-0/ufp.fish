function ufp_extra_flatpak --description 'Update Flatpak applications'
    ufp_require flatpak; or return
    ufp_run -- flatpak update (ufp_yes_flag -y)
end
