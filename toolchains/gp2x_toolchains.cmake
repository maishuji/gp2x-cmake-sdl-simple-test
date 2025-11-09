
SET(TOOLCHAIN_PATH "/opt/toolchains/gp2x/devkitGP2X")
SET(CMAKE_SYSTEM_NAME Linux)
SET(CMAKE_SYSTEM_PROCESSOR arm)
SET(CMAKE_C_COMPILER ${TOOLCHAIN_PATH}/bin/arm-linux-gcc)
SET(CMAKE_CXX_COMPILER ${TOOLCHAIN_PATH}/bin/arm-linux-g++)
SET(CMAKE_FIND_ROOT_PATH ${TOOLCHAIN_PATH}/arm-linux)
SET(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
SET(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
SET(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

# GP2X specific flags
SET(CMAKE_C_FLAGS "-mcpu=arm920t -mtune=arm920t -O3 -fomit-frame-pointer -ffast-math -funroll-loops")
SET(CMAKE_CXX_FLAGS "-mcpu=arm920t -mtune=arm920t -O3 -fomit-frame-pointer -ffast-math -funroll-loops")

