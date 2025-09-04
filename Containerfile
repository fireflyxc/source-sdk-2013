FROM ubuntu:18.04

# Set environment variables to avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Update package lists and install essential build tools
RUN apt-get update && apt-get install -y \
    build-essential \
    gcc-multilib \
    g++-multilib \
    make \
    cmake \
    git \
    wget \
    curl \
    pkg-config \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create a working directory for the source code
WORKDIR /workspace

# Set the default shell to bash
SHELL ["/bin/bash", "-c"]

# Set default command
CMD ["/bin/bash"]
