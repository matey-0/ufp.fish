# Architecture

## Goals

- One command surface across package managers.
- No hidden fallbacks: a failed native install does not silently become a Flatpak install.
- Real exit codes. A failed upgrade must not return `0`.
- No side effects when a plugin file is sourced.
- Everything testable without root, a network, or touching the system.

## Layers

```
ufp.fish                 global option parsing, command resolution
  └─ ufp_cmd_*.fish      one function per command; validates arguments
       ├─ ufp_backends   available adapters, in UFP_PRIORITY order
       ├─ ufp_probe      does this backend have the package?
       ├─ ufp_owned      is this package installed here?
       ├─ ufp_choose     numbered menu / non-interactive priority pick
       └─ ufp_backend_*  one function per family; implements the verbs
            └─ ufp_run   sudo, dry-run, logging, status propagation
```

Core helpers:

| Function | Responsibility |
| --- | --- |
| `ufp_config_load` | Sources `$UFP_CONFIG` once and records config defaults |
| `ufp_os_detect` / `ufp_os_family` | `/etc/os-release` + `ID_LIKE` + binary probing |
| `ufp_backend_name` | Active backend (`$UFP_BACKEND` override or detected family) |
| `ufp_backend` | Dispatches `<verb> [args...]` to `ufp_backend_<name>` |
| `ufp_dispatch` | Dispatches a verb to an explicitly named backend |
| `ufp_backend_supports` / `ufp_backend_supports_named` | Capability checks |
| `ufp_multi_enabled` | True when no single backend is forced |
| `ufp_backends` | Available adapters in `UFP_PRIORITY` order |
| `ufp_probe` / `ufp_owned` | Read-only package/ownership probes |
| `ufp_candidates` | Probe every available backend and collect records |
| `ufp_choose` | Numbered menu; silent when one match; priority when non-interactive |
| `ufp_record` | Tab-separated `backend<TAB>id<TAB>version<TAB>origin<TAB>description` |
| `ufp_search_parse` / `ufp_search_records` / `ufp_search_render` / `ufp_search_backend` / `ufp_truncate` | Normalize search output and render it as a compact table |
| `ufp_tui_pick` / `ufp_tui_search` / `ufp_tui_install` | Opt-in backend-first interactive flow |
| `ufp_flatpak_scope` / `ufp_flatpak_remote` / `ufp_flatpak_ensure_remote` | Flatpak installation handling |
| `ufp_require_verb` | Fails with exit 3 if the verb is unsupported |
| `ufp_run` | The only place external commands are executed (except read-only probes) |
| `ufp_sudo` | Caches `sudo -v` once per invocation; honours `--no-sudo` and root |
| `ufp_ui` / `ufp_log` | Styled output and `$XDG_STATE_HOME/ufp/ufp.log` |
| `ufp_yes_flag` | Emits a backend-specific yes flag only when `--yes` is set |

## Backend contract

Each file `functions/ufp_backend_<family>.fish` defines exactly one function,
`ufp_backend_<family>`, with this shape:

```fish
function ufp_backend_arch --description 'Arch Linux backend (pacman + optional AUR helper)'
    set -l verb $argv[1]
    set -l args $argv[2..-1]

    switch $verb
        case capabilities
            echo install remove purge search info update upgrade clean autoremove orphans list owns refresh
        case install
            ufp_run --sudo -- pacman -S --needed (ufp_yes_flag --noconfirm) $args
        # ...
        case '*'
            ufp_ui error "arch backend: unknown verb '$verb'"
            return 3
    end
end
```

Rules:

1. `capabilities` prints a space-separated list of supported verbs.
2. Every external command goes through `ufp_run` (never call `sudo` or the package manager directly).
3. Return the status from `ufp_run`; use `or return` when a step is mandatory.
4. Do not prompt directly. Use `ufp_yes_flag` for the backend's non-interactive flag.
5. Do not implement fallbacks that change the package manager. If an operation is unsupported,
   omit it from `capabilities` and let `ufp_require_verb` return exit 3.
6. Read-only probes (`ufp_probe`, `ufp_owned`) may call `command` directly because they must capture
   output. They never mutate anything and return early under `--dry-run`.

### Verbs

| Verb | Arguments | Typical command |
| --- | --- | --- |
| `capabilities` | — | `echo install remove ...` |
| `install` | packages | `pacman -S`, `apt install`, `dnf install`, `brew install` |
| `remove` | packages | `pacman -Rs`, `apt remove`, `dnf remove` |
| `purge` | packages | `pacman -Rns`, `apt purge` (optional) |
| `search` | terms | `pacman -Ss`, `apt search`, `dnf search` |
| `info` | packages | `pacman -Qi/-Si`, `apt show`, `dnf info` |
| `update` | optional packages | upgrade all, or only the named packages |
| `upgrade` | — | full system upgrade (`zypper dup`, `apt full-upgrade`, ...) |
| `clean` | — | clear caches |
| `autoremove` | — | remove unused dependencies |
| `orphans` | — | list orphans |
| `list` | — | list installed packages |
| `owns` | paths | `pacman -Qo`, `dpkg -S`, `rpm -qf` |
| `refresh` | — | refresh metadata only |
| `rollback` | — | undo last transaction (Fedora) |

