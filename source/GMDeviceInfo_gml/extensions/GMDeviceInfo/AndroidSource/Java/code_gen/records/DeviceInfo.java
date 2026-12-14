// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;

public record DeviceInfo(String model, String manufacturer, String os_name, String os_version, int api_level, String browser, int cpu_cores, String cpu_arch, String cpu_name, double total_memory, int form_factor, boolean is_emulator, boolean has_battery) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 4;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        DeviceInfoCodec.write(b, this);
    }
}
