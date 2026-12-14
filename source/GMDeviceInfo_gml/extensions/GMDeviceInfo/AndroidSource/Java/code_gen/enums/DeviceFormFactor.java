// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum DeviceFormFactor
{
    Unknown((int)0),
    Phone((int)1),
    Tablet((int)2),
    Desktop((int)3),
    Laptop((int)4),
    Tv((int)5);

    private final int value;
    private DeviceFormFactor(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static DeviceFormFactor from(int v)
    {
        switch (v)
        {
            case 0:
                return DeviceFormFactor.Unknown;
            case 1:
                return DeviceFormFactor.Phone;
            case 2:
                return DeviceFormFactor.Tablet;
            case 3:
                return DeviceFormFactor.Desktop;
            case 4:
                return DeviceFormFactor.Laptop;
            case 5:
                return DeviceFormFactor.Tv;
            default:
                return null;
        }
    }
}