A backend may omit any verb it cannot implement. Commands ask
`ufp_backend_supports <verb>` before dispatching.

## Multi-backend resolution

Commands run in one of two modes:

- **Single** — `UFP_BACKEND` names a backend (or `--backend`/`--flatpak` does). The command checks
  `ufp_backend_supports` and dispatches straight to `ufp_backend_<name>`. This is the path the
  existing dry-run tests exercise.
- **Multi** — `UFP_BACKEND` is empty or `auto` (the default). The command asks `ufp_backends` for the
  available adapters, then:

  | Command | Behaviour |
  | --- | --- |
  | `install` / `remove` | probe every backend, then `ufp_choose` per package |
  | `search` / `info` | query every backend |
  | `update [pkg...]` | no args: every backend; named: resolve ownership first |
  | `upgrade` | every backend |
  | `rollback` | every backend that advertises `rollback` |

`ufp_choose` returns the only record without prompting. With several records it prints a numbered
menu (`i` shows backend info, `q` aborts). On a non-TTY, with `UFP_PROMPT=never`, or with `--yes`,
it takes the first record (the `UFP_PRIORITY` order) and prints which one it used.

`search` captures each backend's stdout and stderr separately. stdout is normalized into records by
`ufp_search_parse` and rendered by `ufp_search_render` as one colourised table with
`Package`, `Version`, `Source`, `Repo`, and `Description` columns; successful stderr diagnostics
(Nix evaluation warnings, metadata refresh chatter) are hidden unless `--verbose` is set. Results are
capped at `UFP_SEARCH_LIMIT` per backend (default 25; `0` shows all). A backend that finds no matches
is not treated as a failure in multi-backend mode.

`--tui` (or `UFP_TUI=1`) switches `install` and `search` to a backend-first flow. `ufp_tui_pick`
draws a short single-key menu (`j`/`k`, digits, Enter, `q`); it falls back to a numbered prompt when
stdin or stdout is not a terminal. `ufp_tui_search` and `ufp_tui_install` search or probe the chosen
backend first, then offer the remaining backends if it has no match. The TUI is skipped for dry-run,
`--yes`, forced single-backend runs, and non-interactive shells, so scripts keep the old behavior.

Probes are read-only and return a five-field tab-separated record. They are skipped under
`--dry-run`, which keeps the test runner offline; dry-run multi-backend commands use the first
available backend instead.

`UFP_BACKENDS` narrows the candidate set (`UFP_BACKENDS 'flatpak nix'`), while `UFP_PRIORITY` sets
the order (`native flatpak nix` by default; `native` expands to the detected family).

## Adding a distribution

1. Add the `ID`/`ID_LIKE` values to `ufp_os_detect`.
2. Create `functions/ufp_backend_<family>.fish` implementing the verbs above.
3. Add a matching case to `ufp_probe` and `ufp_owned` so multi-backend mode can find it.
4. Add a dry-run test block to `tests/run.fish` asserting the exact argv.
5. Add the family to the `--backend` completion list.

No command file needs to change.

Flatpak and Nix are ordinary adapters (`ufp_backend_flatpak`, `ufp_backend_nix`); they participate
in the same resolution path. A new adapter that is not tied to an OS family only needs a registry
entry in `ufp_backends`, a `capabilities` verb, and probe/owned support.

## Error model

| Code | Source |
| --- | --- |
| `0` | Success |
| `1` | `ufp_cmd_extras` when one or more extras fail |
| `2` | Dispatcher / command argument validation |
| `3` | `ufp_require`, `ufp_require_verb`, unknown backend/extra |
| `4` | `ufp_run` when an external command fails |

`ufp_run` logs the argv and exit status for every command, then returns the real status. Commands
propagate it with `or return`; the dispatcher returns the command's status unchanged. On failure it
does not add its own "command failed" line: the command's stderr is already the useful error. For
silent failures (such as a search with no matches), callers pass `--fail-msg`; with
`--capture-stderr` the message is only used when the command produced no stderr of its own.

## Dry-run and tests

`--dry-run` makes `ufp_run` print `[dry-run] <argv>` and return `0` without executing anything.
Backends must therefore keep detection queries guarded (`command -q`) so dry-run tests can run with
an empty `PATH`.

The test runner creates a temporary directory, sets it as `PATH`, and asserts output for every
backend. No `sudo`, no network, no package manager is invoked.

## File layout

```
conf.d/ufp.fish              defaults only, no side effects
completions/ufp.fish
functions/
  ufp.fish                   dispatcher
  ufp_cmd_*.fish             one command per file
  ufp_backend_*.fish         one backend per file
  ufp_extra_*.fish           one extra per file
  ufp_*.fish                 core helpers
tests/run.fish               dependency-free test runner
```

Fish autoloads a function from `functions/<function-name>.fish`, so every file must define exactly
the function named after it. This is also why Fisher copies the directory flat — do not nest files
inside `functions/`.
