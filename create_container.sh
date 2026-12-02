docker run -d --name ssh-docker-container -p 2222:22 --cap-add=SYS_PTRACE --security-opt seccomp=unconfined -v ssh_docker_home:/home/developer ssh-docker
