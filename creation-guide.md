1. Create the Configuration Files

Create a new directory on your Mac (e.g., ~/cpp-vm) and add the following two files:
📁 Dockerfile
This configures Ubuntu, installs your C++ tools and Vim, sets up an SSH server, and configures a public key for passwordless, secure logins.
```dockerfile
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
```
🔑 id_rsa.pub
Copy your Mac's existing public key into this folder so the container trusts your machine. Run this command in your Mac terminal to copy it over:
```bash
cp ~/.ssh/id_rsa.pub ./id_rsa.pub
```
(If you don't have an SSH key on your Mac yet, generate one first using ssh-keygen -t rsa -b 4096).

2. Build and Spin Up the "VM"

Run these commands in your Mac terminal from the directory containing your Dockerfile:
1. Build the image:
```bash
   docker build -t cpp-ssh-vm .
```
2. Launch the container (The persistent VM):
```bash
   docker run -d \
   --name my-cpp-box \
   -p 2222:22 \
   --cap-add=SYS_PTRACE \
   --security-opt seccomp=unconfined \
   -v cpp_vm_home:/home/developer \
   cpp-ssh-vm
```

💡 Why these flags matter for your VM experience:

• -d: Runs it in the background so it acts like a server daemon.
• -p 2222:22: Forwards port 2222 on your Mac to the SSH port inside the container.
• --cap-add=SYS_PTRACE --security-opt seccomp=unconfined: Crucial for C++ developers. This allows gdb to attach to processes so you can actually debug your compiled code.
• -v cpp_vm_home:/home/developer: This creates a named Docker volume. Everything inside /home/developer (your Vim configurations, bash history, code files, and custom installations) will be 100% persistent, even if you stop or restart the container.

3. SSH into Your Container

You can now connect to your container exactly like a remote machine:

```bash
ssh developer@localhost -p 2222
```
You are instantly dropped into your isolated Linux workspace with full persistence. You can install your .vimrc, download plugins, compile code, and run GDB cleanly.
To stop your "VM" when you are done, just run docker stop my-cpp-box on your Mac, and docker start my-cpp-box to boot it back up.
