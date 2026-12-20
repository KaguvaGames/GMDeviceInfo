// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

public interface GMDeviceInfoInterface {
    public DeviceBatteryInfo device_info_get_battery();
    public DeviceThermalInfo device_info_get_thermal();
    public DeviceMemoryInfo device_info_get_memory();
    public DeviceInfo device_info_get_device();
    public DeviceSafeArea device_info_get_safe_area();
    public DevicePowerInfo device_info_get_power();
    public double device_info_battery_level();
    public int device_info_battery_state();
    public boolean device_info_low_power_mode();
    public int device_info_thermal_state();
    public int device_info_memory_pressure();
    public double device_info_memory_available();
    public boolean device_info_power_saver();
    public int device_info_game_mode();
    public double device_info_thermal_headroom(int forecast_seconds);
    public int device_info_perf_session_create(double target_us);
    public int device_info_perf_report_work(double actual_us);
    public int device_info_perf_update_target(double target_us);
    public int device_info_perf_session_close();
    public int device_info_set_game_state(boolean is_loading, int mode);
    public int device_info_battery_listen(GMFunction callback);
    public void device_info_battery_unlisten();
    public int device_info_thermal_listen(GMFunction callback);
    public void device_info_thermal_unlisten();
    public int device_info_memory_listen(GMFunction callback);
    public void device_info_memory_unlisten();
    public int device_info_power_listen(GMFunction callback);
    public void device_info_power_unlisten();
    public int device_info_set_poll_interval(double seconds);
    public int device_info_simulate_battery(double level, int state, boolean low_power_mode);
    public int device_info_simulate_thermal(int state);
    public int device_info_simulate_memory_warning(int pressure);
    public int device_info_simulate_power(boolean power_saver, int game_mode);
    public void device_info_simulate_clear();
    public String device_info_get_version();
    public void device_info_shutdown();
}