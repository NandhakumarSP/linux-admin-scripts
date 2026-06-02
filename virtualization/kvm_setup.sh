#!/bin/bash
#
# KVM headless setup for Ubuntu 20.04/22.04 (no GUI).
# Installs QEMU/KVM + libvirt, verifies virtualization support, and adds
# regular users to the libvirt group.
#
# Usage: sudo ./kvm_setup.sh

set -euo pipefail
IFS=$'\n\t'

check_cpu_virtualization() {
    echo "==> Checking CPU virtualization support..."
    VIRT_SUPPORT=$(grep -Ec '(vmx|svm)' /proc/cpuinfo)
    if [ "$VIRT_SUPPORT" -eq 0 ]; then
        echo "[-] CPU does not support virtualization."
        exit 1
    else
        echo "[+] CPU supports virtualization."
    fi
}

install_packages() {
    echo "==> Installing required packages..."
    apt update
    apt install -y cpu-checker qemu qemu-kvm libvirt-daemon libvirt-clients bridge-utils virtinst
}

verify_kvm_support() {
    echo "==> Verifying KVM support..."
    if kvm-ok; then
        echo "[+] KVM is supported."
    else
        echo "[-] KVM is NOT supported. Exiting."
        exit 1
    fi
}

enable_libvirtd_service() {
    echo "==> Enabling and starting libvirtd service..."
    systemctl enable --now libvirtd
    systemctl status libvirtd --no-pager
}

check_kvm_modules() {
    echo "==> Checking if KVM modules are loaded..."
    lsmod | grep -i kvm || echo "[-] KVM modules not loaded!"
}

add_users_to_libvirt_group() {
    echo "==> Adding all regular users to the libvirt group..."
    # NOTE: use a lowercase variable name here. 'UID' is a read-only shell
    # variable and assigning to it fails under 'set -u'.
    for user in $(getent passwd | awk -F: '{print $1}'); do
        user_uid=$(id -u "$user")
        if [ "$user_uid" -ge 1000 ] && [ "$user_uid" -ne 65534 ]; then
            if ! id -nG "$user" | grep -qw "libvirt"; then
                echo "Adding user '$user' to libvirt group..."
                usermod -aG libvirt "$user"
            else
                echo "User '$user' is already a member of the libvirt group."
            fi
        fi
    done
    echo "[+] Regular users added to the 'libvirt' group."
}

display_completion_message() {
    echo
    echo "[+] KVM (headless) setup complete!"
    echo "    Use 'virsh' to manage virtual machines."
    echo "    Use 'virt-install' to create new VMs from the CLI."
    echo "    Log out and back in to activate libvirt group membership."
}

main() {
    echo "==> Starting KVM headless setup..."

    UBUNTU_VERSION=$(lsb_release -rs)
    if [[ "$UBUNTU_VERSION" != "20.04" && "$UBUNTU_VERSION" != "22.04" ]]; then
        echo "[-] Unsupported Ubuntu version: $UBUNTU_VERSION"
        read -p "Continue anyway? (y/n): " CONFIRM
        [[ "$CONFIRM" != "y" ]] && exit 1
    fi

    check_cpu_virtualization
    verify_kvm_support
    install_packages
    enable_libvirtd_service
    check_kvm_modules
    add_users_to_libvirt_group
    display_completion_message
}

main
