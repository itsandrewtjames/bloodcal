// GTK accepts a generic function pointer for signal handlers.
#include <stdint.h>
typedef void (*Callback)(void);
extern unsigned long g_signal_connect_data(void *, const char *, Callback, void *, Callback, int);
extern void tray_action(uint64_t, uint64_t);

void tray_bind(void *item, uint64_t action) {
    g_signal_connect_data(item, "activate", (Callback)tray_action, (void *)(uintptr_t)action, 0, 0);
}
