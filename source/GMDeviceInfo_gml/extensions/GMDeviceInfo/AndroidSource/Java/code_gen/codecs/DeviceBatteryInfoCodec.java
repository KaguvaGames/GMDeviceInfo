// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DeviceBatteryInfoCodec {
    private DeviceBatteryInfoCodec()
    {
    }
    public static DeviceBatteryInfo read(ByteBuffer b)
    {
        boolean supported = GMExtWire.readBool(b);

        double level = GMExtWire.readF64(b);

        int state = GMExtWire.readI32(b);

        int source = GMExtWire.readI32(b);

        boolean plugged = GMExtWire.readBool(b);

        boolean low_power_mode = GMExtWire.readBool(b);

        boolean low_power_mode_supported = GMExtWire.readBool(b);

        double seconds_to_empty = GMExtWire.readF64(b);

        double seconds_to_full = GMExtWire.readF64(b);

        double temperature = GMExtWire.readF64(b);

        boolean has_temperature = GMExtWire.readBool(b);

        boolean simulated = GMExtWire.readBool(b);

        return new DeviceBatteryInfo(supported, level, state, source, plugged, low_power_mode, low_power_mode_supported, seconds_to_empty, seconds_to_full, temperature, has_temperature, simulated);
    }

    public static void write(GMExtWire.IByteWriter b, DeviceBatteryInfo obj)
    {
        GMExtWire.writeBool(b, obj.supported());

        GMExtWire.writeF64(b, obj.level());

        GMExtWire.writeI32(b, obj.state());

        GMExtWire.writeI32(b, obj.source());

        GMExtWire.writeBool(b, obj.plugged());

        GMExtWire.writeBool(b, obj.low_power_mode());

        GMExtWire.writeBool(b, obj.low_power_mode_supported());

        GMExtWire.writeF64(b, obj.seconds_to_empty());

        GMExtWire.writeF64(b, obj.seconds_to_full());

        GMExtWire.writeF64(b, obj.temperature());

        GMExtWire.writeBool(b, obj.has_temperature());

        GMExtWire.writeBool(b, obj.simulated());

    }
}