# Keep the window title at the running command so waybar can show the Claude icon
export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1

alias ls="eza --color=auto --icons=auto"
alias ll="eza --color=auto --icons=auto -lah"
alias home-build="nix run home-manager/master -- switch --flake ~/dotfiles/nixos#henrik -b backup"
alias rebuild="sudo nixos-rebuild switch --flake ~/dotfiles/nixos#nixos"
alias cd..="cd .."
[[ "$TERM" == "xterm-kitty" ]] && alias ssh="kitten ssh"
eval "$(zoxide init zsh)"
# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)
eval "$(direnv hook zsh)"
hyprctl splash | cowsay -f stegosaurus | lolcat
