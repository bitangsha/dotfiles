#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

#alias ls='ls --color=auto'
alias ls='eza --icons'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

alias logout='pkill -KILL -u $USER'
alias bye='shutdown now'
alias ll='eza -lah --icons'
alias ii='sudo pacman -Syy && sudo pacman -S --needed --noconfirm'
alias i3conf='code ~/.config/i3/config'
alias polyconf='code ~/.config/polybar/config.ini'
alias picomconf='code ~/.config/picom/picom.conf'
alias getclass='xprop | grep CLASS'
alias refreshpkg='sudo reflector --verbose --latest 20 --protocol https --sort rate --save /etc/pacman.d/mirrorlist'

eval "$(starship init bash)"

alias lutris='env PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH" lutris -d'


#export PYENV_ROOT="$HOME/.pyenv"
#export PATH="$PYENV_ROOT/bin:$PATH"
#eval "$(pyenv init -)"


if [[ $(tty) == *"pts"* ]]; then
    fastfetch --config examples/13
fi


source /usr/share/nvm/init-nvm.sh
