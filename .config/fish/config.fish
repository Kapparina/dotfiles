set -g fish_greeting

# Variables
set -q PAGER; or set -gx PAGER "less"
set -q EDITOR; or set -gx EDITOR "nvim"

alias bat="batcat"
alias ls="eza"
alias ll="eza -lah --icons"
alias lt="eza --tree"

if status is-interactive
    # Commands to run in interactive sessions can go here

    # Colorize man pages.
    set -q LESS_TERMCAP_mb; or set -gx LESS_TERMCAP_mb (set_color -o blue)
    set -q LESS_TERMCAP_md; or set -gx LESS_TERMCAP_md (set_color -o cyan)
    set -q LESS_TERMCAP_me; or set -gx LESS_TERMCAP_me (set_color normal)
    set -q LESS_TERMCAP_so; or set -gx LESS_TERMCAP_so (set_color -b white black)
    set -q LESS_TERMCAP_se; or set -gx LESS_TERMCAP_se (set_color normal)
    set -q LESS_TERMCAP_us; or set -gx LESS_TERMCAP_us (set_color -u magenta)
    set -q LESS_TERMCAP_ue; or set -gx LESS_TERMCAP_ue (set_color normal)

    echo "cd is for chumps! 💿 (zoxide)"
    zoxide init fish | source
    echo "Blasting off 🚀 (Starship)"
    starship init fish | source
    enable_transience
    source "$__fish_config_dir/functions/themeswap.fish"
    switch (uname -s)
        case Darwin
            if defaults read -g AppleInterfaceStyle >/dev/null 2>&1
                set -Ux BAT_THEME "$BAT_THEME_DARK"
            else
                set -Ux BAT_THEME "$BAT_THEME_LIGHT"
            end

        case Linux
            if command -q gsettings; and test (gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null) = "'prefer-light'"
                set -Ux BAT_THEME "$BAT_THEME_LIGHT"
            else
                set -Ux BAT_THEME "$BAT_THEME_DARK"
            end
    end
    themeswap
end

