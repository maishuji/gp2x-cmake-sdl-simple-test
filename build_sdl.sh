#!/bin/bash

# SDL Cross-Compilation Script for GP2X
# This script downloads and builds SDL 1.2.15 (last stable version) for GP2X

set -e

# Configuration
SDL_VERSION="1.2.15"
SDL_URL="https://www.libsdl.org/release/SDL-${SDL_VERSION}.tar.gz"
TOOLCHAIN_PATH="/opt/toolchains/gp2x/devkitGP2X"
PREFIX_PATH="${PWD}/external/gp2x-libs"
BUILD_DIR="${PWD}/external/build-sdl"
SRC_DIR="${PWD}/external/SDL-${SDL_VERSION}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building SDL ${SDL_VERSION} for GP2X${NC}"

# Check if toolchain exists
if [ ! -d "$TOOLCHAIN_PATH" ]; then
    echo -e "${RED}Error: GP2X toolchain not found at $TOOLCHAIN_PATH${NC}"
    echo "Please ensure the GP2X toolchain is installed."
    exit 1
fi

# Create directories
mkdir -p external
mkdir -p "$PREFIX_PATH"
mkdir -p "$BUILD_DIR"

cd external

# Download SDL if not already present
if [ ! -f "SDL-${SDL_VERSION}.tar.gz" ]; then
    echo -e "${YELLOW}Downloading SDL ${SDL_VERSION}...${NC}"
    wget "$SDL_URL" || curl -O "$SDL_URL"
fi

# Extract SDL if not already extracted
if [ ! -d "SDL-${SDL_VERSION}" ]; then
    echo -e "${YELLOW}Extracting SDL ${SDL_VERSION}...${NC}"
    tar -xzf "SDL-${SDL_VERSION}.tar.gz"
fi

# Apply GP2X specific patches if needed
cd "SDL-${SDL_VERSION}"

# Create a simple patch for GP2X compatibility
if [ ! -f "gp2x_patched" ]; then
    echo -e "${YELLOW}Applying GP2X patches...${NC}"
    
    # Patch configure.in to disable problematic features for GP2X
    if [ -f "configure.in" ]; then
        sed -i 's/--enable-video-x11/--disable-video-x11/g' configure.in || true
        sed -i 's/--enable-video-dga/--disable-video-dga/g' configure.in || true
    fi
    
    touch gp2x_patched
fi

cd "../build-sdl"

# Configure SDL for GP2X cross-compilation
echo -e "${YELLOW}Configuring SDL for GP2X...${NC}"

export CC="${TOOLCHAIN_PATH}/bin/arm-linux-gcc"
export CXX="${TOOLCHAIN_PATH}/bin/arm-linux-g++"
export AR="${TOOLCHAIN_PATH}/bin/arm-linux-ar"
export RANLIB="${TOOLCHAIN_PATH}/bin/arm-linux-ranlib"
export STRIP="${TOOLCHAIN_PATH}/bin/arm-linux-strip"

export CFLAGS="-mcpu=arm920t -mtune=arm920t -O3 -fomit-frame-pointer -ffast-math -funroll-loops"
export CPPFLAGS="-I${TOOLCHAIN_PATH}/arm-linux/include"
export LDFLAGS="-L${TOOLCHAIN_PATH}/arm-linux/lib"

"${SRC_DIR}/configure" \
    --host=arm-linux \
    --target=arm-linux \
    --prefix="$PREFIX_PATH" \
    --disable-static \
    --enable-shared \
    --disable-video-x11 \
    --disable-video-x11-vm \
    --disable-video-x11-xv \
    --disable-video-x11-xinerama \
    --disable-video-x11-xme \
    --disable-video-x11-xrandr \
    --disable-video-dga \
    --disable-video-photon \
    --disable-video-carbon \
    --disable-video-cocoa \
    --disable-video-qtopia \
    --disable-video-picogui \
    --disable-video-ps2gs \
    --disable-video-ps3 \
    --disable-video-ggi \
    --disable-video-svga \
    --disable-video-vgl \
    --disable-video-wscons \
    --disable-video-aalib \
    --disable-video-directfb \
    --enable-video-fbcon \
    --enable-input-events \
    --disable-video-opengl \
    --disable-assembly \
    --disable-oss \
    --disable-alsa \
    --disable-pulseaudio \
    --disable-esd \
    --disable-arts \
    --disable-nas \
    --disable-diskaudio \
    --disable-mintaudio \
    --enable-dummyaudio \
    --enable-joystick \
    --enable-cdrom \
    --enable-threads \
    --enable-timers \
    --enable-file \
    --enable-loadso \
    --enable-cpuinfo

# Build SDL
echo -e "${YELLOW}Building SDL...${NC}"
make -j$(nproc)

# Install SDL
echo -e "${YELLOW}Installing SDL...${NC}"
make install

# Copy libraries to a convenient location
echo -e "${YELLOW}Copying libraries...${NC}"
mkdir -p "../../lib/gp2x"
cp -f "$PREFIX_PATH/lib/libSDL-1.2.so.0"* "../../lib/gp2x/"
cp -f "$PREFIX_PATH/lib/libSDL.so" "../../lib/gp2x/" 2>/dev/null || true
cd "../../lib/gp2x"
ln -sf libSDL-1.2.so.0.11.4 libSDL-1.2.so.0 2>/dev/null || true
ln -sf libSDL-1.2.so.0.11.4 libSDL.so 2>/dev/null || true

echo -e "${GREEN}SDL build completed successfully!${NC}"
echo -e "${GREEN}Libraries installed in: ${PWD}${NC}"
echo -e "${GREEN}Headers installed in: $PREFIX_PATH/include${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Copy libSDL-1.2.so.0 to your GP2X SD card"
echo "2. Update your CMakeLists.txt to use the built SDL library"
echo "3. Build your application"