// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceThermalState
{
    Unknown((int)-1),
    Nominal((int)0),
    Fair((int)1),
    Serious((int)2),
    Critical((int)3);

    private final int value;
    private DeviceThermalState(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceThermalState from(int v)
    {
        switch (v)
        {
            case -1:
                return DeviceThermalState.Unknown;
            case 0:
                return DeviceThermalState.Nominal;
            case 1:
                return DeviceThermalState.Fair;
            case 2:
                return DeviceThermalState.Serious;
            case 3:
                return DeviceThermalState.Critical;
            default:
                return null;
        }
    }
}