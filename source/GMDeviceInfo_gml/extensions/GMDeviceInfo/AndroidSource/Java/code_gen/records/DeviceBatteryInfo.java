// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;

public record DeviceBatteryInfo(boolean supported, double level, int state, int source, boolean plugged, boolean low_power_mode, boolean low_power_mode_supported, double seconds_to_empty, double seconds_to_full, double temperature, boolean has_temperature, boolean simulated) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 0;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        DeviceBatteryInfoCodec.write(b, this);
    }
}
