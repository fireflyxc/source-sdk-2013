#!/bin/bash

# Build script for Source SDK 2013 development container
# This script builds a Podman container with Ubuntu 18.04 and necessary build tools

set -e  # Exit on any error

CONTAINER_NAME="source-sdk-2013-build"
IMAGE_TAG="source-sdk-2013:ubuntu18.04"

echo "Building Source SDK 2013 development container..."
echo "Container name: $CONTAINER_NAME"
echo "Image tag: $IMAGE_TAG"

# Build the container image
echo "Building container image..."
podman build -t "$IMAGE_TAG" -f Containerfile .

echo "Container image built successfully!"

# Run the install-runtime.sh script inside the container
echo "Running install-runtime.sh script to set up Steam runtime..."
podman run --rm -v valve-runtime:/valve -v $(pwd):/workspace "$IMAGE_TAG" bash -c "cd /workspace && ./podman-scripts/install-runtime.sh"

if [ $? -eq 0 ]; then
    echo "Steam runtime installed successfully!"
else
    echo "Error: Failed to install Steam runtime"
    exit 1
fi

echo ""
echo "Container setup complete!"
echo ""
echo "To run the container with your source code mounted:"
echo "podman run -it --rm --name $CONTAINER_NAME --user \$(id -u):\$(id -g) -v \$(pwd):/workspace $IMAGE_TAG"
echo ""
echo "Or to run it in the background and exec into it:"
echo "podman run -d --name $CONTAINER_NAME --user \$(id -u):\$(id -g) -v \$(pwd):/workspace $IMAGE_TAG sleep infinity"
echo "podman exec -it $CONTAINER_NAME bash"
echo ""
echo "To remove the container when done:"
echo "podman rm -f $CONTAINER_NAME"
