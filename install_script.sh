#!/bin/bash
#
# Setup script for a fresh Arch Linux installation.
# Run it as your normal user (not as root), sudo is used where needed.
#
# The configs are symlinked from this repository into ~/.config, so keep the
# repository where it is after running the script
# (recommended: ~/.local/share/linux-config).

set -uo pipefail

# Absolute path of this repository, independent of the current directory
REPOPATH="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
cd "$REPOPATH" || exit 1

GUIBOOL=false

# Read a package list into the named array, skipping empty lines and comments
function read_list {
    local -n arr=$1
    # shellcheck disable=SC2034  # arr is a nameref to the caller's array
    readarray -t arr < <(grep -vE '^[[:space:]]*(#|$)' "$2")
}

declare -a cmd_packages desktop_packages flatpaks nvim_packages vim_packages \
    wayland_packages wm_packages x11_packages

read_list cmd_packages     packages/01_cmd_basic
read_list wm_packages      packages/02_wm_basic
read_list wayland_packages packages/03_wayland
read_list x11_packages     packages/03_x11
read_list desktop_packages packages/05_desktop
read_list flatpaks         packages/05_flatpaks
read_list nvim_packages    packages/10_nvim
read_list vim_packages     packages/10_vim


function ask {
    local opt
    read -r -p "$1 (y/n): " opt
    [[ $opt == "y" || $opt == "Y" ]]
}

function install_packages {
    if [[ $# -eq 0 ]]; then
        return 0
    fi
    # --needed skips packages that are already installed and up to date
    sudo pacman -S --needed --noconfirm "$@"
}

# place_config <dir in configs/> [<dir in ~/.config/>]
function place_config {
    local src="$REPOPATH/configs/$1"
    local dest="$HOME/.config/${2:-$1}"
    echo "Configuring $1..."
    mkdir -p "$HOME/.config"
    rm -rf "$dest"
    ln -s "$src" "$dest"
    echo "$1 configured ($dest -> $src)"
}


function install_fonts {
    # Nerd Fonts for alacritty/vim config
    local fontdir="$HOME/.local/share/fonts"
    if diff <(unzip -Z1 stuff/FiraCode.zip | grep -E '\.ttf$' | xargs -rn1 basename | sort) \
            <(find "$fontdir" -maxdepth 1 -name 'FiraCode*.ttf' -printf '%f\n' 2>/dev/null | sort) > /dev/null; then
        echo "Fonts already installed"
    else
        echo "Fira Code fonts not (fully) installed, installing..."
        local tmp
        tmp=$(mktemp -d)
        unzip -q -o -d "$tmp" stuff/FiraCode.zip
        mkdir -p "$fontdir"
        find "$tmp" -name '*.ttf' -exec cp {} "$fontdir/" \;
        rm -rf "$tmp"
        fc-cache -f > /dev/null 2>&1 || true
        echo "Fonts installed"
    fi
}

function install_gui {
    install_packages "${wm_packages[@]}"
    echo "[ 1 ] - Hyprland / Sway"
    echo "[ 2 ] - i3"

    local opt
    read -r -p "choose wm: " opt

    case $opt in
        1)
            install_packages "${wayland_packages[@]}"

            place_config hyprland hypr
            place_config waybar
            place_config sway

            echo "Configs for waybar, hyprland and sway placed"
            ;;
        2)
            install_packages "${x11_packages[@]}"

            place_config i3
            place_config picom

            echo "Configs for i3 and picom placed"
            ;;
        *)
            echo "unknown option, no window manager installed"
            ;;
    esac

    # sddm config
    if systemctl is-enabled --quiet sddm 2>/dev/null; then
        echo "sddm already enabled"
    else
        sudo systemctl enable sddm
        echo "sddm enabled"
    fi

    # Install desktop applications
    install_packages "${desktop_packages[@]}"
    if [[ ${#flatpaks[@]} -gt 0 ]]; then
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
        flatpak install -y --noninteractive flathub "${flatpaks[@]}"
    fi

    install_fonts
}

function configure_nvim {
    echo "Setting up neovim..."
    install_packages neovim "${nvim_packages[@]}"
    if command -v rustup > /dev/null; then
        rustup default stable
        rustup component add rust-analyzer
    fi
    place_config nvim
}

function configure_vim {
    echo "Setting up vim..."
    install_packages vim "${vim_packages[@]}"
    cp configs/vimrc "$HOME/.vimrc"
    echo "vimrc placed, plugins are installed on the first start of vim"
}

function configure_pacman {
    if ask "Use custom pacman.conf (old one is saved as /etc/pacman.conf.bak)?"; then
        sudo cp /etc/pacman.conf /etc/pacman.conf.bak
        sudo install -Dm644 configs/pacman/pacman.conf /etc/pacman.conf
        echo "pacman.conf placed"
    fi

    if ask "Install Secure Boot hook (sbctl must already be set up, ESP at /boot/efi)?"; then
        install_packages sbctl
        sudo install -Dm755 configs/pacman/secureboot-update.sh /usr/local/bin/secureboot-update.sh
        sudo install -Dm644 configs/pacman/99-secureboot-copy.hook /etc/pacman.d/hooks/99-secureboot-copy.hook
        echo "Secure Boot hook installed"
    fi
}

function configure_packages {
    echo "Installing essential packages"
    install_packages "${cmd_packages[@]}"

    if ask "Set up neovim?"; then
        configure_nvim
    fi

    if ask "Set up vim?"; then
        configure_vim
    fi

    if ask "Install gui?"; then
        install_gui
        GUIBOOL=true
    else
        echo "You chose no"
    fi
}

function configure_git {
    cp configs/gitconfig "$HOME/.gitconfig"
}

function configure_wallpapers {
    mkdir -p "$HOME/.local/share"
    cp -r wallpapers "$HOME/.local/share/"
}


##############################
#### Starting main Script ####
##############################

if [[ $EUID -eq 0 ]]; then
    echo "Please run this script as your normal user, not as root"
    exit 1
fi

linux_os=""
linux_os_family=""
if [[ -r /etc/os-release ]]; then
    # shellcheck source=/dev/null
    linux_os=$(. /etc/os-release && echo "${ID:-}")
    # shellcheck source=/dev/null
    linux_os_family=$(. /etc/os-release && echo "${ID_LIKE:-}")
fi

if [[ "$linux_os" == "arch" ]] || [[ " $linux_os_family " == *" arch "* ]]; then
    echo "Arch Linux detected"
    configure_pacman
    sudo pacman -Syu
    configure_packages
    configure_git
    cp configs/bashrc "$HOME/.bashrc"
    place_config fastfetch
    if [[ $GUIBOOL = true ]]; then
        place_config alacritty
        place_config conky
        place_config dunst
        configure_wallpapers
    else
        echo "No gui installed so no extra configs necessary"
    fi
else
    echo "This is no arch distro"
    exit 1
fi
