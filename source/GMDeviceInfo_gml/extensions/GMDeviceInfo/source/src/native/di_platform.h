// GMDeviceInfo: what every platform implements (di_windows.cpp, di_macos.mm, di_linux.cpp, ios/di_ios.mm) and the
// shared core (di_core.cpp) that the API functions and the platform notification handlers call.
#pragma once

#if defined(DI_TARGET_IOS)
#include "ios/GMDeviceInfoInternal_ios.h"
#else
#include "native/GMDeviceInfoInternal_native.h"
#endif

#include <cstdint>
#include <string>

namespace di
{
// One reading of the memory state, plus what a memory event made from it would say
struct MemorySample
{
    gm_structs::DeviceMemoryInfo info{};
    std::string source;     // "memory load", "psi", "meminfo", "memorypressure"...
    std::int32_t platform_level = 0;
};

// Fills every field with "unknown" values (supported = false, numbers -1, enums Unknown)
void reset(gm_structs::DeviceBatteryInfo& b);
void reset(gm_structs::DeviceThermalInfo& t);
void reset(gm_structs::DeviceMemoryInfo& m);
void reset(gm_structs::DeviceInfo& d);
void reset(gm_structs::DeviceSafeArea& s);
void reset(gm_structs::DevicePowerInfo& p);

// ---- the shared core (di_core.cpp) -------------------------------------------------------------------------------
// Platform notification handlers call these from any thread.
void wake();                                                                    // sample now instead of at the next tick
void push_memory_event(std::int32_t pressure, const char* source, std::int32_t platform_level);

// ---- each platform ---------------------------------------------------------------------------------------------
// Called with all fields reset first. Must be thread-safe (the monitor thread and the game thread both call them).
void plat_battery(gm_structs::DeviceBatteryInfo& out);
void plat_thermal(gm_structs::DeviceThermalInfo& out);
void plat_memory(MemorySample& out);
void plat_device(gm_structs::DeviceInfo& out);   // called once, cached
void plat_safe_area(gm_structs::DeviceSafeArea& out);

// Starts / stops the platform's own notifications (memory pressure sources, thermal / power notifications...).
// plat_start runs when the first listener is added, plat_stop at shutdown. Both on the game thread.
void plat_start();
void plat_stop();

// Whether the platform can report changes of this kind (the listen functions return Unsupported otherwise)
bool plat_battery_events();
bool plat_thermal_events();
bool plat_memory_events();

// "windows", "macos", "linux", "ios"
const char* plat_name();
}
