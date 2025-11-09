#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <signal.h>



#ifdef HAVE_SDL
#include <SDL/SDL.h>

// GP2X button definitions
#define GP2X_BUTTON_UP          0
#define GP2X_BUTTON_DOWN        4
#define GP2X_BUTTON_LEFT        2
#define GP2X_BUTTON_RIGHT       6
#define GP2X_BUTTON_UPLEFT      1
#define GP2X_BUTTON_UPRIGHT     7
#define GP2X_BUTTON_DOWNLEFT    3
#define GP2X_BUTTON_DOWNRIGHT   5
#define GP2X_BUTTON_CLICK       18
#define GP2X_BUTTON_A           12
#define GP2X_BUTTON_B           13
#define GP2X_BUTTON_X           14
#define GP2X_BUTTON_Y           15
#define GP2X_BUTTON_L           10
#define GP2X_BUTTON_R           11
#define GP2X_BUTTON_START       8
#define GP2X_BUTTON_SELECT      9
#define GP2X_BUTTON_VOLUP       16
#define GP2X_BUTTON_VOLDOWN     17

#endif

// Signal handler for emergency exit
void emergency_exit_handler(int sig) {
    _exit(0);
}

// Function to force exit - bypasses all cleanup
void force_exit_gp2x() {
    printf("Force exiting...\n");
    fflush(stdout);
    fflush(stderr);
    
    // GP2X-specific exit: exec the menu instead of calling exit()
    execl("/usr/gp2x/gp2xmenu", "gp2xmenu", (char*)0);
    
    // If that fails, try alternative paths
    execl("/usr/bin/gp2xmenu", "gp2xmenu", (char*)0);
    execl("/bin/gp2xmenu", "gp2xmenu", (char*)0);
    
    // If all exec attempts fail, we're stuck - but at least log it
    printf("ERROR: Could not exec GP2X menu!\n");
    
    // Last resort: infinite loop (better than hanging)
    while(1) {
        printf("Exec failed - stuck in loop\n");
        for(int i = 0; i < 10000000; i++); // Delay without sleep()
    }
}

// Function to draw a rectangle on screen
void draw_rectangle(SDL_Surface *screen, int x, int y, int width, int height, Uint16 color) {
    if (!screen || !screen->pixels) return;
    
    // Bounds checking
    if (x >= screen->w || y >= screen->h || x + width <= 0 || y + height <= 0) return;
    
    // Clamp coordinates to screen bounds
    int x1 = (x < 0) ? 0 : x;
    int y1 = (y < 0) ? 0 : y;
    int x2 = (x + width > screen->w) ? screen->w : x + width;
    int y2 = (y + height > screen->h) ? screen->h : y + height;
    
    if (SDL_MUSTLOCK(screen)) {
        SDL_LockSurface(screen);
    }
    
    Uint16 *pixels = (Uint16*)screen->pixels;
    int pitch = screen->pitch / 2; // pitch in pixels, not bytes
    
    for (int py = y1; py < y2; py++) {
        for (int px = x1; px < x2; px++) {
            pixels[py * pitch + px] = color;
        }
    }
    
    if (SDL_MUSTLOCK(screen)) {
        SDL_UnlockSurface(screen);
    }
}

