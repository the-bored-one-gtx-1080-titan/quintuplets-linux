#!/usr/bin/env bash
set -euo pipefail

# Post-installation script for Quintuplets Linux ISO

log() { echo "[QUINTUPLETS] $*"; }

log "Configuring system..."

# Enable essential systemd services
systemctl enable systemd-networkd systemd-resolved
systemctl enable getty@tty1

# Network configuration (DHCP)
mkdir -p /etc/systemd/network
cat > /etc/systemd/network/20-dhcp.network << 'EOF'
[Match]
Name=en* eth* wlan*

[Network]
DHCP=yes
IPv6PrivacyExtensions=yes
EOF

# Resolved config
mkdir -p /etc/systemd/resolved.conf.d
cat > /etc/systemd/resolved.conf.d/dns.conf << 'EOF'
[Resolve]
DNS=1.1.1.1 8.8.8.8
DNSOverTLS=yes
EOF

# Create quintuplets user
useradd -m -G wheel,video,input,seat -s /bin/bash quintuplets
echo "quintuplets:quintuplets" | chpasswd
echo "root:quintuplets" | chpasswd

# Sudo configuration
echo "%wheel ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/wheel

# Apply default theme (Ichika)
mkdir -p /etc/quintuplets
cat > /etc/quintuplets/theme.conf << 'EOF'
theme=ichika
EOF

# Bootloader configuration
if [ "$(uname -m)" = "x86_64" ]; then
    log "Installing GRUB for x86_64..."
    grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Quintuplets --recheck
    grub-mkconfig -o /boot/grub/grub.cfg
else
    log "Installing GRUB for ARM64 (Pi 4)..."
    mkdir -p /boot/efi
    grub-install --target=arm64-efi --efi-directory=/boot/efi --bootloader-id=Quintuplets --recheck
    grub-mkconfig -o /boot/grub/grub.cfg

    # Pi 4 specific: config.txt and cmdline.txt
    cat > /boot/config.txt << 'EOF'
kernel=Image
initramfs initramfs-linux.img followkernel
arm_64bit=1
enable_gic=1
dtoverlay=vc4-kms-v3d
max_framebuffers=2
gpu_mem=64
EOF

    cat > /boot/cmdline.txt << 'EOF'
root=PARTUUID=$(blkid -s PARTUUID -o value /dev/mmcblk0p2) rw rootwait console=serial0,115200 console=tty1
EOF
fi

# Initramfs
log "Generating initramfs..."
mkinitcpio -P

# Set hostname
echo "quintuplets" > /etc/hostname

# Hosts file
cat > /etc/hosts << 'EOF'
127.0.0.1   localhost
::1         localhost
127.0.1.1   quintuplets.localdomain quintuplets
EOF

# Locale
echo "LANG=C.UTF-8" > /etc/locale.conf
echo "en_US.UTF-8 UTF-8" > /etc/locale.gen
locale-gen

# Timezone
ln -sf /usr/share/zoneinfo/UTC /etc/localtime

# Font and keymap
mkdir -p /etc/vconsole.conf
cat > /etc/vconsole.conf << 'EOF'
FONT=ter-v16b
KEYMAP=us
EOF

# Compositor autostart for quintuplets user
mkdir -p /home/quintuplets/.config/autostart
cat > /home/quintuplets/.config/autostart/quintuplets-compositor.desktop << 'EOF'
[Desktop Entry]
Type=Application
Name=Quintuplets Compositor
Exec=quintuplets-compositor
Hidden=false
X-GNOME-Autostart-enabled=true
EOF

chown -R quintuplets:quintuplets /home/quintuplets/.config

# Theme assets
log "Installing theme assets..."
mkdir -p /usr/share/quintuplets/themes
# Wallpapers would be copied here from quintuplets-themes package

# SDDM theme (if using SDDM)
if [ -d /usr/share/sddm/themes ]; then
    mkdir -p /usr/share/sddm/themes/quintuplets
    # SDDM theme files would go here
fi

log "Configuration complete!"