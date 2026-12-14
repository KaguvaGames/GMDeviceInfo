// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DevicePowerSource
{
    Unknown((int)0),
    Battery((int)1),
    Mains((int)2),
    Usb((int)3),
    Wireless((int)4),
    Dock((int)5);

    private final int value;
    private DevicePowerSource(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DevicePowerSource from(int v)
    {
        switch (v)
        {
            case 0:
                return DevicePowerSource.Unknown;
            case 1:
                return DevicePowerSource.Battery;
            case 2:
                return DevicePowerSource.Mains;
            case 3:
                return DevicePowerSource.Usb;
            case 4:
                return DevicePowerSource.Wireless;
            case 5:
                return DevicePowerSource.Dock;
            default:
                return null;
        }
    }
}