// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DeviceInfoCodec {
    private DeviceInfoCodec()
    {
    }
    public static DeviceInfo read(ByteBuffer b)
    {
        String model = GMExtWire.readString(b);

        String manufacturer = GMExtWire.readString(b);

        String os_name = GMExtWire.readString(b);

        String os_version = GMExtWire.readString(b);

        int api_level = GMExtWire.readI32(b);

        String browser = GMExtWire.readString(b);

        int cpu_cores = GMExtWire.readI32(b);

        String cpu_arch = GMExtWire.readString(b);

        String cpu_name = GMExtWire.readString(b);

        double total_memory = GMExtWire.readF64(b);

        int form_factor = GMExtWire.readI32(b);

        boolean is_emulator = GMExtWire.readBool(b);

        boolean has_battery = GMExtWire.readBool(b);

        return new DeviceInfo(model, manufacturer, os_name, os_version, api_level, browser, cpu_cores, cpu_arch, cpu_name, total_memory, form_factor, is_emulator, has_battery);
    }

    public static void write(GMExtWire.IByteWriter b, DeviceInfo obj)
    {
        GMExtWire.writeString(b, obj.model());

        GMExtWire.writeString(b, obj.manufacturer());

        GMExtWire.writeString(b, obj.os_name());

        GMExtWire.writeString(b, obj.os_version());

        GMExtWire.writeI32(b, obj.api_level());

        GMExtWire.writeString(b, obj.browser());

        GMExtWire.writeI32(b, obj.cpu_cores());

        GMExtWire.writeString(b, obj.cpu_arch());

        GMExtWire.writeString(b, obj.cpu_name());

        GMExtWire.writeF64(b, obj.total_memory());

        GMExtWire.writeI32(b, obj.form_factor());

        GMExtWire.writeBool(b, obj.is_emulator());

        GMExtWire.writeBool(b, obj.has_battery());

    }
}