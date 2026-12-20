// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

public abstract class GMDeviceInfoInternal extends RunnerSocial implements GMDeviceInfoInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMDeviceInfo_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    public double __EXT_NATIVE__device_info_get_battery(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        DeviceBatteryInfo __result = device_info_get_battery();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct DeviceBatteryInfo
        DeviceBatteryInfoCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__device_info_get_thermal(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        DeviceThermalInfo __result = device_info_get_thermal();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct DeviceThermalInfo
        DeviceThermalInfoCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__device_info_get_memory(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        DeviceMemoryInfo __result = device_info_get_memory();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct DeviceMemoryInfo
        DeviceMemoryInfoCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__device_info_get_device(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        DeviceInfo __result = device_info_get_device();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct DeviceInfo
        DeviceInfoCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__device_info_get_safe_area(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        DeviceSafeArea __result = device_info_get_safe_area();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct DeviceSafeArea
        DeviceSafeAreaCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__device_info_get_power(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        DevicePowerInfo __result = device_info_get_power();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct DevicePowerInfo
        DevicePowerInfoCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__device_info_battery_level()
    {
        double __result = device_info_battery_level();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_battery_state()
    {
        int __result = device_info_battery_state();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_low_power_mode()
    {
        boolean __result = device_info_low_power_mode();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__device_info_thermal_state()
    {
        int __result = device_info_thermal_state();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_memory_pressure()
    {
        int __result = device_info_memory_pressure();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_memory_available()
    {
        double __result = device_info_memory_available();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_power_saver()
    {
        boolean __result = device_info_power_saver();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__device_info_game_mode()
    {
        int __result = device_info_game_mode();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_thermal_headroom(double forecast_seconds)
    {
        double __result = device_info_thermal_headroom((int)forecast_seconds);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_perf_session_create(double target_us)
    {
        int __result = device_info_perf_session_create((double)target_us);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_perf_report_work(double actual_us)
    {
        int __result = device_info_perf_report_work((double)actual_us);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_perf_update_target(double target_us)
    {
        int __result = device_info_perf_update_target((double)target_us);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_perf_session_close()
    {
        int __result = device_info_perf_session_close();
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_set_game_state(double is_loading, double mode)
    {
        int __result = device_info_set_game_state(is_loading != 0, (int)mode);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_battery_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = device_info_battery_listen(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_battery_unlisten()
    {
        device_info_battery_unlisten();
        return 0;
    }

    public double __EXT_NATIVE__device_info_thermal_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = device_info_thermal_listen(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_thermal_unlisten()
    {
        device_info_thermal_unlisten();
        return 0;
    }

    public double __EXT_NATIVE__device_info_memory_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = device_info_memory_listen(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_memory_unlisten()
    {
        device_info_memory_unlisten();
        return 0;
    }

    public double __EXT_NATIVE__device_info_power_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = device_info_power_listen(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_power_unlisten()
    {
        device_info_power_unlisten();
        return 0;
    }

    public double __EXT_NATIVE__device_info_set_poll_interval(double seconds)
    {
        int __result = device_info_set_poll_interval((double)seconds);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_simulate_battery(double level, double state, double low_power_mode)
    {
        int __result = device_info_simulate_battery((double)level, (int)state, low_power_mode != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_simulate_thermal(double state)
    {
        int __result = device_info_simulate_thermal((int)state);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_simulate_memory_warning(double pressure)
    {
        int __result = device_info_simulate_memory_warning((int)pressure);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_simulate_power(double power_saver, double game_mode)
    {
        int __result = device_info_simulate_power(power_saver != 0, (int)game_mode);
        return (double)__result;
    }

    public double __EXT_NATIVE__device_info_simulate_clear()
    {
        device_info_simulate_clear();
        return 0;
    }

    public String __EXT_NATIVE__device_info_get_version()
    {
        String __result = device_info_get_version();
        return __result;
    }

    public double __EXT_NATIVE__device_info_shutdown()
    {
        device_info_shutdown();
        return 0;
    }

}