FROM ubuntu:24.04

# Prevent interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install C++ development tools, SSH, sudo, and text editors
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    gdb \
    clang \
    git \
    vim \
    openssh-server \
    sudo \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Configure SSH server daemon
RUN mkdir /var/run/sshd

# Create a non-root user named "developer" with passwordless sudo rights
RUN useradd -m -s /bin/bash developer && \
    echo "developer ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Set up the SSH directory for the developer user
USER developer
RUN mkdir -p /home/developer/.ssh && chmod 700 /home/developer/.ssh

# Copy your Mac's public key directly into the container's authorized_keys
COPY id_rsa.pub /home/developer/.ssh/authorized_keys
USER root
RUN chmod 600 /home/developer/.ssh/authorized_keys && \
    chown -R developer:developer /home/developer/.ssh

# Expose SSH port and run the SSH daemon
EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]
