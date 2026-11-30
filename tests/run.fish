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
    set -g UFP_PURGE 0
    set -g UFP_AUR 0
    set -g UFP_EXTRAS_ON_UPGRADE 0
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
__assert_output '[dry-run] flatpak install --user org.example.App' 'flatpak: install'

__reset; __run --flatpak --dry-run install org.example.App
__assert_output '[dry-run] flatpak install --user org.example.App' 'flatpak: --flatpak flag'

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
__assert_output 'ufp 2.0.0' 'version: output'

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
