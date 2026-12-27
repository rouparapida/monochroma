#!/bin/bash

set -e

cat << 'EOF'
  __  __                        _                               
 |  \/  |                      | |                              
 | \  / | ___  _ __   ___   ___| |__  _ __ ___  _ __ ___   __ _ 
 | |\/| |/ _ \| '_ \ / _ \ / __| '_ \| '__/ _ \| '_ ` _ \ / _` |
 | |  | | (_) | | | | (_) | (__| | | | | | (_) | | | | | | (_| |
 |_|  |_|\___/|_| |_|\___/ \___|_| |_|_|  \___/|_| |_| |_|\__,_|

EOF

echo "System update"
sudo pacman -Syyuu --noconfirm

echo "Installing fonts and themes"
sudo pacman -S --needed --noconfirm \
    noto-fonts \
    noto-fonts-emoji \
    ttf-dejavu \
    ttf-jetbrains-mono-nerd \
    inter-font \
    nwg-look

echo "Installing Wayland and Hyprland core"
sudo pacman -S --needed --noconfirm \
    hyprland \
    qt5-wayland \
    qt6-wayland \
    xdg-desktop-portal \
    xdg-desktop-portal-hyprland \
    polkit-gnome \
    sddm

echo "Installing desktop components"
sudo pacman -S --needed --noconfirm \
    quickshell \
    awww \
    hyprlock \
    hyprshot \
    hyprsunset \
    hyprpicker \
    wl-clipboard \
    cliphist \
    brightnessctl

echo "Installing audio and media codecs"
sudo pacman -S --needed --noconfirm \
    pipewire \
    pipewire-audio \
    pipewire-alsa \
    pipewire-pulse \
    wireplumber \
    pavucontrol \
    ffmpeg \
    gstreamer \
    gst-libav \
    gst-plugins-bad \
    gst-plugins-ugly
    
echo "Installing system and network tools"
sudo pacman -S --needed --noconfirm \
    networkmanager \
    ufw \
    gvfs \
    gvfs-mtp \
    gvfs-afc \
    usbutils \
    android-udev \
    dosfstools

echo "Installing terminal and utilities"
sudo pacman -S --needed --noconfirm \
    pacman-contrib \
    kitty \
    fish \
    fastfetch \
    nano \
    nano \
    btop \
    unzip \
    unrar \
    zip \
    p7zip

echo "Installing applications and gaming"
sudo pacman -S --needed --noconfirm \
    firefox \
    mpv \
    nautilus \
    file-roller \
    gamemode \
    wine \
    wine-gecko \
    wine-mono \
    winetricks

echo "Creating user directories"
mkdir -p \
    ~/Documents \
    ~/Downloads \
    ~/Music \
    ~/Games \
    ~/Videos \
    ~/Pictures \
    ~/Pictures/Wallpapers \
    ~/Projects \
    ~/.themes \
    ~/.icons \
    ~/.scripts

echo "Copying dotfiles to user directories"
if cp -r config/. "$HOME/.config/" && \
     cp -r themes/. "$HOME/.themes/" && \
     cp -r icons/. "$HOME/.icons/" && \
     cp -r scripts/. "$HOME/.scripts/" && \
     cp -r wallpapers/. "$HOME/Pictures/Wallpapers" && \
        echo "Success! All dotfiles were successfully copied."
else
        echo "ERROR: Failed to copy the dotfiles."
fi

echo "Final touches"
sudo systemctl enable NetworkManager
sudo systemctl start NetworkManager

sudo systemctl enable ufw
sudo systemctl start ufw

sudo systemctl enable sddm

systemctl --user daemon-reexec

awww img ~/Pictures/Wallpapers/SimpleRiver.jpg

echo "Dependencies are installed. Please follow the post-installation steps to complete the setup"
