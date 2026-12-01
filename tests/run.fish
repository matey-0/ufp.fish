#!/usr/bin/env fish
# Dependency-free test runner for ufp.
# Usage: fish tests/run.fish

set -l here (status dirname)
set -l root (cd $here/..; and pwd)

set -g fish_function_path $root/functions $fish_function_path
source $root/conf.d/ufp.fish

set -g tests_passed 0
set -g tests_failed 0
set -g __test_out
set -g __test_status 0

function __assert_output --argument-names expected label
    set -l actual ''
    if test (count $__test_out) -gt 0
        set actual (string join ' ' -- $__test_out)
    end
    if test "$expected" = "$actual"
        set -g tests_passed (math $tests_passed + 1)
        printf 'ok - %s\n' "$label"
    else
        set -g tests_failed (math $tests_failed + 1)
        printf 'not ok - %s\n' "$label"
        printf '  expected: %s\n' "$expected"
        printf '  actual:   %s\n' "$actual"
    end
end

function __assert_contains --argument-names needle label
    set -l actual ''
    if test (count $__test_out) -gt 0
        set actual (string join ' ' -- $__test_out)
    end
    if string match -q -- "*$needle*" "$actual"
        set -g tests_passed (math $tests_passed + 1)
        printf 'ok - %s\n' "$label"
    else
        set -g tests_failed (math $tests_failed + 1)
        printf 'not ok - %s\n' "$label"
        printf '  expected to contain: %s\n' "$needle"
        printf '  actual: %s\n' "$actual"
    end
end

function __assert_status --argument-names expected label
    if test "$expected" = "$__test_status"
        set -g tests_passed (math $tests_passed + 1)
        printf 'ok - %s\n' "$label"
    else
        set -g tests_failed (math $tests_failed + 1)
        printf 'not ok - %s\n' "$label"
        printf '  expected status: %s\n' "$expected"
        printf '  actual status:   %s\n' "$__test_status"
    end
end

function __reset
    set -g UFP_ASSUME_YES 0
    set -g UFP_DRY_RUN 1
    set -g UFP_VERBOSE 0
    set -g UFP_QUIET 0
    set -g UFP_NO_SUDO 0
    set -g UFP_COLOR never
    set -g UFP_LOG_LEVEL off
    set -g UFP_CONFIG /dev/null
    set -g UFP_BACKEND ''
    set -g UFP_BACKENDS ''
    set -g UFP_PRIORITY 'native flatpak nix'
    set -g UFP_PROMPT auto
    set -g UFP_TUI 0
    set -g UFP_SEARCH_LIMIT 25
    set -g UFP_FLATPAK_SCOPE system
    set -g UFP_PURGE 0
    set -g UFP_AUR 0
    set -g UFP_AUR_REQUIRE 0
    set -g UFP_EXTRAS_ON_UPGRADE 0
    # ufp resets per-invocation state from these; keep them authoritative.
    set -g __UFP_DEFAULT_ASSUME_YES 0
    set -g __UFP_DEFAULT_DRY_RUN 1
    set -g __UFP_DEFAULT_VERBOSE 0
    set -g __UFP_DEFAULT_QUIET 0
    set -g __UFP_DEFAULT_NO_SUDO 0
    set -g __UFP_DEFAULT_COLOR never
    set -g __UFP_DEFAULT_LOG_LEVEL off
    set -g __UFP_DEFAULT_EXTRAS 'distrobox flatpak nix hblock fisher'
    set -g __UFP_DEFAULT_BACKEND ''
    set -g __UFP_DEFAULT_BACKENDS ''
    set -g __UFP_DEFAULT_PRIORITY 'native flatpak nix'
    set -g __UFP_DEFAULT_PROMPT auto
    set -g __UFP_DEFAULT_TUI 0
    set -g __UFP_DEFAULT_SEARCH_LIMIT 25
    set -g __UFP_DEFAULT_FLATPAK_SCOPE system
    set -g __UFP_DEFAULT_AUR 0
    set -e __UFP_FAMILY
    set -g __test_out
    set -g __test_status 0
