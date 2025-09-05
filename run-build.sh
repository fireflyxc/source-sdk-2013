#!/bin/bash

# Build script for Source SDK 2013 that runs createallprojects in container
# This script mounts the current directory and executes the build process
# Usage: ./run-build.sh [create-projects|shell]
#   create-projects: Run the build process (default)
#   shell: Open an interactive shell in the container

set -e  # Exit on any error

# Parse command line arguments
MODE="${1:-create-projects}"

if [[ "$MODE" != "create-projects" && "$MODE" != "shell" ]]; then
    echo "Usage: $0 [create-projects|shell]"
    echo "  create-projects: Run the build process (default)"
    echo "  shell: Open an interactive shell in the container"
    exit 1
fi

CONTAINER_NAME="source-sdk-2013-build"
IMAGE_TAG="source-sdk-2013:ubuntu18.04"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Running Source SDK 2013 in container (mode: $MODE)..."
echo "Container name: $CONTAINER_NAME"
echo "Image tag: $IMAGE_TAG"
echo "Project directory: $SCRIPT_DIR"

# Check if the container image exists
if ! podman image exists "$IMAGE_TAG"; then
    echo "Container image $IMAGE_TAG not found. Please run ./build-container.sh first."
    exit 1
fi

# Check if createallprojects script exists (only needed for create-projects mode)
if [[ "$MODE" == "create-projects" && ! -f "$SCRIPT_DIR/src/createallprojects" ]]; then
    echo "Error: src/createallprojects script not found in $SCRIPT_DIR"
    exit 1
fi

if [[ "$MODE" == "create-projects" ]]; then
    echo "Starting container and running createallprojects..."
else
    echo "Starting container and opening interactive shell..."
fi

# Get current user and group IDs
USER_ID=$(id -u)
GROUP_ID=$(id -g)

# Configure container command based on mode
if [[ "$MODE" == "create-projects" ]]; then
    CONTAINER_CMD="bash /workspace/podman-scripts/create-projects.sh"
else
    # Shell mode - start interactive bash
    CONTAINER_CMD="bash"
fi

# Run the container with the current directory mounted
if [[ "$MODE" == "shell" ]]; then
    # Interactive mode needs -it flags
    podman run --rm -it \
        --name "$CONTAINER_NAME" \
        -v "$SCRIPT_DIR:/workspace:rw,Z" \
        -v valve-runtime:/valve \
        -w /workspace \
        "$IMAGE_TAG" \
        $CONTAINER_CMD
else
    # Build mode
    podman run --rm \
        --name "$CONTAINER_NAME" \
        -v "$SCRIPT_DIR:/workspace:rw,Z" \
        -v valve-runtime:/valve \
        -w /workspace \
        "$IMAGE_TAG" \
        $CONTAINER_CMD
fi

if [[ "$MODE" == "create-projects" ]]; then
    echo "Build process completed!"
else
    echo "Shell session ended."
fi
