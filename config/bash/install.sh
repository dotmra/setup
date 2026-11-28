#!/usr/bin/env bash
set -euo pipefail
(( EUID != 0 )) || { printf 'Run Bash setup as your regular user.\n' >&2; exit 1; }
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_dir="$HOME/.config/setup/bash"

install -d -m 0755 "$config_dir"
for file in init.sh php-switch.sh nvm.sh aliases.sh wsl.sh; do
    install -m 0644 "$source_dir/$file" "$config_dir/$file"
done

hook='[ ! -r "$HOME/.config/setup/bash/init.sh" ] || . "$HOME/.config/setup/bash/init.sh"'
if ! grep -Fxq "$hook" "$HOME/.bashrc" 2>/dev/null; then
    printf '\n# Ubuntu and WSL development setup\n%s\n' "$hook" >> "$HOME/.bashrc"
fi
printf 'Bash configuration installed. Open a new Bash terminal to load it.\n'
