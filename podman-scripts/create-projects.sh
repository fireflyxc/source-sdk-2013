#!/bin/bash

# Script that runs inside the container to build the project

echo "Container started successfully"
echo "Running as user ID: $(id -u), group ID: $(id -g)"
echo "Current working directory: $(pwd)"
echo "Contents of src directory:"
ls -la src/
echo ""
echo "Running src/createallprojects..."
cd src
./createallprojects
./creategameprojects
echo "Build process completed."