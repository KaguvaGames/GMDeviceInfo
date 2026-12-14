// GMDeviceInfo: Windows. Battery from GetSystemPowerStatus, memory from GlobalMemoryStatusEx / GetProcessMemoryInfo /
// the LowMemoryResourceNotification, device facts from the registry. Windows has no public thermal state API.
#if defined(_WIN32)

#include "di_platform.h"

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <psapi.h>

#include <mutex>
#include <string>

using namespace gm_structs;

namespace di
{
namespace
{
std::string narrow(const wchar_t* w)
{
    if (!w || !*w) return {};
    const int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr);
    if (n <= 1) return {};
    std::string s((size_t)n - 1, '\0');
    WideCharToMultiByte(CP_UTF8, 0, w, -1, s.data(), n, nullptr, nullptr);
    return s;
}

std::string reg_string(const wchar_t* key, const wchar_t* value)
{
    wchar_t buf[512];
    DWORD size = sizeof(buf);
    if (RegGetValueW(HKEY_LOCAL_MACHINE, key, value, RRF_RT_REG_SZ, nullptr, buf, &size) != ERROR_SUCCESS) return {};
    std::string s = narrow(buf);
    // trim the padding some firmware leaves
    while (!s.empty() && (s.back() == ' ' || s.back() == '\t')) s.pop_back();
    size_t i = 0;
    while (i < s.size() && (s[i] == ' ' || s[i] == '\t')) i++;
    return s.substr(i);
}

HANDLE low_memory_handle()
{
    static std::once_flag once;
    static HANDLE h = nullptr;
    std::call_once(once, [] { h = CreateMemoryResourceNotification(LowMemoryResourceNotification); });
    return h;
}

bool is_low_memory()
{
    HANDLE h = low_memory_handle();
    BOOL low = FALSE;
    return h && QueryMemoryResourceNotification(h, &low) && low;
}

// Windows 10+ battery saver / energy saver (SystemStatusFlag was a reserved byte before Windows 10)
bool windows10_or_later()
{
    using RtlGetVersionFn = LONG(WINAPI*)(PRTL_OSVERSIONINFOW);
    static int cached = -1;
    if (cached < 0)
    {
        cached = 0;
        if (HMODULE ntdll = GetModuleHandleW(L"ntdll.dll"))
        {
            auto fn = reinterpret_cast<RtlGetVersionFn>(reinterpret_cast<void*>(GetProcAddress(ntdll, "RtlGetVersion")));
            RTL_OSVERSIONINFOW v{};
            v.dwOSVersionInfoSize = sizeof(v);
            if (fn && fn(&v) == 0) cached = v.dwMajorVersion >= 10 ? 1 : 0;
        }
    }
    return cached == 1;
}
} // namespace

void plat_battery(DeviceBatteryInfo& b)
{
    SYSTEM_POWER_STATUS ps{};
    if (!GetSystemPowerStatus(&ps)) return;
    b.supported = true;
    b.low_power_mode_supported = windows10_or_later();
    b.low_power_mode = b.low_power_mode_supported && ps.SystemStatusFlag == 1;

    const bool no_battery = (ps.BatteryFlag & 128) != 0;
    const bool unknown = ps.BatteryFlag == 255;
    const bool ac_online = ps.ACLineStatus == 1;
    const bool ac_offline = ps.ACLineStatus == 0;

    if (no_battery)
    {
        b.state = 5; // NoBattery
        b.source = 2; // Mains
        return;
    }
    if (ps.BatteryLifePercent <= 100) b.level = ps.BatteryLifePercent / 100.0;
    if ((ps.BatteryFlag & 8) != 0)
        b.state = 2; // Charging
    else if (ac_online)
        b.state = (ps.BatteryLifePercent == 100) ? 3 /* Full */ : 4 /* NotCharging */;
    else if (ac_offline)
        b.state = 1; // Discharging
    else if (unknown)
        b.state = 0;
    b.source = ac_online ? 2 : (ac_offline ? 1 : 0);
    if (b.state == 1 && ps.BatteryLifeTime != (DWORD)-1) b.seconds_to_empty = (double)ps.BatteryLifeTime;
}

void plat_thermal(DeviceThermalInfo&)
{
    // No public API: the thermal zone WMI classes need administrator rights and report ACPI zones only.
}

