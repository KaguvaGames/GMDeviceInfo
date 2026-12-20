// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DevicePowerInfoCodec {
    private DevicePowerInfoCodec()
    {
    }
    public static DevicePowerInfo read(ByteBuffer b)
    {
        boolean power_saver_supported = GMExtWire.readBool(b);

        boolean power_saver = GMExtWire.readBool(b);

        int game_mode = GMExtWire.readI32(b);

        boolean game_state_supported = GMExtWire.readBool(b);

        boolean perf_hint_supported = GMExtWire.readBool(b);

        boolean perf_session_active = GMExtWire.readBool(b);

        double perf_preferred_rate_us = GMExtWire.readF64(b);

        boolean simulated = GMExtWire.readBool(b);

        return new DevicePowerInfo(power_saver_supported, power_saver, game_mode, game_state_supported, perf_hint_supported, perf_session_active, perf_preferred_rate_us, simulated);
    }

    public static void write(GMExtWire.IByteWriter b, DevicePowerInfo obj)
    {
        GMExtWire.writeBool(b, obj.power_saver_supported());

        GMExtWire.writeBool(b, obj.power_saver());

        GMExtWire.writeI32(b, obj.game_mode());

        GMExtWire.writeBool(b, obj.game_state_supported());

        GMExtWire.writeBool(b, obj.perf_hint_supported());

        GMExtWire.writeBool(b, obj.perf_session_active());

        GMExtWire.writeF64(b, obj.perf_preferred_rate_us());

        GMExtWire.writeBool(b, obj.simulated());

    }
}