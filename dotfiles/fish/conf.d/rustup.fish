# rustup writes this env file when a toolchain is installed. Skip it quietly
# on machines that do not have Rust set up.
if test -f "$HOME/.cargo/env.fish"
    source "$HOME/.cargo/env.fish"
end
