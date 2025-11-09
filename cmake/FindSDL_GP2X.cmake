# FindSDL_GP2X.cmake - Find SDL library built for GP2X

# Try to find SDL in custom GP2X build location first
set(SDL_GP2X_ROOT "${CMAKE_SOURCE_DIR}/external/gp2x-libs")
set(SDL_GP2X_LIB_DIR "${CMAKE_SOURCE_DIR}/lib/gp2x")

# Debug messages (uncomment if needed)
# message(STATUS "Looking for GP2X SDL in: ${SDL_GP2X_ROOT}")
# message(STATUS "Looking for GP2X SDL libs in: ${SDL_GP2X_LIB_DIR}")

# Look for includes - SDL.h is in include/SDL/ subdirectory
find_path(SDL_GP2X_INCLUDE_DIR 
    NAMES SDL.h
    PATHS ${SDL_GP2X_ROOT}/include/SDL
    NO_DEFAULT_PATH
)

# Also look for the main SDL include directory
find_path(SDL_GP2X_MAIN_INCLUDE_DIR 
    NAMES SDL/SDL.h
    PATHS ${SDL_GP2X_ROOT}/include
    NO_DEFAULT_PATH
)

# Fallback: check if the header files exist manually
if(NOT SDL_GP2X_INCLUDE_DIR AND NOT SDL_GP2X_MAIN_INCLUDE_DIR)
    if(EXISTS "${SDL_GP2X_ROOT}/include/SDL/SDL.h")
        set(SDL_GP2X_INCLUDE_DIR "${SDL_GP2X_ROOT}/include/SDL")
        # message(STATUS "Found SDL headers manually at: ${SDL_GP2X_INCLUDE_DIR}")
    endif()
    if(EXISTS "${SDL_GP2X_ROOT}/include/SDL/SDL.h")
        set(SDL_GP2X_MAIN_INCLUDE_DIR "${SDL_GP2X_ROOT}/include")
        # message(STATUS "Found SDL main include dir manually at: ${SDL_GP2X_MAIN_INCLUDE_DIR}")
    endif()
endif()

# Look for library - try different names and extensions
find_library(SDL_GP2X_LIBRARY
    NAMES SDL libSDL SDL-1.2 libSDL-1.2 libSDL-1.2.so.0 libSDL.so
    PATHS 
        ${SDL_GP2X_LIB_DIR}
        ${SDL_GP2X_ROOT}/lib
    NO_DEFAULT_PATH
)

# Fallback: check if the library file exists manually
if(NOT SDL_GP2X_LIBRARY)
    set(SDL_POSSIBLE_PATHS
        "${SDL_GP2X_LIB_DIR}/libSDL.so"
        "${SDL_GP2X_LIB_DIR}/libSDL-1.2.so.0"
        "${SDL_GP2X_ROOT}/lib/libSDL.so"
        "${SDL_GP2X_ROOT}/lib/libSDL-1.2.so.0.11.4"
    )
    foreach(SDL_PATH ${SDL_POSSIBLE_PATHS})
        if(EXISTS ${SDL_PATH})
            set(SDL_GP2X_LIBRARY ${SDL_PATH})
            # message(STATUS "Found SDL library manually at: ${SDL_PATH}")
            break()
        endif()
    endforeach()
endif()

# Debug messages (uncomment if needed)
# message(STATUS "SDL_GP2X_INCLUDE_DIR: ${SDL_GP2X_INCLUDE_DIR}")
# message(STATUS "SDL_GP2X_MAIN_INCLUDE_DIR: ${SDL_GP2X_MAIN_INCLUDE_DIR}")
# message(STATUS "SDL_GP2X_LIBRARY: ${SDL_GP2X_LIBRARY}")

# Check if we found everything
if((SDL_GP2X_INCLUDE_DIR OR SDL_GP2X_MAIN_INCLUDE_DIR) AND SDL_GP2X_LIBRARY)
    set(SDL_GP2X_FOUND TRUE)
    
    # Determine which include directory to use
    if(SDL_GP2X_MAIN_INCLUDE_DIR)
        set(SDL_GP2X_FINAL_INCLUDE_DIR ${SDL_GP2X_MAIN_INCLUDE_DIR})
    else()
        # Need to go up one level since we found SDL.h directly
        get_filename_component(SDL_GP2X_FINAL_INCLUDE_DIR ${SDL_GP2X_INCLUDE_DIR} DIRECTORY)
    endif()
    
    # Create imported target
    if(NOT TARGET SDL::GP2X)
        add_library(SDL::GP2X SHARED IMPORTED)
        set_target_properties(SDL::GP2X PROPERTIES
            IMPORTED_LOCATION "${SDL_GP2X_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${SDL_GP2X_FINAL_INCLUDE_DIR}"
        )
    endif()
    
    # Set variables for compatibility
    set(SDL_GP2X_LIBRARIES ${SDL_GP2X_LIBRARY})
    set(SDL_GP2X_INCLUDE_DIRS ${SDL_GP2X_FINAL_INCLUDE_DIR})
    
    message(STATUS "Found GP2X SDL: ${SDL_GP2X_LIBRARY}")
    message(STATUS "SDL Include Dir: ${SDL_GP2X_FINAL_INCLUDE_DIR}")
else()
    set(SDL_GP2X_FOUND FALSE)
    message(STATUS "GP2X SDL not found. Use build_sdl.sh to build it.")
    if(SDL_GP2X_LIBRARY)
        message(STATUS "  Library found: ${SDL_GP2X_LIBRARY}")
    else()
        message(STATUS "  Library not found")
    endif()
    if(SDL_GP2X_INCLUDE_DIR)
        message(STATUS "  Headers found: ${SDL_GP2X_INCLUDE_DIR}")
    elseif(SDL_GP2X_MAIN_INCLUDE_DIR)
        message(STATUS "  Headers found: ${SDL_GP2X_MAIN_INCLUDE_DIR}")
    else()
        message(STATUS "  Headers not found")
    endif()
endif()

# Mark variables as advanced
mark_as_advanced(
    SDL_GP2X_INCLUDE_DIR
    SDL_GP2X_LIBRARY
)