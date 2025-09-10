#!/bin/bash

# Build script for Source SDK 2013 that runs createallprojects in container
# This script mounts the current directory and executes the build process
# Usage: ./run-build.sh [create-projects|build-everything|build-games|shell]
#   create-projects: Run the build process
#   build-everything: Build everything using everything.mak
#   build-games: Build games using games.mak
#   shell: Open an interactive shell in the container

set -e  # Exit on any error

# Parse command line arguments
MODE="$1"

# If no arguments provided, show usage and exit
if [[ -z "$MODE" ]]; then
    echo "Usage: $0 [create-projects|build-everything|build-games|shell]"
    echo "  create-projects: Run the build process"
    echo "  build-everything: Build everything using everything.mak"
    echo "  build-games: Build games using games.mak"
    echo "  shell: Open an interactive shell in the container"
    exit 0
fi

if [[ "$MODE" != "create-projects" && "$MODE" != "build-everything" && "$MODE" != "build-games" && "$MODE" != "shell" ]]; then
    echo "Usage: $0 [create-projects|build-everything|build-games|shell]"
    echo "  create-projects: Run the build process"
    echo "  build-everything: Build everything using everything.mak"
    echo "  build-games: Build games using games.mak"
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

# Check if makefiles exist (for build modes)
if [[ "$MODE" == "build-everything" && ! -f "$SCRIPT_DIR/src/everything.mak" ]]; then
    echo "Error: src/everything.mak not found in $SCRIPT_DIR"
    exit 1
fi

if [[ "$MODE" == "build-games" && ! -f "$SCRIPT_DIR/src/games.mak" ]]; then
    echo "Error: src/games.mak not found in $SCRIPT_DIR"
    exit 1
fi

case "$MODE" in
    "create-projects")
        echo "Starting container and running createallprojects..."
        ;;
    "build-everything")
        echo "Starting container and building everything..."
        ;;
    "build-games")
        echo "Starting container and building games..."
        ;;
    "shell")
        echo "Starting container and opening interactive shell..."
        ;;
esac

# Get current user and group IDs
USER_ID=$(id -u)
GROUP_ID=$(id -g)

# Run the container based on mode
case "$MODE" in
    "shell")
        podman run --rm -it \
            --name "$CONTAINER_NAME" \
            -v "$SCRIPT_DIR:/workspace:rw,Z" \
            -v valve-runtime:/valve \
            -w /workspace \
            "$IMAGE_TAG" \
            bash
        ;;
    "create-projects")
        podman run --rm \
            --name "$CONTAINER_NAME" \
            -v "$SCRIPT_DIR:/workspace:rw,Z" \
            -v valve-runtime:/valve \
            -w /workspace \
            "$IMAGE_TAG" \
            bash /workspace/podman-scripts/create-projects.sh
        ;;
    "build-everything")
        podman run --rm \
            --name "$CONTAINER_NAME" \
            -v "$SCRIPT_DIR:/workspace:rw,Z" \
            -v valve-runtime:/valve \
            -w /workspace/src \
            "$IMAGE_TAG" \
            make -f everything.mak
        ;;
    "build-games")
        podman run --rm \
            --name "$CONTAINER_NAME" \
            -v "$SCRIPT_DIR:/workspace:rw,Z" \
            -v valve-runtime:/valve \
            -w /workspace/src \
            "$IMAGE_TAG" \
            make -f games.mak
        ;;
esac

# Print completion message
case "$MODE" in
    "create-projects")
        echo "Build process completed!"
        ;;
    "build-everything")
        echo "Everything build completed!"
        ;;
    "build-games")
        echo "Games build completed!"
        ;;
    "shell")
        echo "Shell session ended."
        ;;
esac
