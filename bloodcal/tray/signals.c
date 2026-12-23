// GTK accepts a generic function pointer for signal handlers.
#include <stdint.h>
typedef void (*Callback)(void);
extern unsigned long g_signal_connect_data(void *, const char *, Callback, void *, Callback, int);
extern void tray_action(uint64_t, uint64_t);

void tray_bind(void *item, uint64_t action) {
    g_signal_connect_data(item, "activate", (Callback)tray_action, (void *)(uintptr_t)action, 0, 0);
}

// AppIndicator's activate signal includes pointer coordinates, unlike a menu item.
static void activate(void *icon, int x, int y, void *data) {
    tray_action((uintptr_t)icon, 0);
}

void tray_bind_icon(void *icon) {
    g_signal_connect_data(icon, "activate", (Callback)activate, 0, 0, 0);
}