end

# Run ufp with a minimal PATH so tool detection is deterministic.
function __run
    set -lx PATH $__test_bin
    set -g __test_out (ufp $argv 2>&1)
    set -g __test_status $status
end

# Same, but with the real PATH (for doctor and OS detection).
function __run_real
    set -g __test_out (ufp $argv 2>&1)
    set -g __test_status $status
end

# Keep the test bin first, but leave real tools (mktemp, rm) available.
function __run_path
    set -lx PATH $__test_bin $PATH
    set -g __test_out (ufp $argv 2>&1)
    set -g __test_status $status
end

# Feed a scripted menu input file to ufp (non-TTY TUI fallback).
function __run_tui --argument-names input_file
    set -lx PATH $__test_bin $PATH
    set -g __test_out (ufp $argv[2..-1] <$input_file 2>&1)
    set -g __test_status $status
end

set -g __test_bin (mktemp -d)

# --- Arch -------------------------------------------------------------------
__reset; __run --backend arch install foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'arch: install'
__assert_status 0 'arch: install status'

__reset; __run --backend arch install --yes foo
__assert_output '[dry-run] sudo pacman -S --needed --noconfirm foo' 'arch: install --yes'

__reset; __run --backend arch -i foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'arch: -i alias'

__reset; __run --backend arch remove foo
__assert_output '[dry-run] sudo pacman -Rs foo' 'arch: remove'

__reset; __run --backend arch remove --purge foo
__assert_output '[dry-run] sudo pacman -Rns foo' 'arch: purge'

__reset; __run --backend arch update
__assert_output '[dry-run] sudo pacman -Syu' 'arch: update all'

__reset; __run --backend arch upgrade
__assert_output '[dry-run] sudo pacman -Syu' 'arch: upgrade'

__reset; __run --backend arch update foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'arch: update named'

__reset; __run --backend arch search foo
__assert_output '[dry-run] pacman -Ss foo' 'arch: search'

__reset; __run --backend arch info foo
__assert_output '[dry-run] pacman -Si foo' 'arch: info'

__reset; __run --backend arch owns /bin/ls
__assert_output '[dry-run] pacman -Qo /bin/ls' 'arch: owns'

__reset; __run --backend arch clean
__assert_output '[dry-run] sudo pacman -Sc' 'arch: clean'

__reset; __run --backend arch refresh
__assert_output '[dry-run] sudo pacman -Sy' 'arch: refresh'

__reset; __run --backend arch rollback
__assert_status 3 'arch: rollback unsupported'

__reset
printf '#!/bin/sh\n' >$__test_bin/paru
chmod +x $__test_bin/paru
__run --backend arch install --aur foo
__assert_output '[dry-run] paru -S --needed foo' 'arch: AUR install'

__reset; __run --backend arch update --aur
__assert_output '[dry-run] paru -Syu' 'arch: AUR update'

__reset; __run --backend arch upgrade --aur
__assert_output '[dry-run] paru -Syu' 'arch: AUR upgrade'
command rm -f $__test_bin/paru

__reset; __run --backend arch install --aur foo
__assert_status 3 'arch: AUR install without helper'

__reset; __run --backend arch update --aur
__assert_status 3 'arch: AUR update without helper'

# The AUR is used by default when a helper is installed.
__reset
printf '#!/bin/sh\n' >$__test_bin/paru
chmod +x $__test_bin/paru
set -g __UFP_DEFAULT_AUR 1
__run --backend arch install foo
__assert_output '[dry-run] paru -S --needed foo' 'arch: AUR install by default'

__reset
set -g __UFP_DEFAULT_AUR 1
__run --backend arch search foo
__assert_output '[dry-run] paru -Ss foo' 'arch: AUR search by default'

__reset
set -g __UFP_DEFAULT_AUR 1
__run --backend arch install --no-aur foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'arch: --no-aur'

