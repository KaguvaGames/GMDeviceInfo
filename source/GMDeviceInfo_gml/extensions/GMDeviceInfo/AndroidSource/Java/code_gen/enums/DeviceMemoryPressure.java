// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceMemoryPressure
{
    Unknown((int)-1),
    Normal((int)0),
    Warning((int)1),
    Critical((int)2);

    private final int value;
    private DeviceMemoryPressure(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceMemoryPressure from(int v)
    {
        switch (v)
        {
            case -1:
                return DeviceMemoryPressure.Unknown;
            case 0:
                return DeviceMemoryPressure.Normal;
            case 1:
                return DeviceMemoryPressure.Warning;
            case 2:
                return DeviceMemoryPressure.Critical;
            default:
                return null;
        }
    }
}