function themeswap --on-variable fish_terminal_color_theme
    switch "$fish_terminal_color_theme"
        case light
            set -gx BAT_THEME "$BAT_THEME_LIGHT"
            set -gx GLOW_STYLE "$GLOW_THEME_LIGHT"

        case dark '*'
            set -gx BAT_THEME "$BAT_THEME_DARK"
            set -gx GLOW_STYLE "$GLOW_THEME_DARK"
    end

    fish_config theme choose "$BAT_THEME"
end