command rm -f $__test_bin/paru

# Without a helper, the AUR default falls back to pacman instead of failing.
__reset
set -g __UFP_DEFAULT_AUR 1
__run --backend arch install foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'arch: AUR default falls back to pacman'
__assert_status 0 'arch: AUR fallback status'

# --- Debian -----------------------------------------------------------------
__reset; __run --backend debian install foo
__assert_output '[dry-run] sudo apt install foo' 'debian: install'

__reset; __run --backend debian remove --yes foo
__assert_output '[dry-run] sudo apt remove -y foo' 'debian: remove --yes'

__reset; __run --backend debian remove --purge foo
__assert_output '[dry-run] sudo apt purge foo' 'debian: purge'

__reset; __run --backend debian update
__assert_contains 'apt update' 'debian: update refreshes'
__assert_contains 'apt full-upgrade' 'debian: update upgrades'

__reset; __run --backend debian upgrade
__assert_contains 'apt full-upgrade' 'debian: upgrade'

__reset; __run --backend debian autoremove --yes
__assert_output '[dry-run] sudo apt autoremove -y' 'debian: autoremove --yes'

# --- Fedora -----------------------------------------------------------------
__reset; __run --backend fedora install foo
__assert_output '[dry-run] sudo dnf install foo' 'fedora: install'

__reset; __run --backend fedora update
__assert_output '[dry-run] sudo dnf upgrade --refresh' 'fedora: update'

__reset; __run --backend fedora rollback
__assert_output '[dry-run] sudo dnf history undo last' 'fedora: rollback'

__reset; __run --backend fedora remove --purge foo
__assert_contains 'dnf remove foo' 'fedora: purge falls back to remove'
__assert_status 0 'fedora: purge fallback status'

# --- Gentoo -----------------------------------------------------------------
__reset; __run --backend gentoo install foo
__assert_output '[dry-run] sudo emerge --ask foo' 'gentoo: install interactive'

__reset; __run --backend gentoo install --yes foo
__assert_output '[dry-run] sudo emerge foo' 'gentoo: install --yes'

# --- openSUSE ---------------------------------------------------------------
__reset; __run --backend suse install foo
__assert_output '[dry-run] sudo zypper install foo' 'suse: install'

__reset; __run --backend suse upgrade
__assert_contains 'zypper refresh' 'suse: upgrade refreshes'
__assert_contains 'zypper dup' 'suse: upgrade dup'

# --- Alpine -----------------------------------------------------------------
__reset; __run --backend alpine install foo
__assert_output '[dry-run] sudo apk add foo' 'alpine: install'

# --- macOS ------------------------------------------------------------------
__reset; __run --backend macos install foo
__assert_output '[dry-run] brew install foo' 'macos: install'

__reset; __run --backend macos update
__assert_contains 'brew update' 'macos: update refreshes'
__assert_contains 'brew upgrade' 'macos: update upgrades'

# --- Flatpak ----------------------------------------------------------------
__reset; __run --backend flatpak install org.example.App
__assert_output '[dry-run] sudo flatpak install --system org.example.App' 'flatpak: install'

__reset; __run --flatpak --dry-run install org.example.App
__assert_output '[dry-run] sudo flatpak install --system org.example.App' 'flatpak: --flatpak flag'

__reset
set -g __UFP_DEFAULT_FLATPAK_SCOPE user
__run --backend flatpak install org.example.App
__assert_output '[dry-run] flatpak install --user org.example.App' 'flatpak: user scope'

# A short name is resolved to the application id before installing.
__reset
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
set -g __UFP_DEFAULT_VERBOSE 1
printf '#!/bin/sh\nif [ "$1" = "search" ]; then printf "org.mozilla.firefox\\tFirefox\\t161.0\\tflathub\\tBrowser\\n"; fi\nexit 0\n' >$__test_bin/flatpak
chmod +x $__test_bin/flatpak
__run --backend flatpak install firefox
__assert_contains 'flatpak install --system org.mozilla.firefox' 'flatpak: short name resolves'
command rm -f $__test_bin/flatpak