void plat_memory(MemorySample& m)
{
    MEMORYSTATUSEX ms{};
    ms.dwLength = sizeof(ms);
    if (GlobalMemoryStatusEx(&ms))
    {
        m.info.total = (double)ms.ullTotalPhys;
        m.info.available = (double)ms.ullAvailPhys;
        m.platform_level = (std::int32_t)ms.dwMemoryLoad;
    }
    PROCESS_MEMORY_COUNTERS_EX pmc{};
    pmc.cb = sizeof(pmc);
    if (GetProcessMemoryInfo(GetCurrentProcess(), reinterpret_cast<PROCESS_MEMORY_COUNTERS*>(&pmc), sizeof(pmc)))
        m.info.app_used = (double)pmc.PrivateUsage;

    m.info.low_memory = is_low_memory();
    if (m.info.low_memory)
    {
        m.info.pressure = 2; // Critical
        m.source = "LowMemoryResourceNotification";
    }
    else if (m.info.total > 0)
    {
        m.info.pressure = ms.dwMemoryLoad >= 90 ? 1 : 0;
        m.source = "memory load";
    }
}

void plat_device(DeviceInfo& d)
{
    d.os_name = "Windows";
    using RtlGetVersionFn = LONG(WINAPI*)(PRTL_OSVERSIONINFOW);
    if (HMODULE ntdll = GetModuleHandleW(L"ntdll.dll"))
    {
        auto fn = reinterpret_cast<RtlGetVersionFn>(reinterpret_cast<void*>(GetProcAddress(ntdll, "RtlGetVersion")));
        RTL_OSVERSIONINFOW v{};
        v.dwOSVersionInfoSize = sizeof(v);
        if (fn && fn(&v) == 0)
            d.os_version = std::to_string(v.dwMajorVersion) + "." + std::to_string(v.dwMinorVersion) + "." + std::to_string(v.dwBuildNumber);
    }
    d.model = reg_string(L"HARDWARE\\DESCRIPTION\\System\\BIOS", L"SystemProductName");
    d.manufacturer = reg_string(L"HARDWARE\\DESCRIPTION\\System\\BIOS", L"SystemManufacturer");
    d.cpu_name = reg_string(L"HARDWARE\\DESCRIPTION\\System\\CentralProcessor\\0", L"ProcessorNameString");
    const DWORD cores = GetActiveProcessorCount(ALL_PROCESSOR_GROUPS);
    d.cpu_cores = cores > 0 ? (std::int32_t)cores : -1;
#if defined(_M_ARM64)
    d.cpu_arch = "arm64";
#elif defined(_M_X64)
    d.cpu_arch = "x86_64";
#elif defined(_M_IX86)
    d.cpu_arch = "x86";
#endif
    MEMORYSTATUSEX ms{};
    ms.dwLength = sizeof(ms);
    if (GlobalMemoryStatusEx(&ms)) d.total_memory = (double)ms.ullTotalPhys;

    SYSTEM_POWER_STATUS ps{};
    const bool has_battery = GetSystemPowerStatus(&ps) && ps.BatteryFlag != 255 && (ps.BatteryFlag & 128) == 0;
    d.has_battery = has_battery;
    d.form_factor = has_battery ? 4 /* Laptop */ : 3 /* Desktop */;
    d.is_emulator = false;
}

namespace
{
struct FindWindowCtx
{
    DWORD pid;
    HWND best;
    LONG best_area;
};

BOOL CALLBACK find_game_window(HWND hwnd, LPARAM lp)
{
    auto* ctx = reinterpret_cast<FindWindowCtx*>(lp);
    DWORD pid = 0;
    GetWindowThreadProcessId(hwnd, &pid);
    if (pid != ctx->pid || !IsWindowVisible(hwnd)) return TRUE;
    RECT r{};
    if (!GetClientRect(hwnd, &r)) return TRUE;
    const LONG area = (r.right - r.left) * (r.bottom - r.top);
    wchar_t cls[64] = {};
    GetClassNameW(hwnd, cls, 64);
    const bool gm = wcscmp(cls, L"YYGameMakerYY") == 0;
    if (gm || area > ctx->best_area)
    {
        ctx->best = hwnd;
        ctx->best_area = gm ? LONG_MAX : area;
    }
    return TRUE;
}
} // namespace

void plat_safe_area(DeviceSafeArea& s)
{
    // Desktop windows have no notches: the whole client area is safe
    s.supported = true;
    FindWindowCtx ctx{GetCurrentProcessId(), nullptr, -1};
    EnumWindows(find_game_window, reinterpret_cast<LPARAM>(&ctx));
    RECT r{};
    if (ctx.best && GetClientRect(ctx.best, &r))
    {
        s.width = (double)(r.right - r.left);
        s.height = (double)(r.bottom - r.top);
    }
}

void plat_start() { low_memory_handle(); }
void plat_stop() {}
bool plat_battery_events() { return true; }
bool plat_thermal_events() { return false; }
bool plat_memory_events() { return true; }
const char* plat_name() { return "windows"; }
} // namespace di

#endif
