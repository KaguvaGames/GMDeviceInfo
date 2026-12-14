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
    public double device_info_battery_level();
    public int device_info_battery_state();
    public boolean device_info_low_power_mode();
    public int device_info_thermal_state();
    public int device_info_memory_pressure();
    public double device_info_memory_available();
    public int device_info_battery_listen(GMFunction callback);
    public void device_info_battery_unlisten();
    public int device_info_thermal_listen(GMFunction callback);
    public void device_info_thermal_unlisten();
    public int device_info_memory_listen(GMFunction callback);
    public void device_info_memory_unlisten();
    public int device_info_set_poll_interval(double seconds);
    public int device_info_simulate_battery(double level, int state, boolean low_power_mode);
    public int device_info_simulate_thermal(int state);
    public int device_info_simulate_memory_warning(int pressure);
    public void device_info_simulate_clear();
    public String device_info_get_version();
    public void device_info_shutdown();
}