# --- Nix --------------------------------------------------------------------
__reset; __run --backend nix install foo
__assert_output '[dry-run] nix profile install --impure nixpkgs#foo' 'nix: install'

__reset; __run --backend nix remove foo
__assert_output '[dry-run] nix profile remove -- foo' 'nix: remove'

__reset; __run --backend nix upgrade
__assert_output '[dry-run] nix profile upgrade --impure --all' 'nix: upgrade'

__reset; __run --backend nix list
__assert_output '[dry-run] nix profile list' 'nix: list'

__reset; __run --backend nix rollback
__assert_output '[dry-run] nix profile rollback' 'nix: rollback'

__reset; __run -B arch install foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'cli: -B alias'

__reset; __run --backend=arch install foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'cli: --backend=value'

# --- Multi-backend resolver -------------------------------------------------
__reset
set -g UFP_BACKENDS 'flatpak nix'
set -g UFP_PRIORITY 'flatpak nix'
printf '#!/bin/sh\n' >$__test_bin/flatpak
printf '#!/bin/sh\n' >$__test_bin/nix
chmod +x $__test_bin/flatpak $__test_bin/nix
set -g __saved_path $PATH
set -gx PATH $__test_bin
set -g __test_out (ufp_backends)
set -gx PATH $__saved_path
__assert_output 'flatpak nix' 'multi: backend order'

__reset
set -g __test_out (ufp_record flatpak org.Foo 1.0 flathub 'Flat app')
__assert_output (printf 'flatpak\torg.Foo\t1.0\tflathub\tFlat app') 'multi: record fields'

__reset
set -g UFP_QUIET 1
set -g UFP_PROMPT never
set -l r1 (ufp_record flatpak org.Foo 1.0 flathub 'Flat')
set -l r2 (ufp_record nix foo 2.0 nixpkgs 'Nix')
set -g __test_out (ufp_choose install foo $r1 $r2)
__assert_contains "$r1" 'multi: non-interactive picks first'

__reset
set -g UFP_PROMPT always
set -l r1 (ufp_record flatpak org.Foo 1.0 flathub 'Flat')
set -l r2 (ufp_record nix foo 2.0 nixpkgs 'Nix')
set -g __test_out (printf '2\n' | ufp_choose install foo $r1 $r2)
__assert_contains "$r2" 'multi: interactive picks second'

__reset
set -g __UFP_DEFAULT_BACKENDS 'flatpak nix'
set -g __UFP_DEFAULT_PRIORITY 'flatpak nix'
printf '#!/bin/sh\n' >$__test_bin/flatpak
printf '#!/bin/sh\n' >$__test_bin/nix
chmod +x $__test_bin/flatpak $__test_bin/nix
__run install foo
__assert_output '[dry-run] sudo flatpak install --system foo' 'multi: install dry-run uses first backend'

__reset
set -g __UFP_DEFAULT_BACKENDS 'flatpak nix'
set -g __UFP_DEFAULT_PRIORITY 'flatpak nix'
printf '#!/bin/sh\n' >$__test_bin/flatpak
printf '#!/bin/sh\n' >$__test_bin/nix
chmod +x $__test_bin/flatpak $__test_bin/nix
__run search foo
__assert_contains '[dry-run] flatpak search foo' 'multi: search flatpak'
__assert_contains '[dry-run] nix search nixpkgs foo' 'multi: search nix'

__reset
set -g __UFP_DEFAULT_BACKENDS nix
set -g __UFP_DEFAULT_PRIORITY nix
printf '#!/bin/sh\n' >$__test_bin/nix
chmod +x $__test_bin/nix
__run rollback
__assert_output '[dry-run] nix profile rollback' 'multi: rollback uses nix'
command rm -f $__test_bin/nix

