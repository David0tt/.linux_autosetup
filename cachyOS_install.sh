#!/usr/bin/env bash

# cd ~/
# git clone https://github.com/David0tt/.linux_autosetup
# Optional: switch to appropriate branch
# bash cachyOS_install.sh

# Command tracing, to show the commands that are run
set -x


sudo pacman -Syu

packages=(
    # basics
    git ncdu htop alacritty micro fish curl wget # code


    # file managemers
    dolphin kio pcmanfm

    # Cloud Services
    rclone opencloud-desktop nextcloud-client

    # Backups
    restic

    # General Usage
    keepassxc blender mpv libreoffice-still texlive-meta qbittorrent zotero thunderbird thunderbird-i18n-de obsidian telegram-desktop
    
    # Optional general usage
    musescore plasma-camera

    # Communication
    teamspeak3 discord spotify-launcher
    
    # MISC
    docker docker-compose
    openrgb
    xorg-xeyes
    gammastep # To enable custom night-light toggle
    hunspell-de hyphen-de mythes-de # libreoffice german language support
    # isoimagewriter # To write iso images to devices, e.g. for OS installs
    # hermes-agent-desktop

    # Build dependencies for st
    base-devel libx11 libxft fontconfig

    # screenshare
    pipewire pipewire-pulse wireplumber xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk fuzzel

    # screen recording
    wf-recorder

    # Be careful installing any untrusted applications from the AUR!
    paru

    # Fixes
    jre17-openjdk # LibreOffice depends on this
)

sudo pacman -S --needed "${packages[@]}"

# openrgb: To manage my LED keyboard
# rclone: for google drive sync
# paru -S visual-studio-code-bin # The microsoft distributed version
# sudo pacman -S zed # alternative text editor
# sudo pacman -S iotop # show disk usage
# sudo pacman -S pdfarranger # Combine PDF document pages

# File Manager options: thunar, PCManFM, dolphin
# After some benchmarking, i found PCManFM and thunar are an order of magnitude faster than dolphin
# PCManFM appears to be ~20% faster than thunar

# Install the microsoft branded vscode, since the remote development extensions are proprietary and only work there
# Otherwise, the pacman districbuted code (Code - OSS) should be preferred!
paru -S visual-studio-code-bin


################################################################################
###  st terminal
################################################################################
cd ~/.linux_autosetup
mkdir -p program_installation
cd ~/.linux_autosetup/program_installation

# (st) minimal terminal (always used for fzf program search (with mod+d))
git clone https://git.suckless.org/st
cd st

CONFIG_FILE='config.def.h'
# Change font size from 12 to 30
sed -i 's/static char \*font = "Liberation Mono:pixelsize=12:antialias=true:autohint=true";/static char *font = "Liberation Mono:pixelsize=18:antialias=true:autohint=true";/' "$CONFIG_FILE"
# Change keybindings to allow zooming with ctrl +/-
sed -i 's/{ TERMMOD, XK_Prior, zoom, {.f = +1} },/{ ControlMask, XK_plus, zoom, {.f = +1} },/' "$CONFIG_FILE"
sed -i 's/{ TERMMOD, XK_Next, zoom, {.f = -1} },/{ ControlMask, XK_minus, zoom, {.f = -1} },/' "$CONFIG_FILE"
sudo make clean install
# Local installation (into ~/.local/bin):
# make clean install PREFIX=$HOME/.local
# echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc



# Python (miniforge)
wget "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-$(uname)-$(uname -m).sh"
bash Miniforge3-$(uname)-$(uname -m).sh -b -u
rm Miniforge3-$(uname)-$(uname -m).sh

# Initialize shell
~/miniforge3/bin/conda init
~/miniforge3/bin/conda init fish

# If conda startup is slow might want to wrap the conda initialization in a `function conda_init` and set the `alias mamab_init=conda_init`


################################################################################
###  General Settings
################################################################################

# Docker
sudo systemctl enable docker.socket # Note: docker.socket starts docker on use, while docker.service starts it at boot time
sudo systemctl start docker.socket
sudo usermod -aG docker "$USER"

# Set the Git commit identity
git_user_name=''
git_user_email=''
while [[ -z "$git_user_name" ]]; do
    read -r -p "Git user name: " git_user_name
done
while [[ -z "$git_user_email" ]]; do
    read -r -p "Git email address: " git_user_email
