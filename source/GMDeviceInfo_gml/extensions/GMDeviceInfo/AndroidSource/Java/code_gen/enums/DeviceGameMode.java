// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceGameMode
{
    Unknown((int)-1),
    Unsupported((int)0),
    Standard((int)1),
    Performance((int)2),
    Battery((int)3),
    Custom((int)4);

    private final int value;
    private DeviceGameMode(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceGameMode from(int v)
    {
        switch (v)
        {
            case -1:
                return DeviceGameMode.Unknown;
            case 0:
                return DeviceGameMode.Unsupported;
            case 1:
                return DeviceGameMode.Standard;
            case 2:
                return DeviceGameMode.Performance;
            case 3:
                return DeviceGameMode.Battery;
            case 4:
                return DeviceGameMode.Custom;
            default:
                return null;
        }
    }
}