__reset
set -g __UFP_DEFAULT_BACKENDS flatpak
set -g __UFP_DEFAULT_PRIORITY flatpak
set -g __UFP_DEFAULT_PROMPT never
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
set -g __UFP_DEFAULT_VERBOSE 1
printf '#!/bin/sh\nif [ "$1" = "list" ]; then printf "org.Foo\\t1.0\\tsystem\\n"; fi\nexit 0\n' >$__test_bin/flatpak
chmod +x $__test_bin/flatpak
__run remove org.Foo
__assert_contains 'flatpak uninstall --system' 'multi: remove resolves owner'
__assert_status 0 'multi: remove status'
command rm -f $__test_bin/flatpak $__test_bin/nix

# --- Search formatting ------------------------------------------------------
__reset
set -g __test_out (printf 'extra/tuna 1:0.21-1 (realtime)\n    Thread and IRQ affinity setting GUI and cmd line tool\n' | ufp_search_parse arch)
__assert_output (printf 'arch\ttuna\t1:0.21-1\textra\tThread and IRQ affinity setting GUI and cmd line tool') 'search: parse arch'

__reset
set -g __test_out (printf '* legacyPackages.x86_64-linux.foo (1.2)\n  A description\n' | ufp_search_parse nix)
__assert_output (printf 'nix\tfoo\t1.2\tnixpkgs\tA description') 'search: parse nix'

__reset
set -g __test_out (printf 'Firefox\tFast browser\torg.mozilla.firefox\t161.0\tstable\tflathub\n' | ufp_search_parse flatpak)
__assert_output (printf 'flatpak\torg.mozilla.firefox\t161.0\tflathub\tFirefox — Fast browser') 'search: parse flatpak'

__reset
set -g __test_out (ufp_truncate 'abcdefghij' 6)
__assert_output 'abcde…' 'search: truncate'

__reset
set -g UFP_COLOR always
set -g __test_out (ufp_ui dim 'dimmed' 2>&1)
__assert_contains 'dimmed' 'ui: dim uses a valid style'
__assert_status 0 'ui: dim status'

__reset
set -g COLUMNS 100
set -l search_record (ufp_record arch tuna 1.0 extra 'A package')
set -l nix_record (ufp_record nix tuna 1.0 nixpkgs 'A package')
set -g __test_out (ufp_search_render $search_record $nix_record)
__assert_contains 'Package' 'search: render header'
__assert_contains 'Source' 'search: render source column'
__assert_contains 'Repo' 'search: render repo column'
__assert_contains 'tuna' 'search: render row'
__assert_contains 'A package' 'search: render description'

# A fake backend exercises the capture/parse/render path without a TTY.
__reset
set -g UFP_BACKENDS zzz
set -g UFP_PRIORITY zzz
set -g __UFP_DEFAULT_BACKENDS zzz
set -g __UFP_DEFAULT_PRIORITY zzz
set -g __UFP_DEFAULT_DRY_RUN 0
function ufp_backend_zzz --description 'fake search backend'
    switch $argv[1]
        case capabilities
            echo search
        case search
            printf 'extra/tuna 1:0.21-1 (realtime)\n    Thread and IRQ affinity setting GUI and cmd line tool\n'
            printf 'evaluation warning: hidden\n' >&2
    end
end
__run_real search affinity
__assert_contains 'tuna' 'search: formats real output'
__assert_contains 'Thread and IRQ affinity' 'search: keeps descriptions'
__assert_status 0 'search: formatted status'
functions -e ufp_backend_zzz
set -e COLUMNS

# Large searches are capped per backend; UFP_SEARCH_LIMIT=0 disables the cap.
__reset
set -g __UFP_FAMILY arch
set -g UFP_SEARCH_LIMIT 2
set -g __UFP_DEFAULT_SEARCH_LIMIT 2
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
printf '%s\n' \
    '#!/bin/sh' \
    'case "$1" in' \
    '    -Ss)' \
    "        printf 'extra/a 1.0 x\\n    A\\nextra/b 1.0 x\\n    B\\nextra/c 1.0 x\\n    C\\n'" \
    '        ;;' \
    'esac' \
    'exit 0' >$__test_bin/pacman