done
git config --global user.name "$git_user_name"
git config --global user.email "$git_user_email"
# Set VSCode as git difftool and mergetool (show diffs with git difftool <file> / git mergetool)
git config --global diff.tool vscode
git config --global difftool.vscode.cmd 'code --wait --diff "$LOCAL" "$REMOTE"'
git config --global difftool.prompt false
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait --merge $REMOTE $LOCAL $BASE $MERGED'
git config --global init.defaultBranch main
git config --global core.editor "code --wait"



# Set Screen Scaling:
kscreen-doctor --outputs # To find the screen
kscreen-doctor output.DP-3.scale.1.8
kscreen-doctor output.DP-2.scale.1.8


# Settings:
mkdir -p ~/.config/fish
rm -f ~/.config/fish/config.fish
ln -s ~/.linux_autosetup/config_files/fish/config.fish ~/.config/fish/config.fish

# mpv
mkdir -p ~/.config/mpv/
ln -s ~/.linux_autosetup/config_files/mpv/input.conf ~/.config/mpv/input.conf


# Alacritty
mkdir -p ~/.config/alacritty/
rm -rf ~/.config/alacritty/
mkdir -p ~/.config/alacritty/
ln -s ~/.linux_autosetup/config_files/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml

# Micro text editor: install the Atom Dark theme with a darker background; Enable forward/backward kill word
mkdir -p ~/.config/micro/colorschemes
ln -sfn ~/.linux_autosetup/config_files/micro/colorschemes/atom-dark.micro ~/.config/micro/colorschemes/atom-dark.micro
ln -sfn ~/.linux_autosetup/config_files/micro/bindings.json ~/.config/micro/bindings.json
ln -sfn ~/.linux_autosetup/config_files/micro/init.lua ~/.config/micro/init.lua
ln -sfn ~/.linux_autosetup/config_files/micro/settings.json ~/.config/micro/settings.json

# Put the VSCode - OSS config files into the appropriate locations
mkdir -p ~/.config/Code\ -\ OSS/User
rm -f ~/.config/Code\ -\ OSS/User/keybindings.json
ln -s ~/.linux_autosetup/config_files/VSCode/vscode_linux_keybindings.json ~/.config/Code\ -\ OSS/User/keybindings.json
rm -f ~/.config/Code\ -\ OSS/User/settings.json
ln -s ~/.linux_autosetup/config_files/VSCode/settings.json ~/.config/Code\ -\ OSS/User/settings.json
# Snippets:
rm -rf ~/.config/Code\ -\ OSS/User/snippets
ln -s ~/.linux_autosetup/config_files/VSCode/snippets ~/.config/Code\ -\ OSS/User/snippets
# Prompts:
rm -rf ~/.config/Code\ -\ OSS/User/prompts
ln -s ~/.linux_autosetup/config_files/VSCode/prompts ~/.config/Code\ -\ OSS/User/prompts

# # Put the VSCode config files into the appropriate locations
rm -f ~/.config/Code/User/keybindings.json
ln -s ~/.linux_autosetup/config_files/VSCode/vscode_linux_keybindings.json ~/.config/Code/User/keybindings.json
rm -f ~/.config/Code/User/settings.json
ln -s ~/.linux_autosetup/config_files/VSCode/settings.json ~/.config/Code/User/settings.json
# Snippets:
ln -s ~/.linux_autosetup/config_files/VSCode/snippets ~/.config/Code/User/snippets
# Prompts:
ln -s ~/.linux_autosetup/config_files/VSCode/prompts ~/.config/Code/User/prompts


# enable ctrl+backspace removal of words
echo '"\C-h": backward-kill-word' >> ~/.inputrc 


# Set alacritty as terminal:
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication alacritty
kwriteconfig6 --file kdeglobals --group General --key TerminalService Alacritty.desktop
kbuildsycoca6


