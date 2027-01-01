function fish_greeting
    if command -q fastfetch
        command fastfetch --config ~/.config/fastfetch/macos.jsonc
    end
end
