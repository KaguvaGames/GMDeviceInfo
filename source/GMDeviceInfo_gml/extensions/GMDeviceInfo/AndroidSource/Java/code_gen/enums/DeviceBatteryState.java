// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceBatteryState
{
    Unknown((int)0),
    Discharging((int)1),
    Charging((int)2),
    Full((int)3),
    NotCharging((int)4),
    NoBattery((int)5);

    private final int value;
    private DeviceBatteryState(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceBatteryState from(int v)
    {
        switch (v)
        {
            case 0:
                return DeviceBatteryState.Unknown;
            case 1:
                return DeviceBatteryState.Discharging;
            case 2:
                return DeviceBatteryState.Charging;
            case 3:
                return DeviceBatteryState.Full;
            case 4:
                return DeviceBatteryState.NotCharging;
            case 5:
                return DeviceBatteryState.NoBattery;
            default:
                return null;
        }
    }
}