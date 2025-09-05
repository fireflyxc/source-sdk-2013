#!/bin/bash

cd /
mkdir valve
cd valve
cp /workspace/steam-runtime-sdk_latest.tar.xz .
tar xvf steam-runtime-sdk_latest.tar.xz
mv steam-runtime-sdk_2013-09-05 steam-runtime
cd steam-runtime
# Option 1: i386 (x86 32-bit)
# Option 2: amd64 (x64 64-bit) 
# Option 3: all supported architectures
echo "3" | ./setup.sh