#!/bin/bash
# run-vm.sh - Script to run a VM with QEMU inside a Docker container

# Exit immediately if a command exits with a non-zero status.
set -e

# Define defaults for environment variables if they are not set.
RAM=${RAM:-2048}
CPU=${CPU:-2}
DISK_SIZE=${DISK_SIZE:-20G}
DISK_IMAGE="vmdisk.qcow2"
CLOUD_IMAGE="debian-11-generic-amd64.qcow2"
CLOUD_IMAGE_URL="https://cloud.debian.org/images/cloud/bullseye/20220621-1065/debian-11-generic-amd64.qcow2"

# Check if the VM disk image already exists in the mounted volume.
if [ ! -f "$DISK_IMAGE" ]; then
    echo "Disk image not found. Creating a new one..."

    # Check if a cloud base image is available, download if not.
    if [ ! -f "$CLOUD_IMAGE" ]; then
        echo "Downloading Debian cloud image..."
        curl -L -o "$CLOUD_IMAGE" "$CLOUD_IMAGE_URL"
    fi

    # Create the VM's disk image from the cloud base image, and resize it.
    qemu-img create -f qcow2 -o backing_file="$CLOUD_IMAGE",size="$DISK_SIZE" "$DISK_IMAGE"
    echo "Disk image created: $DISK_IMAGE with size $DISK_SIZE"
fi

echo "Starting VM with $RAM MB RAM and $CPU CPU core(s)..."

# The QEMU command to run the virtual machine.
qemu-system-x86_64 \
    -m "$RAM" \
    -smp "$CPU" \
    -hda "$DISK_IMAGE" \
    -netdev user,id=vlan0,hostfwd=tcp::2222-:22 \
    -device virtio-net-pci,netdev=vlan0 \
    -nographic
