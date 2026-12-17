# npm global bin
set -gx PATH "$HOME/.npm-global/bin" $PATH

# terminal-wakatime setup (optional; only present if the wakatime installer ran)
set -gx PATH "$HOME/.wakatime" $PATH
if command -q terminal-wakatime
    terminal-wakatime init fish | source
end

# hyfetch is the shell greeting
# (hyfetch needs a fetch backend; fastfetch is the one Fedora packages)
function fish_greeting
    if command -q fastfetch
        hyfetch
    end
end
fish_add_path $HOME/.local/bin
