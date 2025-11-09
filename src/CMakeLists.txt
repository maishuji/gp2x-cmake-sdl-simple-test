# GP2X Test Application

add_executable(gp2x_test main.c)

# Try to find GP2X-built SDL first
find_package(SDL_GP2X)

if(SDL_GP2X_FOUND)
    message(STATUS "Using GP2X-built SDL")
    target_link_libraries(gp2x_test SDL::GP2X)
    target_compile_definitions(gp2x_test PRIVATE HAVE_SDL=1)
    
    # Set RPATH so the executable can find the shared library
    set_target_properties(gp2x_test PROPERTIES
        INSTALL_RPATH "\$ORIGIN"
        BUILD_WITH_INSTALL_RPATH TRUE
    )
else()
    # Fallback to system SDL
    find_package(PkgConfig)
    if(PKG_CONFIG_FOUND)
        pkg_check_modules(SDL sdl)
        if(SDL_FOUND)
            message(STATUS "Using system SDL")
            target_include_directories(gp2x_test PRIVATE ${SDL_INCLUDE_DIRS})
            target_link_libraries(gp2x_test ${SDL_LIBRARIES})
            target_compile_definitions(gp2x_test PRIVATE HAVE_SDL=1)
        else()
            message(STATUS "SDL not found - building without SDL support")
        endif()
    else()
        message(STATUS "PkgConfig not found - building without SDL support")
    endif()
endif()

# Set output name
set_target_properties(gp2x_test PROPERTIES OUTPUT_NAME "gp2x_test.gpe")