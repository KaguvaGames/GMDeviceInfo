// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DeviceMemoryEventCodec {
    private DeviceMemoryEventCodec()
    {
    }
    public static DeviceMemoryEvent read(ByteBuffer b)
    {
        int pressure = GMExtWire.readI32(b);

        String source = GMExtWire.readString(b);

        int platform_level = GMExtWire.readI32(b);

        double available = GMExtWire.readF64(b);

        double app_used = GMExtWire.readF64(b);

        boolean simulated = GMExtWire.readBool(b);

        return new DeviceMemoryEvent(pressure, source, platform_level, available, app_used, simulated);
    }

    public static void write(GMExtWire.IByteWriter b, DeviceMemoryEvent obj)
    {
        GMExtWire.writeI32(b, obj.pressure());

        GMExtWire.writeString(b, obj.source());

        GMExtWire.writeI32(b, obj.platform_level());

        GMExtWire.writeF64(b, obj.available());

        GMExtWire.writeF64(b, obj.app_used());

        GMExtWire.writeBool(b, obj.simulated());

    }
}