#!/bin/bash
set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

# 1. Install Brave Origin from Brave's official RPM repository
curl -fsSLo /etc/yum.repos.d/brave-browser.repo https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
dnf5 install -y brave-origin
# Install COSMIC Desktop alongside Plasma (keep SDDM as display manager)
dnf5 group install -y cosmic-desktop
rm -f /etc/yum.repos.d/brave-browser.repo

# 2. Install Virtualization & Container tools
dnf5 install -y \
  libvirt \
  virt-manager \
  qemu-kvm \
  edk2-ovmf \
  swtpm \
  docker-cli \
  docker-compose

# 3. Install native Fedora ROCm user-space libraries (HIP + OpenCL)
dnf5 install -y \
  rocm-hip \
  rocm-opencl \
  rocm-clinfo \
  rocminfo \
  rocm-smi

# 4. Clean up DNF cache
dnf5 clean all

# 5. Enable system daemons and first-boot Flatpak installer
systemctl enable libvirtd.service
systemctl enable podman.socket
systemctl enable custom-flatpak-setup.service
systemctl disable cosmic-greeter.service greetd.service || true
systemctl enable sddm.service
