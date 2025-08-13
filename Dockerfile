# Dockerfile to create a custom VM image with QEMU
# This image will run a VM based on the settings provided by 'docker run'
FROM debian:bullseye-slim

# Install QEMU and other necessary tools
RUN apt-get update && apt-get install -y \
    qemu-system-x86 \
    qemu-utils \
    curl \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory for the VM's disk data
WORKDIR /vmdata

# Copy the script that will run the VM
COPY run-vm.sh /run-vm.sh

# Make the script executable
RUN chmod +x /run-vm.sh

# Define the entry point for the container
ENTRYPOINT ["/run-vm.sh"]
