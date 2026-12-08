#!/bin/bash -e
install -d -m 0755 "${ROOTFS_DIR}/etc/skel/.config/labwc" \
  "${ROOTFS_DIR}/etc/skel/.config/waybar" \
  "${ROOTFS_DIR}/etc/skel/.config/wofi" \
  "${ROOTFS_DIR}/usr/share/applications" \
  "${ROOTFS_DIR}/usr/share/kaitos"
cp -a files/labwc/. "${ROOTFS_DIR}/etc/skel/.config/labwc/"
cp -a files/waybar/. "${ROOTFS_DIR}/etc/skel/.config/waybar/"
cp -a files/wofi/. "${ROOTFS_DIR}/etc/skel/.config/wofi/"
cp -a files/applications/. "${ROOTFS_DIR}/usr/share/applications/"
install -m 0644 files/kaitos/kaitos-settings.py "${ROOTFS_DIR}/usr/share/kaitos/kaitos-settings.py"
chmod 0755 "${ROOTFS_DIR}/etc/skel/.config/labwc/autostart"
# Enable NetworkManager in the target image for Wi-Fi and Ethernet management.
mkdir -p "${ROOTFS_DIR}/etc/systemd/system/multi-user.target.wants"
ln -sf /lib/systemd/system/NetworkManager.service "${ROOTFS_DIR}/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