################################################################################
###  Sway installation
################################################################################
packages=(
    sway

    # sway basics
    swaybg swayidle swaylock gtklock

    # Status bar
    waybar network-manager-applet blueman pavucontrol playerctl

    # Alternative: i3status as status bar:
    # i3status dex network-manager-applet brightnessctl flameshot

    # Screenshots
    grim slurp
    tesseract tesseract-data-eng tesseract-data-deu # for OCR screenshot

    # clipboard
    wl-clipboard cliphist wtype fzf

    j4-dmenu-desktop # Needed for st+fzf program search menu
    bc # Needed for sway_grid.sh
    dex # Used to automatically start programs specified in ~/.config/autostart/ and /etc/xdg/autostart/
    qt5-wayland qt6-wayland # Install wayland plugins for qt, to make e.g. keepass start using wayland, not X11/XWayland

    mako libnotify # notification daemon and notify-send

    # External monitor brightness popup slider:
    ddcutil yad

    # Build dependencies for the custom multi-format clipboard helper
    wayland wayland-protocols pkgconf

    # Workspace Icon Daemon
    python python-pip cairo procps-ng
)

sudo pacman -S --needed "${packages[@]}"

# wl-copy can publish only one MIME type. This repository's small helper uses
# Sway's data-control protocol to publish image and file formats together.
clipboard_helper_dir="${HOME}/.linux_autosetup/src/screenshot_clipboard"
make -C "${clipboard_helper_dir}" clean all
make -C "${clipboard_helper_dir}" install PREFIX="${HOME}/.local"

# Sway config
rm -rf ~/.config/sway/
# mkdir -p ~/.config/sway/
ln -s ~/.linux_autosetup/config_files/sway/ ~/.config/

# Fuzzel application launcher
mkdir -p ~/.config/fuzzel
ln -sfn ~/.linux_autosetup/config_files/fuzzel/fuzzel.ini ~/.config/fuzzel/fuzzel.ini

# cat ~/.Xresources >> ~/.Xdefaults

rm -rf ~/.config/waybar/
# mkdir -p ~/.config/waybar/
ln -s ~/.linux_autosetup/config_files/waybar/ ~/.config/

# Mako notification daemon
mkdir -p ~/.config/mako
ln -sfn ~/.linux_autosetup/config_files/mako/config ~/.config/mako/config


# Set gwenview as default image viewer
xdg-mime default org.kde.gwenview.desktop image/png image/jpeg image/gif image/webp image/avif image/svg+xml

################################################################################
###  Fixes for Wayland
################################################################################

# Make programs more likely to start using Wayland instead of XWayland (e.g. discord)
# When started from terminal
fish -c 'set -Ux ELECTRON_OZONE_PLATFORM_HINT wayland'
# fish -c 'set -Ue ELECTRON_OZONE_PLATFORM_HINT' # undo

# When started from anywhere else
mkdir -p ~/.config/environment.d/
echo "ELECTRON_OZONE_PLATFORM_HINT=wayland" > ~/.config/environment.d/90-electron-wayland.conf
echo "# The following is to make firefox correctly inhibit idle screen timeout." >> ~/.config/environment.d/90-electron-wayland.conf
echo "# It could become unnecessary in the future, if this precedence changes: https://bugzilla.mozilla.org/show_bug.cgi?id=2017575" >> ~/.config/environment.d/90-electron-wayland.conf
echo "MOZ_WAKE_LOCK_TYPE=WaylandIdleInhibit" >> ~/.config/environment.d/90-electron-wayland.conf
echo 'export MOZ_WAKE_LOCK_TYPE=WaylandIdleInhibit' >> ~/.profile
# rm ~/.config/environment.d/90-electron-wayland.conf # undo

# Use KDE's platform integration for Qt applications. -> Makes KDE apps respect the KDE platform integration and spawn in dark mode
fish -c 'set -Ux QT_QPA_PLATFORMTHEME KDE'

# Make KDE/Qt applications use the KDE color scheme outside Plasma as well.
ln -sf ~/.linux_autosetup/config_files/environment.d/91-kde-qt-theme.conf ~/.config/environment.d/91-kde-qt-theme.conf

# Force Spotify to run on Wayland. Its Chromium/CEF backend prefers X11 when
# DISPLAY is set, even if WAYLAND_DISPLAY and XDG_SESSION_TYPE say Wayland.
mkdir -p ~/.local/bin
ln -sfn ~/.linux_autosetup/config_files/spotify-launcher/spotify-launcher ~/.local/bin/spotify-launcher





################################################################################
###  Development tools
################################################################################


# # Copilot-Cli
# curl -fsSL https://gh.io/copilot-install | bash

# OpenAI Codex:
curl -fsSL https://chatgpt.com/codex/install.sh | sh

