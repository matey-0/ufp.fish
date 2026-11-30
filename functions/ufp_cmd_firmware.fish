function ufp_cmd_firmware --description 'Update firmware with fwupdmgr'
    if test (count $argv) -gt 0
        ufp_ui error 'firmware takes no arguments'
        return 2
    end
    if test (ufp_os_family) = macos
        ufp_ui error 'fwupdmgr firmware updates are not available on macOS'
        return 3
    end
    ufp_require fwupdmgr 'install fwupd'; or return
    ufp_run -- fwupdmgr refresh --force; or return
    ufp_run -- fwupdmgr get-updates; or return
    ufp_run -- fwupdmgr update (ufp_yes_flag -y)
end
