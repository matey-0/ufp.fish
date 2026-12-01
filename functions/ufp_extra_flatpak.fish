function ufp_extra_flatpak --description 'Update Flatpak applications'
    ufp_require flatpak; or return
    ufp_dispatch flatpak upgrade
end