chmod +x $__test_bin/pacman
__run_path --backend arch search test
__assert_contains 'Package' 'search: limit keeps table'
__assert_contains 'showing 2 of 3 results' 'search: limit summary'
__assert_contains 'limit: 2 per backend' 'search: limit note'
__assert_status 0 'search: limit status'

# Zero disables the cap.
__reset
set -g __UFP_FAMILY arch
set -g UFP_SEARCH_LIMIT 0
set -g __UFP_DEFAULT_SEARCH_LIMIT 0
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
__run_path --backend arch search test
__assert_contains '3 results from 1 backend' 'search: zero limit shows all'
__assert_status 0 'search: zero limit status'
command rm -f $__test_bin/pacman

# --- TUI --------------------------------------------------------------------
__reset
set -g __UFP_FAMILY arch
set -g __test_out (ufp_tui_backend_label arch)
__assert_output 'Native (arch)' 'tui: native label'
set -g __test_out (ufp_tui_backend_label nix)
__assert_output 'Nix' 'tui: nix label'
set -g __test_out (ufp_tui_backend_label flatpak)
__assert_output 'Flatpak' 'tui: flatpak label'
set -e __UFP_FAMILY

# The non-TTY fallback accepts a number from stdin.
function __tui_pick_index
    ufp_tui_pick $argv <$__test_bin/tui-input >/dev/null
    or return 1
    echo $__UFP_TUI_INDEX
end
__reset
printf '2\n' >$__test_bin/tui-input
set -g __test_out (__tui_pick_index 'Pick one:' one two three)
set -g __test_status $status
__assert_output '2' 'tui: pick index'
__assert_status 0 'tui: pick status'

# Fake arch/nix commands exercise the backend-first search and install flow.
printf '%s\n' \
    '#!/bin/sh' \
    'case "$1" in' \
    '    -Ss)' \
    '        if [ "$2" = "tuna" ]; then' \
    "            echo 'extra/tuna 1:0.21-1 (realtime)'" \
    "            echo '    Thread and IRQ affinity setting GUI and cmd line tool'" \
    '        else' \
    '            exit 1' \
    '        fi' \
    '        ;;' \
    '    -Si)' \
    "        echo 'Repository      : extra'" \
    "        echo 'Name            : tuna'" \
    "        echo 'Version         : 1:0.21-1'" \
    "        echo 'Description     : Thread and IRQ affinity setting GUI and cmd line tool'" \
    '        ;;' \
    '    -S)' \
    '        echo "INSTALLED $*"' \
    '        ;;' \
    'esac' \
    'exit 0' >$__test_bin/pacman
chmod +x $__test_bin/pacman
printf '%s\n' \
    '#!/bin/sh' \
    'case "$1" in' \
    '    search)' \
    "        echo '* legacyPackages.x86_64-linux.nixpkg (2.0)'" \
    "        echo '  A nix package'" \
    '        ;;' \
    '    eval)' \
    "        printf 'nixpkg@@UFP@@2.0@@UFP@@A nix package'" \
    '        ;;' \
    'esac' \
    'exit 0' >$__test_bin/nix
chmod +x $__test_bin/nix

__reset
set -g __UFP_FAMILY arch
set -g UFP_TUI 1
set -g UFP_PROMPT always
set -g __UFP_DEFAULT_TUI 1
set -g __UFP_DEFAULT_PROMPT always
set -g UFP_BACKENDS 'arch nix'
set -g UFP_PRIORITY 'arch nix'
set -g __UFP_DEFAULT_BACKENDS 'arch nix'
set -g __UFP_DEFAULT_PRIORITY 'arch nix'
set -g UFP_AUR 0
set -g __UFP_DEFAULT_AUR 0
set -g UFP_DRY_RUN 0
set -g __UFP_DEFAULT_DRY_RUN 0
set -g UFP_NO_SUDO 1
set -g __UFP_DEFAULT_NO_SUDO 1

