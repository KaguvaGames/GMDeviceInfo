// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DeviceMemoryInfoCodec {
    private DeviceMemoryInfoCodec()
    {
    }
    public static DeviceMemoryInfo read(ByteBuffer b)
    {
        double total = GMExtWire.readF64(b);

        double available = GMExtWire.readF64(b);

        double app_used = GMExtWire.readF64(b);

        double app_available = GMExtWire.readF64(b);

        int pressure = GMExtWire.readI32(b);

        boolean low_memory = GMExtWire.readBool(b);

        boolean low_ram_device = GMExtWire.readBool(b);

        return new DeviceMemoryInfo(total, available, app_used, app_available, pressure, low_memory, low_ram_device);
    }

    public static void write(GMExtWire.IByteWriter b, DeviceMemoryInfo obj)
    {
        GMExtWire.writeF64(b, obj.total());

        GMExtWire.writeF64(b, obj.available());

        GMExtWire.writeF64(b, obj.app_used());

        GMExtWire.writeF64(b, obj.app_available());

        GMExtWire.writeI32(b, obj.pressure());

        GMExtWire.writeBool(b, obj.low_memory());

        GMExtWire.writeBool(b, obj.low_ram_device());

    }
}