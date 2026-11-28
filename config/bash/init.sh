case $- in *i*) ;; *) return 0 ;; esac
if [[ ${setup_bash_loaded:-} == 1 ]]; then
    return 0
fi
setup_bash_loaded=1

source "$HOME/.config/setup/bash/php-switch.sh"
source "$HOME/.config/setup/bash/nvm.sh"
source "$HOME/.config/setup/bash/wsl.sh"
if [[ -r "$HOME/.config/setup/bash/local.sh" ]]; then
    source "$HOME/.config/setup/bash/local.sh"
fi
