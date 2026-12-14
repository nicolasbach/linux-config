# Linux Setup

Personal Configuration and Setup Script

Edit: Install script is untested since moving to neovim and hyprland. When I have time I will test it

This is a personal repository. The install script is only intended to work on baseline arch linux and nothing else.

The focus is to keep track of all needed packages. The install script isn't tested on a new system!

## Usage

```
git clone https://github.com/nicolasbach/linux-config.git ~/.local/share/linux-config
cd ~/.local/share/linux-config
./install_script.sh
```

Run it as your normal user, not as root. Configs are symlinked from the repository into `~/.config`, so keep the repository where you cloned it.

# Dotfiles
 
Trying to keep track of all dotfiles to have a fast rollout if necessary

# Configs

Configurations for specific applications like alacritty or i3


# Packages
```
packages/
├── 01_cmd_basic
├── 02_wm_basic
├── 03_wayland
├── 03_x11
├── 05_desktop
├── 05_flatpaks
├── 10_nvim
└── 10_vim
```

- **cmd_basic**: Basic utilities (must have for me)
- **wm_basic**: essential gui packages I need and don't depend on X11 or Wayland
- **wayland**: packages for wayland installation (in this case hyprland)
- **x11**: packages for X11 Installation (in this case i3)
- **desktop**: Desktop Packages I usually need like mail client or browser
- **flatpaks**: necessary flatpaks
- **nvim**: additional packages need for neovim
- **vim**: additional packages need for vim

# Wallpapers
 Wallpapers are from [this](https://github.com/dharmx/walls/tree/main) Github-Repository. Just saving the ones I need in here to save time on re-searching my wallpapers in that repo
