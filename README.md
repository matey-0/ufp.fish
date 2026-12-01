# ufp

**Unified Fish Packager** — one small front end for the native package managers, Flatpak, and Nix.

`ufp` detects your distribution, gives you the same verbs everywhere, and treats Flatpak and Nix as
first-class backends: `install`, `remove`, `search`, `info`, `update`, `upgrade`, `clean`,
`autoremove`, `list`, `owns`, `refresh`, `rollback`, `firmware`, and a few optional extras.

When more than one backend has a package, `ufp install` and `ufp remove` show the candidates and ask
where it should come from or go. Search, info, update, and upgrade use every available backend.

> This is ufp 2.1 — a full rewrite. The old `__ufp_*` helpers, the silent Flatpak fallback, and the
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
| Arch, CachyOS, Manjaro, EndeavourOS, Garuda, Artix, ArcoLinux | `pacman` | Uses `paru`/`yay` (including the AUR) by default when installed; `--no-aur` forces `pacman` |
| Fedora, RHEL, CentOS, Rocky, Alma, Nobara, Amazon Linux | `dnf` | |
| Debian, Ubuntu, Kali, Linux Mint, Pop!_OS, elementary, Zorin, Raspbian, Devuan, MX | `apt` | |
| Gentoo, Funtoo | `emerge` | `eclean-dist`, `qlist`, `qfile` used when installed |
| openSUSE Tumbleweed/Leap, SLES | `zypper` | `upgrade` uses `zypper dup` |
| Alpine, postmarketOS | `apk` | |
| macOS | `brew` | |
| Flatpak (any distro) | `flatpak` | First-class; system scope by default |
| Nix (any distro) | `nix` | `nix profile` against `nixpkgs` |

Detection reads `/etc/os-release` (`ID`, then `ID_LIKE`) and falls back to probing for package-manager
binaries. Derivatives of a supported family should just work. An unrecognised OS does not abort:
Flatpak and Nix remain usable on their own.

## Commands

| Command | What it does |
| --- | --- |
| `ufp install <pkg...>` | Install packages; asks which backend when several match |
| `ufp remove <pkg...>` | Remove packages from the backend that owns them; `--purge` also removes config where supported |
| `ufp search <term...>` | Search every available backend |
| `ufp info <pkg...>` | Show details from every backend that has the package |
| `ufp update [pkg...]` | Upgrade all packages on every backend, or only the named ones |
| `ufp upgrade` | Full system upgrade on every backend (no arguments) |
| `ufp clean` | Clear package caches |
| `ufp autoremove` | Remove unused dependencies |
| `ufp orphans` | List orphaned packages |
| `ufp list` | List installed packages |
| `ufp owns <path>` | Show which package owns a path |
| `ufp refresh` | Refresh package metadata only |
| `ufp rollback` | Undo the last transaction (Fedora `dnf`, Nix profile) |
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
| `--aur` | Require the AUR helper; fail if `paru`/`yay` is missing (`arch`) |
| `--no-aur` | Use `pacman` only and skip the AUR (`arch`) |
| `--flatpak` | Use the Flatpak backend |
| `-B`, `--backend NAME` | Force one backend: `auto`, `native`, `arch`, `debian`, `fedora`, `gentoo`, `suse`, `alpine`, `macos`, `flatpak`, `nix` |
| `--extras` | Run the configured extras after `upgrade` |
| `--` | Stop option parsing (package names starting with `-`) |
| `-h`, `--help` | Help |
| `-v`, `--version` | Version |

Short aliases kept from 1.x: `-i install`, `-r remove`, `-s search`, `-q info`, `-u update`,
`-U upgrade`, `-l list`, `-c clean`. Niche operations (`rollback`, `firmware`, `doctor`,
`self-update`, `orphans`, `owns`, `refresh`) are long-only.

## Examples

```fish
ufp install neovim ripgrep     # prompts if more than one backend has it
ufp remove --purge old-app
ufp search ripgrep             # native + Flatpak + Nix
ufp info neovim                # every backend that has it
ufp update                     # upgrade everything, everywhere
ufp update neovim              # upgrade just neovim
ufp upgrade                    # full system upgrade on every backend
ufp upgrade --extras           # full upgrade, then configured extras
ufp --dry-run upgrade          # show exactly what would run
ufp --yes upgrade              # non-interactive, first backend wins
ufp install some-aur-pkg      # Arch: paru/yay (AUR) when installed
ufp --no-aur install neovim   # Arch: force pacman only
ufp -B nix install ripgrep     # force the Nix backend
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
| `nix` | `nix-channel --update` (when available) + `nix profile upgrade --impure --all` |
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
# set -g UFP_BACKEND flatpak      # force one backend
set -g UFP_PRIORITY 'native flatpak nix'  # menu order / non-interactive choice
# set -g UFP_BACKENDS 'flatpak nix'       # only consider these backends
set -g UFP_PROMPT auto            # auto | always | never
set -g UFP_FLATPAK_SCOPE system   # system | user
set -g UFP_AUR 1                  # Arch: use paru/yay (and the AUR) when installed
```

When `UFP_PROMPT` is `auto`, ufp prompts only on a TTY and only when more than one backend has the
package. Non-interactive runs (pipes, CI, `--yes`) pick the first backend in `UFP_PRIORITY` and say
which one they used.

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
`ufp_cmd_<command>`. In single-backend mode a command checks a capability list exposed by the active
backend, then calls `ufp_backend_<family>`, which implements a fixed set of verbs.

In multi-backend mode (`UFP_BACKEND` empty or `auto`), commands ask `ufp_backends` which adapters are
available, probe each with `ufp_probe`/`ufp_owned`, and either pick the only match silently or call
`ufp_choose` for a numbered menu. The chosen records are grouped by backend and dispatched. Every
external mutation goes through `ufp_run`, which handles `sudo` caching, `--dry-run`, logging, and
real exit-status propagation.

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

The old `-B native|flatpak|nix` escape hatch now exists as `-B`/`--backend`. Flatpak and Nix are no
longer hidden extras: they are probed alongside the native manager and appear in the install/remove
menu.

## License

GPL-2.0. See [LICENSE](LICENSE).