# Claude Code: 
curl -fsSL https://claude.ai/install.sh | bash

# Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

# Workspace Icon Daemon
git clone https://github.com/David0tt/workspace-icon-daemon \
    ~/.linux_autosetup/program_installation/workspace-icon-daemon
python3 -m venv ~/.local/share/workspace-icon-daemon/venv
~/.local/share/workspace-icon-daemon/venv/bin/python -m pip install \
    ~/.linux_autosetup/program_installation/workspace-icon-daemon


# VSCode programmatically install all extensions
# ms-python.black-formatter \
# jeanp413.open-remote-ssh
# vadimcn.vscode-lldb
# ms-vscode.cpptools
extensions=(
  ms-python.python
  ms-python.pylint
  charliermarsh.ruff
  rust-lang.rust-analyzer
  ms-toolsai.jupyter
  james-yu.latex-workshop
  yzhang.markdown-all-in-one
  yzane.markdown-pdf
  ms-vscode-remote.vscode-remote-extensionpack
  eamodio.gitlens
)

for extension in "${extensions[@]}"; do
    echo "Installing $extension..."
    code --install-extension "$extension" --force
done

echo "All VSCode extensions installed."


# enable GCR SSH agent
systemctl --user enable --now gcr-ssh-agent.socket


# Install NVIDIA container runtime:
sudo pacman -S nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
# verify: docker run --rm --runtime=nvidia --gpus all ubuntu nvidia-smi

# CUDA:
sudo pacman -S cuda


# Screenshare
# Set up fuzzel for screen selection
mkdir -p ~/.config/xdg-desktop-portal-wlr
ln -sfn ~/.linux_autosetup/config_files/xdg-desktop-portal-wlr/config ~/.config/xdg-desktop-portal-wlr/config



# # Syncthing
# sudo pacman -S syncthing
# systemctl --user enable --now syncthing.service

# # RustDesk
# sudo pacman -S paru
# paru -S rustdesk # CARE: this does not work non-interactively


# # Phoronix Test Suite (Optional for Benchmarking)
# paru -S phoronix-test-suite
# phoronix-test-suite benchmark unigine-heaven


# # CUPS pdf printer for print-to-pdf functionality
# sudo pacman -S cups cups-pdf
# sudo systemctl enable --now cups.service
# # Navigate to http://localhost:631
# # -> Administration -> Enter username + pw -> Add Printer -> Select PDF printer
# # -> Make: generic, Model: Generic CUPS-PDF Printer (no options) (en)

# # Bambu Studio
# sudo pacman -S flatpak
# flatpak install flathub com.bambulab.BambuStudio
# # To fix scaling:
# flatpak override --user --env=GDK_SCALE=1 --env=GDK_DPI_SCALE=0.8 com.bambulab.BambuStudio

################################################################################
###  Post installation settings
################################################################################
# - KDE Plasma Settings
#   - set alacritty as terminal shortcut in KDE: 
#     - Mod -> Search "shortcuts" -> Add New -> alacritty -> set ctrl+alt+T
#   - Enable HDR in KDE Plasma
#     - on the desktop, right-click -> Display configuration -> check Enable HDR
#     - calibrate HDR Brightness
#   
#   - Desktop setup:
#     - right click on desktop -> Desktop and Wallpaper 
#         -> Layout: Folder View
#         -> Wallpaper type: Plain Color -> Black
#   - Install KDE plasma integration in firefox:
#     - https://addons.mozilla.org/en-US/firefox/addon/plasma-integration/
#   - Hotkeys in KDE Plasma
#     - Can set hotkeys manually using the settings -> shortcuts utility
#     - Or use the symlinked config file:
#       - Settings change too much between KDE versions -> One needs to manually set the shortcuts
#   - Optional: Krohnkite setup for tiling WM like behavior in KDE Plasma:
#     - Search KWin Scripts -> Get New -> Krohnkite
#     - Go to Krohnkite settings ("Configure")
#       - Layouts: Set all to 0, except Binary Tree to 1
#       - Geometry: Set all gaps to 6px
# 
# - Set up Zotero login / file storage
# - Log into firefox account for sync
# - Log into NextCloud / OpenCloud


