# ~/.config/fish/config.fish

# Homebrew (macOS Apple Silicon / Intel, Linuxbrew), wherever it exists.
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew
    if test -x $brew
        $brew shellenv fish | source
        break
    end
end

# Personal bin dirs go first (prepended after Homebrew).
fish_add_path --global --move ~/bin ~/.local/bin

if status is-interactive
    # fish's own `ls` wrapper adds colour on both GNU and BSD ls.
    abbr --add ls 'ls -F'

    # fzf key bindings: Ctrl-R history, Ctrl-T files, Alt-C cd
    # (`fzf --fish` needs fzf >= 0.48; older versions just print an error).
    if command -q fzf
        fzf --fish 2>/dev/null | source
    end

    # git-wt: lets `git wt <branch>` cd into the worktree, plus completion
    if command -q git-wt
        git-wt --init fish | source
    end
end

if status is-interactive
    # Theme (Dracula) — migrated from conf.d/fish_frozen_theme.fish
    set --global fish_color_autosuggestion 6272a4
    set --global fish_color_cancel ff5555 --reverse
    set --global fish_color_command 8be9fd
    set --global fish_color_comment 6272a4
    set --global fish_color_cwd 50fa7b
    set --global fish_color_cwd_root red
    set --global fish_color_end ffb86c
    set --global fish_color_error ff5555
    set --global fish_color_escape ff79c6
    set --global fish_color_history_current --bold
    set --global fish_color_host bd93f9
    set --global fish_color_host_remote
    set --global fish_color_keyword
    set --global fish_color_match --background=brblue
    set --global fish_color_normal f8f8f2
    set --global fish_color_operator 50fa7b
    set --global fish_color_option
    set --global fish_color_param bd93f9
    set --global fish_color_quote f1fa8c
    set --global fish_color_redirection f8f8f2
    set --global fish_color_search_match --background=44475a
    set --global fish_color_selection --background=44475a
    set --global fish_color_status red
    set --global fish_color_user 8be9fd
    set --global fish_color_valid_path --underline
    set --global fish_pager_color_background
    set --global fish_pager_color_completion f8f8f2
    set --global fish_pager_color_description 6272a4
    set --global fish_pager_color_prefix 8be9fd
    set --global fish_pager_color_progress 6272a4
    set --global fish_pager_color_secondary_background
    set --global fish_pager_color_secondary_completion
    set --global fish_pager_color_secondary_description
    set --global fish_pager_color_secondary_prefix
    set --global fish_pager_color_selected_background --background=44475a
    set --global fish_pager_color_selected_completion f8f8f2
    set --global fish_pager_color_selected_description 6272a4
    set --global fish_pager_color_selected_prefix 8be9fd
end

# Start sway on console login (Linux). Only on tty1: the other consoles stay
# plain for recovery. Kept last so sway inherits the PATH set up above.
# Leaving sway logs out.
if status is-login; and status is-interactive
    and not set -q WAYLAND_DISPLAY
    and test "$(tty)" = /dev/tty1
    and command -q sway
    exec sway
end
