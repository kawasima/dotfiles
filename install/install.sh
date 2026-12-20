#!/usr/bin/env bash
# Link everything under config/ into $XDG_CONFIG_HOME (~/.config).
# Existing non-link targets are moved aside as *.bak.<timestamp>.
#
# Usage: install.sh [-n]    (-n: dry run, only print what would happen)
#
# Works with the bash 3.2 that ships with macOS.
set -euo pipefail

dry_run=false
[[ ${1:-} == -n ]] && dry_run=true

dotfiles="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
stamp="$(date +%Y%m%d%H%M%S)"
os="$(uname -s)"
host="$(uname -n)"
host="${host%%.*}"          # macOS may report foo.local

# Wayland desktop / input method configs: only meaningful on Linux.
linux_only=" sway swaylock waybar wofi fcitx5 "

run() {
    if $dry_run; then echo "        + $*"; else "$@"; fi
}

# Move $1 aside unless it is missing.
move_aside() {
    if [[ -e $1 || -L $1 ]]; then
        echo "backup  $1 -> $1.bak.$stamp"
        run mv "$1" "$1.bak.$stamp"
    fi
}

# Link $2 -> $1, moving any other existing $2 aside.
link() {
    local src=$1 dest=$2
    if [[ -L $dest && "$(readlink "$dest")" == "$src" ]]; then
        echo "ok      $dest"
        return
    fi
    move_aside "$dest"
    echo "link    $dest -> $src"
    run ln -s "$src" "$dest"
}

run mkdir -p "$config_home"

for src in "$dotfiles"/config/*; do
    name="$(basename "$src")"
    if [[ $os != Linux && $linux_only == *" $name "* ]]; then
        echo "skip    $name (Linux only)"
        continue
    fi
    link "$src" "$config_home/$name"
done

# Pre-XDG locations. Each of these is read instead of (Emacs, tmux) or on
# top of (git) the XDG config, so leftovers from older setups would shadow
# it. Links into this repo are removed; anything else is moved aside.
for legacy in .emacs.d .emacs .emacs.el .tmux.conf .gitconfig; do
    path="$HOME/$legacy"
    if [[ -L $path && "$(readlink "$path")" == "$dotfiles/"* ]]; then
        echo "remove  $path"
        run rm "$path"
    else
        move_aside "$path"
    fi
done

# sway: per-machine settings live in config/sway/hosts/<hostname>.
if [[ $os == Linux ]]; then
    host_conf="$dotfiles/config/sway/hosts/$host"
    if [[ -f $host_conf ]]; then
        link "hosts/$host" "$dotfiles/config/sway/host"
    else
        echo "note    no sway host file for '$host' (config/sway/hosts/$host)"
    fi
fi

# Claude Code skills: link each claude/skills/<name> into ~/.claude/skills.
run mkdir -p "$HOME/.claude/skills"
for skill in "$dotfiles"/claude/skills/*/; do
    [[ -d $skill ]] || continue
    skill="${skill%/}"
    link "$skill" "$HOME/.claude/skills/$(basename "$skill")"
done

# Machine-local files (gitignored) worth creating by hand:
[[ -e $dotfiles/config/git/config.local ]] ||
    echo "note    optional: config/git/config.local (credential helper, proxy)"
[[ -e $dotfiles/config/emacs/local.el ]] ||
    echo "note    optional: config/emacs/local.el (proxy etc.)"
[[ -e $dotfiles/config/fish/conf.d/local.fish ]] ||
    echo "note    optional: config/fish/conf.d/local.fish (PATH, tool init)"