# # Correct Sway Startup:
# you need to manually add the --unsupported-gpu flag to the Exec command to prevent the 
# warning message, and you need to start with vulkan as renderer to enable HDR Win 
# 
#     sudo nano /usr/share/wayland-sessions/sway.desktop
# 
#     Exec=sway -> Exec=env WLR_RENDERER=vulkan sway --unsupported-gpu
#


# # On Surface Pro 9: Enable keyboard drivers at LUKS drive encryption unlock to enable keyboard input
# sudo nano /etc/mkinitcpio.conf
# # Edit the line MODULES=() to 
# # MODULES=(pinctrl_tigerlake intel_lpss intel_lpss_pci 8250_dw surface_aggregator surface_aggregator_registry surface_aggregator_hub surface_hid_core surface_hid)
# sudo limine-mkinitcpio
# # on next reboot it should work


# # WinApps (for Windows office apps almost natively in linux)
# # (following github.com/winapps-org/winapps and https://github.com/winapps-org/winapps/blob/main/docs/docker.md)
# # Get windows Docker Container:
# cd ~/.config/
# git clone https://github.com/winapps-org/winapps.git
# cd winapps
# docker compose --file ./compose.yaml up
# # Dependencies:
# sudo pacman -Syu --needed -y curl dialog freerdp git iproute2 libnotify openbsd-netcat
# # Create the winapps config file, following the tutorial
# nano ~/.config/winapps/winapps.conf
# # Safeguard the windows PW:
# chown $(whoami):$(whoami) ~/.config/winapps/winapps.conf
# chmod 600 ~/.config/winapps/winapps.conf
# # Adapt RDP_SCALE to 180, and choose some random RDP_PASS
# bash
# bash <(curl https://raw.githubusercontent.com/winapps-org/winapps/main/setup.sh)
# # Now in the RDP client (noVNC browser window), install Office365
# # Run application discovery again: 
# winapps-setup --user --add-apps
# # To add additional folder locations edit the following line in ~/.config/winapps/winapps.conf
# # (e.g. i have added the mount for /data)
# # RDP_FLAGS="/cert:tofu /sound /microphone +home-drive /a:drive,data,/data"


# # rclone (for Google Drive mount)
# rclone config
# -> new remote
# -> name: google_drive
# -> storage: drive
# -> create a client id following the link
# After the last step it will say that verification is needed, but this can be skipped and will produce a warning in the OAuth authentication later, which can be ignored
# Then continue through the whole setup
# Afterwards you can test the connection using: rclone lsd google_drive:
#
# # Create the local sync folder and clone: 
# mkdir -p ~/GoogleDrive
#
# # Just mount (this is like streaming mode)
# rclone mount google_drive: ~/GoogleDrive
#
# # To just download everything:
#     rclone sync gdrive: ~/GoogleDrive \
#         --progress \
#         --transfers 8 \
#         --checkers 16
#
# # Make this a persistent automatic mount at startup:
# mkdir -p ~/.config/systemd/user
# nano ~/.config/systemd/user/rclone-google-drive.service
# # Put this: 
# 
# [Unit]
# Description=Google Drive rclone mount
# Wants=network-online.target
# After=network-online.target
# 
# [Service]
# Type=simple
# 
# ExecStart=/usr/bin/rclone mount google_drive: %h/GoogleDrive \
#     --config=%h/.config/rclone/rclone.conf \
#     --cache-dir=%h/.cache/rclone \
#     --vfs-cache-mode=full
# 
# ExecStop=/usr/bin/fusermount3 -u %h/GoogleDrive
# 
# Restart=on-failure
# RestartSec=5
# 
# [Install]
# WantedBy=default.target
# 
# # Run:
# systemctl --user daemon-reload
# systemctl --user enable --now rclone-google-drive.service
# 
# Check: 
# systemctl --user enable --now rclone-google-drive.service
# ls ~/GoogleDrive



