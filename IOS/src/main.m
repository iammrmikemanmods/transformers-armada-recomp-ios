#import <Foundation/Foundation.h>

#define SDL_MAIN_USE_CALLBACKS 1
#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>

static SDL_Window *window;
static SDL_Renderer *renderer;
static SDL_IOStream *startup_log;
static SDL_AtomicInt touched;
static SDL_AtomicInt backgrounded;
static bool frame_logged;
static bool touch_logged;

static void open_startup_log(void)
{
    @autoreleasepool {
        NSURL *documents = [[[NSFileManager defaultManager]
            URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] firstObject];
        NSURL *path = [documents URLByAppendingPathComponent:@"startup.log"];
        if (path) {
            startup_log = SDL_IOFromFile(path.fileSystemRepresentation, "w");
        }
    }
}

static void log_status(const char *message)
{
    SDL_Log("%s", message);
    if (startup_log) {
        SDL_IOprintf(startup_log, "%s\n", message);
        SDL_FlushIO(startup_log);
    }
}

static SDL_AppResult fail(const char *stage)
{
    char message[256];
    SDL_snprintf(message, sizeof(message), "%s: %s", stage, SDL_GetError());
    log_status(message);
    return SDL_APP_FAILURE;
}

SDL_AppResult SDL_AppInit(void **appstate, int argc, char **argv)
{
    (void)appstate;
    (void)argc;
    (void)argv;

    open_startup_log();
    log_status("App started");

    SDL_SetHint(SDL_HINT_MAIN_CALLBACK_RATE, "60");
    if (!SDL_Init(SDL_INIT_VIDEO)) {
        return fail("SDL video");
    }

    window = SDL_CreateWindow("Armada iOS Test", 640, 360, SDL_WINDOW_HIGH_PIXEL_DENSITY);
    if (!window) {
        return fail("Window creation");
    }

    renderer = SDL_CreateRenderer(window, "metal");
    if (!renderer) {
        return fail("Metal renderer creation");
    }
    if (!SDL_SetRenderLogicalPresentation(renderer, 640, 360, SDL_LOGICAL_PRESENTATION_LETTERBOX)) {
        return fail("Render size");
    }
    log_status("Metal renderer initialized");

    return SDL_APP_CONTINUE;
}

SDL_AppResult SDL_AppEvent(void *appstate, SDL_Event *event)
{
    (void)appstate;

    switch (event->type) {
    case SDL_EVENT_QUIT:
        return SDL_APP_SUCCESS;
    case SDL_EVENT_FINGER_DOWN:
        SDL_SetAtomicInt(&touched, 1);
        break;
    case SDL_EVENT_WILL_ENTER_BACKGROUND:
        SDL_SetAtomicInt(&backgrounded, 1);
        break;
    case SDL_EVENT_DID_ENTER_FOREGROUND:
        SDL_SetAtomicInt(&backgrounded, 0);
        break;
    }
    return SDL_APP_CONTINUE;
}

SDL_AppResult SDL_AppIterate(void *appstate)
{
    (void)appstate;

    if (SDL_GetAtomicInt(&backgrounded)) {
        return SDL_APP_CONTINUE;
    }

    const bool touch_received = SDL_GetAtomicInt(&touched) != 0;
    const SDL_FRect panel = {112, 96, 416, 168};

    SDL_SetRenderDrawColor(renderer, 15, 21, 31, 255);
    SDL_RenderClear(renderer);
    if (touch_received) {
        SDL_SetRenderDrawColor(renderer, 37, 142, 93, 255);
    } else {
        SDL_SetRenderDrawColor(renderer, 29, 97, 180, 255);
    }
    SDL_RenderFillRect(renderer, &panel);
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, 255);
    SDL_RenderDebugText(renderer, 256, 151, "Armada iOS Test");
    SDL_RenderDebugText(renderer, 256, 177, touch_received ? "Touch received" : "Tap to test");

    if (!SDL_RenderPresent(renderer)) {
        return SDL_APP_CONTINUE;
    }

    if (!frame_logged) {
        log_status("First Metal frame presented");
        frame_logged = true;
    }
    if (touch_received && !touch_logged) {
        log_status("Touch received");
        touch_logged = true;
    }
    return SDL_APP_CONTINUE;
}

void SDL_AppQuit(void *appstate, SDL_AppResult result)
{
    (void)appstate;
    (void)result;

    if (renderer) {
        SDL_DestroyRenderer(renderer);
    }
    if (window) {
        SDL_DestroyWindow(window);
    }
    if (startup_log) {
        SDL_CloseIO(startup_log);
    }
}
