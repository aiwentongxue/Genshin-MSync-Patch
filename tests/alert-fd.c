// Regression probe for the two verified ARM64 ntdll builds. Run only after
// regression.zsh has verified the source and patched module hashes/signatures.
// Invoke the one call target, never the entire thread teardown routine.
#ifdef NDEBUG
#error "This test requires assertions"
#endif
#include <assert.h>
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    assert(argc == 4 && getenv("WINEMSYNC"));
    const int current = !strcmp(argv[1], "27.0.0.41531");
    const int patched = !strcmp(argv[2], "patched");
    assert(current || !strcmp(argv[1], "27.0.0.41428"));
    assert(patched || !strcmp(argv[2], "original"));

    void *module = dlopen(argv[3], RTLD_NOW | RTLD_LOCAL);
    if (!module) {
        fprintf(stderr, "%s\n", dlerror());
        return 1;
    }
    Dl_info info;
    assert(dladdr(dlsym(module, "NtAccessCheck"), &info));
    const uint8_t *image = info.dli_fbase;
    // Both builds initialize the MSync cache through this function.
    int (*msync_enabled)(void) = (void *)(image + 0x17008);
    int enabled = msync_enabled();
    assert(enabled == !!atoi(getenv("WINEMSYNC")));

    // Resolve the signed PC-relative BL immediate and verify its destination.
    const int32_t site = current ? 0x449dc : 0x4408c;
    const int32_t stub = current ? 0x2cac4 : 0x3a9e4;
    const int32_t close_stub = current ? 0x58eb8 : 0x5853c;
    uint32_t call;
    memcpy(&call, image + site, sizeof(call));
    assert((call >> 26) == 0x25);
    const int32_t destination = site + ((int32_t)(call << 6) >> 6) * 4;
    assert(destination == (patched ? stub : close_stub));
    void (*release_alert)(int) = (void *)(image + destination);
    for (int i = 0; i < 1000; i++) {
        int fds[2];
        assert(pipe(fds) == 0);
        release_alert(fds[1]);
        if (enabled && patched) {
            char c;
            assert(write(fds[1], "x", 1) == 1 && read(fds[0], &c, 1) == 1 && c == 'x');
            close(fds[1]);
        } else {
            assert(fcntl(fds[1], F_GETFD) == -1 && errno == EBADF);
        }
        close(fds[0]);
    }
    printf("PASS  %s %s WINEMSYNC=%d fd=%s (1000 pipes)\n",
           argv[1], argv[2], enabled, enabled && patched ? "open" : "closed");
    return 0;
}
