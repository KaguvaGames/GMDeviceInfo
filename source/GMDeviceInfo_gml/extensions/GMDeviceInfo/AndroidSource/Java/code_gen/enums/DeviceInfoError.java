// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceInfoError
{
    Ok((int)0),
    Unsupported((int)-1),
    InvalidArgument((int)-2);

    private final int value;
    private DeviceInfoError(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceInfoError from(int v)
    {
        switch (v)
        {
            case 0:
                return DeviceInfoError.Ok;
            case -1:
                return DeviceInfoError.Unsupported;
            case -2:
                return DeviceInfoError.InvalidArgument;
            default:
                return null;
        }
    }
}