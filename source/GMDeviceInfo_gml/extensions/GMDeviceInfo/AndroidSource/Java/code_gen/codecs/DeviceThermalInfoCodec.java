// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DeviceThermalInfoCodec {
    private DeviceThermalInfoCodec()
    {
    }
    public static DeviceThermalInfo read(ByteBuffer b)
    {
        boolean supported = GMExtWire.readBool(b);

        int state = GMExtWire.readI32(b);

        int platform_status = GMExtWire.readI32(b);

        double headroom = GMExtWire.readF64(b);

        double temperature = GMExtWire.readF64(b);

        boolean has_temperature = GMExtWire.readBool(b);

        boolean simulated = GMExtWire.readBool(b);

        return new DeviceThermalInfo(supported, state, platform_status, headroom, temperature, has_temperature, simulated);
    }

    public static void write(GMExtWire.IByteWriter b, DeviceThermalInfo obj)
    {
        GMExtWire.writeBool(b, obj.supported());

        GMExtWire.writeI32(b, obj.state());

        GMExtWire.writeI32(b, obj.platform_status());

        GMExtWire.writeF64(b, obj.headroom());

        GMExtWire.writeF64(b, obj.temperature());

        GMExtWire.writeBool(b, obj.has_temperature());

        GMExtWire.writeBool(b, obj.simulated());

    }
}