# # Virtualization (linux lite)
# # Instructions following: https://chatgpt.com/c/6a985071-0ddc-83ed-a8af-bfc5e3ee8bc7
# # Prerequisites: 
# # lscpu | grep Virtualization # check VT-x or AMD-V is available
# # lsmod | grep kvm # check kvm and kvm_intel or kvm_amd is available
# 
# # Dependencies:
# # qemu-full (Quick Emulator): Machine Emulator and Virtualizer
# # virt-manager (Virtual Machine Manager): desktop user interface for managing VMs through libvirt
# # edk2-ovmf: UEFI firmware package for virtual machines
# # swtpm (Software Trusted Platform Module) is optional, and only really needed for Windows VMs
# sudo pacman -S qemu-full virt-manager libvirt dnsmasq edk2-ovmf swtpm
# 
# # Enable libvirt
# sudo systemctl enable --now libvirtd.service
# sudo systemctl enable --now libvirtd.socket
# # verify: systemctl status libvirtd.service
# # Add user to libvirt group
# sudo usermod -aG libvirt $USER
# 
# # Set up libvirt networking
# sudo virsh net-start default
# sudo virsh net-autostart default
# 
# # launch virt-manager (Virtual Machine Manager)
# # -> New Virtual Machine
# # -> Go through all the setup, Maybe select a different location for the virtual disk
# 
# # Fix: allow traffic from the vm through ufw
# sudo ufw allow in on virbr0
# sudo ufw route allow in on virbr0
# sudo ufw reload
# 
# # -> Update the VM -> Install anything I want 
# 
# # Shared Folder setup:
# # Use a shared folder on the host
# # Shut down the VM
# cd /data
# mkdir -p VMShare
# # In virt-manager: for the VM, Show virtual hardware details
# # Memory -> enable Shared Memory
# # Add Hardware -> Filesystem (Driver: virtiofs; Source path: PATH/TO/VMShare; Target path: hostshare) # Note that `hostshare` is a mount tag and needs to be called exactly that
# # Start the VM; in the VM:
# sudo mkdir -p /mnt/hostshare
# sudo mount -t virtiofs hostshare /mnt/hostshare
# sudo nano /etc/fstab 
# # Add: 
# # hostshare  /mnt/hostshare  virtiofs  defaults  0  0
# sudo mount -a # test before rebooting
# 
# # Shared Clipboard
# # in the VM:
# sudo apt update
# sudo apt install spice-vdagent
# # Power off
# # In VM settings (hardware configuration):
# # Should have Display Spice, rather than VNC; Should also have SPICE agent channel: Channel spice or Channel spicevmc
#
# # Improve Graphics performance (e.g. video playback)
# In VM hardware settings:
# Video Virtio -> Model: Virtio; 3d acceleration check
# Display Spice -> Type: Spice Server; Listen type: none; OpenGL: check; select the appropriate graphics adapter

# # Set up openrgb for my LED keyboard:
# Start openrgb
# Set the profile as you want it
# Save the profile  as "default_startup"


# # Meta Quest 3 Setup NOT YET WORKING!
# # install steam
# sudo pacman -S steam
# 
# # Then in steam, install SteamVR
# 
# 
# # Install cuda (needed as alvr dependency)
# sudo pacman -S cuda
# 
# # Install alvr
# paru -S alvr-git
# 
# Add ~/.local/share/Steam/steamapps/common/SteamVR/bin/vrmonitor.sh %command% to the launch options of SteamVR (SteamVR -> Manage/Right Click -> Properties -> General -> Launch Options).


# # Installing Games
# Install cachyOS gaming meta packages (includes wine/proton + steam and heroic game launcher)
# sudo pacman -S cachyos-gaming-meta cachyos-gaming-applications
# 
# Then just open steam and install games.
# Sometimes troubleshooting (e.g. launch options, proton version) is required, but normally the launcher should just take care of this
#
# To make sure the game is run in the appropriate resolution on wayland, with HDR: 
# - Use the cachyOS proton (this one implements HDR features not implemented in the other proton options yet)
#   -> Game launch options -> Compatability -> "Force use of a specific steam play compatability tool" -> cachyOS-proton
# - Add this to the launch options:
#   PROTON_ENABLE_WAYLAND=1 DXVK_HDR=1 mangohud %command%
#
# If everything is set up correctly, HDR should be available in the game options, and screen resolution should match the true resolution
# 
#
# - To get a FPS performance hud, you can use mangohud: 
#   PROTON_ENABLE_WAYLAND=1 DXVK_HDR=1 mangohud %command%


# Edu VPN
# following arch instructions from https://docs.eduvpn.org/client/linux/installation.html#arch-unofficial
# 
#     curl https://app.eduvpn.org/linux/v4/deb/app+linux@eduvpn.org.asc | gpg --import -
#     paru -S python-eduvpn-client