# Pick Native and find the arch result.
printf '1\n' >$__test_bin/tui-input
__run_tui $__test_bin/tui-input --tui search tuna
__assert_contains 'tuna' 'tui: search result'
__assert_contains 'Thread and IRQ affinity' 'tui: search description'
__assert_status 0 'tui: search status'

# A bare `--tui search` asks for the term first.
printf 'tuna\n1\n' >$__test_bin/tui-input
__run_tui $__test_bin/tui-input --tui search
__assert_contains 'tuna' 'tui: search prompts for term'
__assert_status 0 'tui: prompted search status'

# Native has nothing, so the user chooses to check Nix.
printf '1\n1\n' >$__test_bin/tui-input
__run_tui $__test_bin/tui-input --tui search nixpkg
__assert_contains 'nixpkg' 'tui: search checks another backend'
__assert_contains 'A nix package' 'tui: fallback description'
__assert_status 0 'tui: fallback status'

# Pick Native, probe it, and install the record from there.
printf '1\n' >$__test_bin/tui-input
__run_tui $__test_bin/tui-input --tui install tuna
__assert_contains 'installing with arch' 'tui: install backend'
__assert_contains 'INSTALLED -S --needed tuna' 'tui: install command'
__assert_status 0 'tui: install status'

# --tui must stay out of the way when prompts are disabled.
__reset
set -g __UFP_FAMILY arch
set -g UFP_TUI 1
set -g UFP_PROMPT never
set -g __UFP_DEFAULT_TUI 1
set -g __UFP_DEFAULT_PROMPT never
set -g UFP_BACKENDS arch
set -g UFP_PRIORITY arch
set -g __UFP_DEFAULT_BACKENDS arch
set -g __UFP_DEFAULT_PRIORITY arch
set -g UFP_DRY_RUN 0
set -g __UFP_DEFAULT_DRY_RUN 0
set -g UFP_AUR 0
set -g __UFP_DEFAULT_AUR 0
__run_path --tui search tuna
__assert_contains 'tuna' 'tui: non-interactive search'
__assert_status 0 'tui: non-interactive status'

functions -e __tui_pick_index
command rm -f $__test_bin/pacman $__test_bin/nix $__test_bin/tui-input
set -e __UFP_FAMILY

# --- Failure output ---------------------------------------------------------
# The command's own error is enough; do not add a redundant "command failed" line.
__reset
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
printf '#!/bin/sh\necho "error: target not found: foo" >&2\nexit 1\n' >$__test_bin/pacman
chmod +x $__test_bin/pacman
__run_path --backend arch install foo
__assert_output 'error: target not found: foo' 'failure: install error shown once'
__assert_status 4 'failure: install status'

# A silent search failure means there were no matches.
__reset
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
printf '#!/bin/sh\nexit 1\n' >$__test_bin/pacman
chmod +x $__test_bin/pacman
__run_path --backend arch search foo
__assert_output 'no results' 'failure: search reports no results'
__assert_status 4 'failure: search status'

# A real search error is shown instead of being replaced with "no results".
__reset
set -g __UFP_DEFAULT_DRY_RUN 0
set -g __UFP_DEFAULT_NO_SUDO 1
printf '#!/bin/sh\necho "error: boom" >&2\nexit 1\n' >$__test_bin/pacman
chmod +x $__test_bin/pacman
__run_path --backend arch search foo
__assert_output 'error: boom' 'failure: search error is not masked'
__assert_status 4 'failure: search error status'
command rm -f $__test_bin/pacman

# --- Pacman syntax ----------------------------------------------------------
__reset; __run --backend arch -S foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'pacman: -S install'

__reset; __run --backend arch -Syu
__assert_output '[dry-run] sudo pacman -Syu' 'pacman: -Syu upgrade'

__reset; __run --backend arch -Sy
__assert_output '[dry-run] sudo pacman -Sy' 'pacman: -Sy refresh'