int main(int argc, char *argv[]) {
    printf("GP2X Test Application Started!\n");
    printf("Build Date: %s %s\n", __DATE__, __TIME__);
    
#ifdef HAVE_SDL
    printf("Initializing SDL...\n");
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_JOYSTICK) != 0) {
        printf("SDL Init failed: %s\n", SDL_GetError());
        return 1;
    }
    
    SDL_Surface *screen = SDL_SetVideoMode(320, 240, 16, SDL_SWSURFACE);
    if (!screen) {
        printf("Failed to set video mode: %s\n", SDL_GetError());
        SDL_Quit();
        return 1;
    }
    
    printf("SDL initialized successfully!\n");
    printf("Screen resolution: %dx%d, %d bpp\n", screen->w, screen->h, screen->format->BitsPerPixel);
    
    // Initialize joystick
    SDL_Joystick *joystick = NULL;
    int num_joysticks = SDL_NumJoysticks();
    printf("Number of joysticks detected: %d\n", num_joysticks);
    
    if (num_joysticks > 0) {
        joystick = SDL_JoystickOpen(0);
        if (joystick) {
            printf("Joystick opened: %s\n", SDL_JoystickName(0));
        } else {
            printf("Failed to open joystick\n");
        }
    }
    
    // Fill screen with a simple pattern
    SDL_LockSurface(screen);
    
    Uint16 *pixels = (Uint16*)screen->pixels;
    for (int y = 0; y < screen->h; y++) {
        for (int x = 0; x < screen->w; x++) {
            // Create a simple gradient pattern
            Uint16 color = ((x & 0x1F) << 11) | ((y & 0x3F) << 5) | ((x + y) & 0x1F);
            pixels[y * screen->w + x] = color;
        }
    }
    
    SDL_UnlockSurface(screen);
    SDL_Flip(screen);
    
    printf("Pattern displayed on screen.\n");
    printf("Controls: A button = draw rectangle, START = exit\n");
    
    // Interactive input loop with visual feedback
    SDL_Event event;
    int running = 1;
    int show_rectangle = 0; // Flag to show/hide rectangle
    
    printf("Starting main event loop...\n");
    
    while (running) {
        // Handle events
        while (SDL_PollEvent(&event)) {
            switch (event.type) {
                case SDL_QUIT:
                    printf("SDL_QUIT event received\n");
                    running = 0;
                    break;
                    
                case SDL_JOYBUTTONDOWN:
                    printf("Joystick button %d pressed\n", event.jbutton.button);
                    
                    if (event.jbutton.button == GP2X_BUTTON_START) {
                        printf("START button pressed - force exiting!\n");
                        force_exit_gp2x();
                    } else if (event.jbutton.button == GP2X_BUTTON_A) {
                        printf("A button pressed - toggling rectangle!\n");
                        show_rectangle = !show_rectangle;
                    }
                    break;
                    
                case SDL_JOYBUTTONUP:
                    printf("Joystick button %d released\n", event.jbutton.button);
                    break;
                    
                case SDL_KEYDOWN:
                    printf("Keyboard key pressed: %d\n", event.key.keysym.sym);
                    if (event.key.keysym.sym == SDLK_ESCAPE || event.key.keysym.sym == SDLK_q) {
                        printf("Escape/Q key pressed - force exiting!\n");
                        force_exit_gp2x();
                    } else if (event.key.keysym.sym == SDLK_SPACE) {
                        printf("Space key pressed - toggling rectangle!\n");
                        show_rectangle = !show_rectangle;
                    }
                    break;
            }
        }
        
        // Clear screen to black
        SDL_FillRect(screen, NULL, 0);
        
        // Draw rectangle if A button was pressed
        if (show_rectangle) {
            SDL_Rect rect;
            rect.x = screen->w / 2 - 50;
            rect.y = screen->h / 2 - 30;
            rect.w = 100;
            rect.h = 60;
            
            // Use SDL_MapRGB to get proper red color for this surface
            Uint32 red_color = SDL_MapRGB(screen->format, 255, 0, 0);
            SDL_FillRect(screen, &rect, red_color);
        }
        
        SDL_Flip(screen);
        
        // Small delay to prevent excessive CPU usage
        SDL_Delay(50);
    }
    
    printf("Exiting interactive loop...\n");
    
    if (joystick) {
        SDL_JoystickClose(joystick);
    }
    
    SDL_Quit();
    
    // SDL interactive test completed successfully - skip basic tests
    printf("Interactive SDL test completed successfully!\n");
    printf("GP2X Test Application Finished!\n");
    return 0;
    
#else
    printf("SDL not available, running basic tests only.\n");
    printf("Press Ctrl+C to exit.\n");
    
    printf("\nRunning basic system tests...\n");
    
    // Test file I/O
    FILE *test_file = fopen("/tmp/gp2x_test.txt", "w");
    if (test_file) {
        fprintf(test_file, "GP2X Test - File I/O working!\n");
        fclose(test_file);
        printf("File I/O test: PASSED\n");
        unlink("/tmp/gp2x_test.txt"); // Clean up
    } else {
        printf("File I/O test: FAILED\n");
    }
    
    // Test memory allocation
    void *test_mem = malloc(1024);
    if (test_mem) {
        printf("Memory allocation test: PASSED\n");
        free(test_mem);
    } else {
        printf("Memory allocation test: FAILED\n");
    }
    
    printf("All tests completed successfully!\n");
    printf("GP2X Test Application Finished!\n");
    
    return 0;
#endif
}