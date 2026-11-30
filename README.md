# ufp

**Unified Fish Packager** — one small front end for the native package managers on Linux and macOS.

`ufp` detects your distribution, picks the right backend, and gives you the same verbs everywhere:
`install`, `remove`, `search`, `info`, `update`, `upgrade`, `clean`, `autoremove`, `list`, `owns`,
`refresh`, `rollback`, `firmware`, and a few optional extras.

> This is ufp 2.0 — a full rewrite. The old `__ufp_*` helpers, the silent Flatpak fallback, and the
> git-repo updater are gone. See [Migrating from 1.x](#migrating-from-1x).

## Install

```fish
fisher install matey-0/ufp.fish
```

Requires the [Fish shell](https://fishshell.com/) (3.4+) and Fisher. No other runtime dependencies:
each backend simply calls the package manager that is already on your system.

## Supported systems

| System | Backend | Notes |
| --- | --- | --- |
| Arch, CachyOS, Manjaro, EndeavourOS, Garuda, Artix, ArcoLinux | `pacman` | `--aur` uses `paru`/`yay` for install/update/upgrade (opt-in) |
| Fedora, RHEL, CentOS, Rocky, Alma, Nobara, Amazon Linux | `dnf` | |
| Debian, Ubuntu, Kali, Linux Mint, Pop!_OS, elementary, Zorin, Raspbian, Devuan, MX | `apt` | |
| Gentoo, Funtoo | `emerge` | `eclean-dist`, `qlist`, `qfile` used when installed |
| openSUSE Tumbleweed/Leap, SLES | `zypper` | `upgrade` uses `zypper dup` |
| Alpine, postmarketOS | `apk` | |
| macOS | `brew` | |
| Flatpak (any distro) | `flatpak` | Explicit only: `--flatpak` or `--backend flatpak` |

Detection reads `/etc/os-release` (`ID`, then `ID_LIKE`) and falls back to probing for package-manager
binaries. Derivatives of a supported family should just work.

## Commands

| Command | What it does |
| --- | --- |
| `ufp install <pkg...>` | Install packages |
| `ufp remove <pkg...>` | Remove packages; `--purge` also removes config where supported |
| `ufp search <term...>` | Search the active backend |
| `ufp info <pkg...>` | Show package details |
| `ufp update [pkg...]` | Refresh metadata and upgrade all packages, or only the named ones |
| `ufp upgrade` | Full system upgrade (no arguments) |
| `ufp clean` | Clear package caches |
| `ufp autoremove` | Remove unused dependencies |
| `ufp orphans` | List orphaned packages |
| `ufp list` | List installed packages |
| `ufp owns <path>` | Show which package owns a path |
| `ufp refresh` | Refresh package metadata only |
| `ufp rollback` | Undo the last transaction (Fedora today) |
| `ufp firmware` | Update firmware with `fwupdmgr` |
| `ufp extras [name\|--all]` | List or run optional extras |
| `ufp doctor` | Show detected OS, backend, capabilities, and available tools |
| `ufp self-update` | Update ufp itself with Fisher |
| `ufp help [command]` | Help |
| `ufp version` | Version |

## Options

| Option | Meaning |
| --- | --- |
| `-y`, `--yes` | Assume yes / non-interactive |
| `-n`, `--dry-run` | Print the commands that would run; execute nothing |
| `--verbose` | Print each command as it runs |
| `--quiet` | Suppress ufp's own status output (errors still print) |
| `--no-sudo` | Never invoke `sudo` |
| `--purge` | Remove configuration files too (`remove`) |
| `--aur` | Use the AUR helper for installs/updates (`arch`) |
| `--flatpak` | Use the Flatpak backend |
| `--backend NAME` | Override detection: `arch`, `debian`, `fedora`, `gentoo`, `suse`, `alpine`, `macos`, `flatpak` |
| `--extras` | Run the configured extras after `upgrade` |
| `--` | Stop option parsing (package names starting with `-`) |
| `-h`, `--help` | Help |
| `-v`, `--version` | Version |

Short aliases kept from 1.x: `-i install`, `-r remove`, `-s search`, `-q info`, `-u update`,
`-U upgrade`, `-l list`, `-c clean`. Niche operations (`rollback`, `firmware`, `doctor`,
`self-update`, `orphans`, `owns`, `refresh`) are long-only.

## Examples

```fish
ufp install neovim ripgrep
ufp remove --purge old-app
ufp search ripgrep
ufp info neovim
ufp update                     # refresh + upgrade everything
ufp update neovim              # upgrade just neovim
ufp upgrade                    # full system upgrade
ufp upgrade --extras           # full upgrade, then configured extras
ufp --dry-run upgrade          # show exactly what would run
ufp --yes upgrade              # non-interactive
ufp --aur install some-aur-pkg # Arch: use paru/yay
ufp --backend flatpak install org.example.App
ufp extras --all
ufp doctor
```

## Extras

Extras are opt-in and never run implicitly (except with `ufp upgrade --extras`):

| Extra | Action |
| --- | --- |
| `distrobox` | Enter every distrobox and run `ufp update` inside it |
| `flatpak` | `flatpak update` |
| `nix` | `nix-channel --update` (when available) + `nix profile upgrade --all` |
| `hblock` | `hblock -S <list>` to refresh filter lists |
| `fisher` | `fisher update` |

List what is available with `ufp extras`; run one with `ufp extras flatpak`; run the configured set
with `ufp extras --all`.

The old git-repo updater was removed — it was not package management, it prompted interactively, and
it broke non-interactive `-U` runs. Keep it in a separate plugin if you still want it.

## Configuration

`ufp` sources `~/.config/fish/ufp/config.fish` (or `$UFP_CONFIG`) once per shell. Command-line flags
always win over config values.

```fish
# ~/.config/fish/ufp/config.fish
set -g UFP_ASSUME_YES 0
set -g UFP_COLOR auto          # auto | always | never
set -g UFP_LOG_LEVEL info      # info | error | off
set -g UFP_EXTRAS distrobox flatpak nix hblock fisher
set -g UFP_HBLOCK_LIST $HOME/.config/hblock/deny.list
# set -g UFP_BACKEND flatpak   # force a backend
```

Logs are appended to `$XDG_STATE_HOME/ufp/ufp.log` (default `~/.local/state/ufp/ufp.log`).

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success |
| `1` | One or more extras failed |
| `2` | Usage error (unknown command/option, missing arguments) |
| `3` | Unsupported operation, unknown backend, or missing tool |
| `4` | An external command failed |

## How it works

`ufp` is a thin dispatcher: it parses global options, resolves a command, and calls
`ufp_cmd_<command>`. Commands check a capability list exposed by the active backend, then call
`ufp_backend_<family>`, which implements a fixed set of verbs. Every external command goes through
`ufp_run`, which handles `sudo` caching, `--dry-run`, logging, and real exit-status propagation.

See [ARCHITECTURE.md](ARCHITECTURE.md) for the backend contract and how to add a distribution.

## Development

```fish
# Syntax check every file
find functions conf.d completions tests -name '*.fish' -print0 | xargs -0 -n1 fish --no-execute

# Run the test suite (no root, no network, no package operations)
fish tests/run.fish
```

The tests use `--dry-run` plus an isolated `PATH` to assert the exact argv each backend would run.
Real package operations still deserve a manual check on each distribution.

## Migrating from 1.x

| 1.x | 2.x |
| --- | --- |
| `ufp -i` | `ufp install` (or `ufp -i`) |
| `ufp -r` | `ufp remove` (or `ufp -r`) |
| `ufp -s` | `ufp search` (or `ufp -s`) |
| `ufp -q` | `ufp info` (or `ufp -q`) |
| `ufp -u` | `ufp update` (or `ufp -u`) |
| `ufp -U` | `ufp upgrade` (or `ufp -U`); add `--extras` for the old extras chain |
| `ufp -m` | `ufp firmware` |
| `ufp -b` | `ufp rollback` |
| `ufp -p` (never implemented) | `ufp refresh` |
| `ufp -U` repo updater | removed |

## License

GPL-2.0. See [LICENSE](LICENSE).
