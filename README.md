# GP2X Test Application

A simple test application for the GP2X handheld gaming device using CMake and cross-compilation.

## Features

- **Interactive GP2X Controls**: Real-time joystick input with visual feedback
- **A Button Visual Test**: Press A to toggle a red rectangle on screen
- **START Button Exit**: Press START to cleanly exit to GP2X menu
- **SDL Graphics**: 320x240 16-bit color graphics with black background
- **Memory-Safe Rendering**: Uses SDL's safe drawing functions to prevent crashes
- **Cross-compiled for ARM**: Optimized for GP2X ARM920T processor

## Requirements

- GP2X development toolchain installed at `/opt/toolchains/gp2x/devkitGP2X/`
- CMake 3.10 or higher
- SDL development libraries (optional, for graphics features)

## Building

### Build SDL Library (first time only)
```bash
./build_sdl.sh
```

### Build Application
```bash
cd build
make
```

### Manual Build
```bash
# Build SDL first (optional)
./build_sdl.sh

# Build application
mkdir build
cd build
cmake -DCMAKE_TOOLCHAIN_FILE=../toolchains/gp2x_toolchains.cmake ..
make
```

## Output

The build process creates `gp2x_test.gpe` in the `build/src/` directory. If SDL was built, you'll also have:

- `lib/gp2x/libSDL-1.2.so.0` - SDL shared library for GP2X
- `lib/gp2x/libSDL.so` - Symbolic link to the SDL library

### Deployment to GP2X

1. Copy `gp2x_test.gpe` to your GP2X SD card
2. Run the application on your GP2X (uses the system's built-in SDL library)

## Interactive Controls

### GP2X Hardware Controls:
- **A Button** (Button 12): Toggle red rectangle display
- **START Button** (Button 8): Exit program immediately

### Keyboard Controls (for development/testing):
- **Space Bar**: Toggle red rectangle display  
- **ESC/Q Keys**: Exit program (note: may not work properly on actual GP2X hardware)

## Features Tested

1. **Interactive Input**: Real-time joystick event processing
2. **Visual Feedback**: Dynamic graphics rendering with rectangle toggle
3. **SDL Joystick**: Automatic joystick detection and initialization
4. **Safe Graphics Rendering**: Memory-safe 16-bit color graphics at 320x240 resolution
5. **Proper GP2X Exit**: Uses `execl()` to return to GP2X menu (not standard exit functions)

## Toolchain Configuration

The project uses a custom toolchain file (`toolchains/gp2x_toolchains.cmake`) optimized for the GP2X's ARM920T processor with the following optimizations:

- CPU: ARM920T
- Optimizations: -O3, fast math, loop unrolling
- Frame pointer omission for better performance

## Notes

- The application uses memory-safe SDL functions to prevent segmentation faults
- The START button uses GP2X-specific exit method (`execl`) to properly return to the menu
- The `.gpe` extension is the standard executable format for GP2X applications
- This application demonstrates proper GP2X development practices for exit handling