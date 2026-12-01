# ufp

A small fish wrapper around my system's package managers. It gives the same commands on every
distro I use, and can also install from Flatpak and Nix. I use it; that's about the extent of it.  

Original v1.0.0 was coded by myself, version 2.0+ is mostly `vibecoded` using DeepSeek v4.1 flash via opencode.  

## Install

Requires [fish](https://fishshell.com/) 3.4+ and Fisher.

```fish
fisher install matey-0/ufp.fish
```

## Usage

```fish
ufp install neovim
ufp remove old-app
ufp search ripgrep
ufp --tui install neovim   # choose a backend first
ufp info neovim
ufp update           # upgrade everything
ufp upgrade          # full system upgrade
ufp doctor           # show what was detected
```

If more than one backend has a package, `install` and `remove` ask which one to use.

## Supported

- Arch and derivatives: pacman, or paru/yay when installed
- Fedora / RHEL family: dnf
- Debian / Ubuntu family: apt
- Gentoo: emerge
- openSUSE: zypper
- Alpine: apk
- macOS: brew
- Flatpak and Nix, on any distro

Detection reads `/etc/os-release` and falls back to looking for package manager binaries. If your
distro isn't recognised, Flatpak and Nix still work.

## Docs

- [REFERENCE.md](REFERENCE.md) — commands, options, config, exit codes, and the 1.x migration table
- [ARCHITECTURE.md](ARCHITECTURE.md) — how it works and how to add a distro

## License

GPL-2.0. See [LICENSE](LICENSE).
