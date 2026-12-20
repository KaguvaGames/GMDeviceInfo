// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceGameStateMode
{
    Unknown((int)0),
    None((int)1),
    GameplayInterruptible((int)2),
    GameplayUninterruptible((int)3),
    Content((int)4);

    private final int value;
    private DeviceGameStateMode(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceGameStateMode from(int v)
    {
        switch (v)
        {
            case 0:
                return DeviceGameStateMode.Unknown;
            case 1:
                return DeviceGameStateMode.None;
            case 2:
                return DeviceGameStateMode.GameplayInterruptible;
            case 3:
                return DeviceGameStateMode.GameplayUninterruptible;
            case 4:
                return DeviceGameStateMode.Content;
            default:
                return null;
        }
    }
}