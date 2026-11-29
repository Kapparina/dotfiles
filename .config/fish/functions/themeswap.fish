function themeswap --on-variable fish_terminal_color_theme
    switch "$fish_terminal_color_theme"
        case light
            set -gx BAT_THEME "$BAT_THEME_LIGHT"
            set -gx GLOW_STYLE "$GLOW_THEME_LIGHT"

        case dark
            set -gx BAT_THEME "$BAT_THEME_DARK"
            set -gx GLOW_STYLE "$GLOW_THEME_DARK"

        case '*'
            return 1
    end

    # Fish
    fish_config theme choose "$BAT_THEME"

    # Yazi
    set -l file_content (cat ~/.config/yazi/theme.toml)

    set file_content (string replace -r \
        '/themes/[^"]*\.tmTheme' \
        "/themes/$BAT_THEME.tmTheme" \
        -- $file_content)

    printf '%s\n' $file_content > ~/.config/yazi/theme.toml

    commandline -f repaint
end
