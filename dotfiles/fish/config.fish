# npm global bin
set -gx PATH "$HOME/.npm-global/bin" $PATH

# terminal-wakatime setup (optional; only present if the wakatime installer ran)
set -gx PATH "$HOME/.wakatime" $PATH
if command -q terminal-wakatime
    terminal-wakatime init fish | source
end

# runs hyfetch at the start of interactive shells
# (hyfetch needs a fetch backend; fastfetch is the one Fedora packages)
if status is-interactive; and command -q fastfetch
    hyfetch
end

set -g fish_greeting
