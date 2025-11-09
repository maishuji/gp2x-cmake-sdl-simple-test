#!/bin/bash

# GP2X Test App Build Script

echo "Building GP2X Test Application..."

# Create build directory
mkdir -p build
cd build

# Configure with CMake using the GP2X toolchain
cmake -DCMAKE_TOOLCHAIN_FILE=../toolchains/gp2x_toolchains.cmake ..

# Build the application
make

echo "Build complete!"
echo "Output file: build/src/gp2x_test.gpe"
echo ""
echo "To run on GP2X, copy gp2x_test.gpe to your SD card."