__reset; __run --backend arch -Ss foo
__assert_contains '[dry-run] pacman -Ss foo' 'pacman: -Ss search'

__reset; __run --backend arch -Si foo
__assert_output '[dry-run] pacman -Si foo' 'pacman: -Si info'

__reset; __run --backend arch -Sc
__assert_output '[dry-run] sudo pacman -Sc' 'pacman: -Sc clean'

__reset; __run --backend arch -R foo
__assert_output '[dry-run] sudo pacman -Rs foo' 'pacman: -R remove'

__reset; __run --backend arch -Rns foo
__assert_output '[dry-run] sudo pacman -Rns foo' 'pacman: -Rns purge'

__reset; __run --backend arch -Q
__assert_output '[dry-run] pacman -Q' 'pacman: -Q list'

__reset; __run --backend arch -Qi foo
__assert_output '[dry-run] pacman -Si foo' 'pacman: -Qi info'

__reset; __run --backend arch -Qo /bin/ls
__assert_output '[dry-run] pacman -Qo /bin/ls' 'pacman: -Qo owns'

__reset; __run --backend arch -Qdtq
__assert_output 'no orphaned packages' 'pacman: -Qdtq orphans'

__reset; __run --backend arch -V
__assert_output "ufp "(ufp_version_string) 'pacman: -V version'

__reset; __run --backend arch -S --noconfirm foo
__assert_output '[dry-run] sudo pacman -S --needed --noconfirm foo' 'pacman: --noconfirm'

__reset; __run --backend arch -S --needed foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'pacman: --needed is a no-op'

__reset; __run --backend arch --sync foo
__assert_output '[dry-run] sudo pacman -S --needed foo' 'pacman: --sync'

__reset; __run --backend arch -Sw foo
__assert_status 2 'pacman: unsupported operation rejected'

# --- CLI behaviour ----------------------------------------------------------
__reset; __run --backend arch bogus
__assert_status 2 'cli: unknown command'

__reset; __run --bogus
__assert_status 2 'cli: unknown option'

__reset; __run --backend arch install
__assert_status 2 'cli: install without packages'

__reset; __run --backend arch install -- -weird
__assert_output '[dry-run] sudo pacman -S --needed -weird' 'cli: -- separator'

__reset; __run --backend arch upgrade extra
__assert_status 2 'cli: upgrade rejects arguments'

__reset; __run --backend arch install -y foo
__assert_output '[dry-run] sudo pacman -S --needed --noconfirm foo' 'cli: -y after command'

__reset; __run -y --backend arch install foo
__assert_output '[dry-run] sudo pacman -S --needed --noconfirm foo' 'cli: -y before command'

# Command aliases are only valid before the command; afterwards they are errors,
# not package names.
__reset; __run --backend arch install -i foo
__assert_status 2 'cli: command alias after command is rejected'

__reset; __run --backend arch install -v foo
__assert_status 2 'cli: version alias after command is rejected'

# --- Help, version, extras --------------------------------------------------
__reset; __run help
__assert_status 0 'help: exit 0'
__assert_contains 'Usage: ufp' 'help: usage line'

__reset; __run version
__assert_output "ufp "(ufp_version_string) 'version: output'

__reset; __run extras
__assert_status 0 'extras: list exit 0'
__assert_contains 'distrobox' 'extras: lists distrobox'

# --all must reach the extras command, not be rejected as a global option.
__reset; __run --dry-run extras --all
__assert_status 1 'extras: --all accepted and reports missing tools'

__reset; __run help self-update
__assert_status 0 'help: self-update exit 0'
__assert_contains 'Usage: ufp self-update' 'help: self-update usage'

# --- Doctor (needs the real PATH) -------------------------------------------
__reset
__run_real doctor
__assert_status 0 'doctor: exit 0'
__assert_contains 'backend' 'doctor: backend line'

command rm -rf $__test_bin

printf '\n%d passed, %d failed\n' $tests_passed $tests_failed
if test $tests_failed -gt 0
    exit 1
end
exit 0
