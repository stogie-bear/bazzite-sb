#!/bin/bash
set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

# 1. Install Brave Origin from Brave's official RPM repository
curl -fsSLo /etc/yum.repos.d/brave-browser.repo https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
dnf5 install -y brave-origin
rm -f /etc/yum.repos.d/brave-browser.repo

# 2. Install LACT (AMD GPU control) + Virtualization & Container tools
dnf5 install -y \
  lact \
  libvirt \
  virt-manager \
  qemu-kvm \
  edk2-ovmf \
  swtpm \
  docker-cli \
  docker-compose

# 3. Clean up DNF cache
dnf5 clean all

# 4. Enable system daemons and first-boot Flatpak installer
systemctl enable lactd.service
systemctl enable libvirtd.service
systemctl enable podman.socket
systemctl enable custom-flatpak-setup.service
