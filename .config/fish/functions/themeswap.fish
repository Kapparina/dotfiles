function themeswap --on-variable BAT_THEME
    # Fish
    fish_config theme choose "$BAT_THEME"

    # Glow
    switch "$BAT_THEME"
        case "$BAT_THEME_LIGHT"
            set -gx GLOW_STYLE "$GLOW_THEME_LIGHT"
        case "$BAT_THEME_DARK"
            set -gx GLOW_STYLE "$GLOW_THEME_DARK"
    end

    # Yazi
    set file_content (cat ~/.config/yazi/theme.toml)
    set file_content (string replace -r '/themes/[^"]*\.tmTheme' "/themes/$BAT_THEME\.tmTheme" -- $file_content)

    for line in $file_content
        echo $line
    end > ~/.config/yazi/theme.toml
end
