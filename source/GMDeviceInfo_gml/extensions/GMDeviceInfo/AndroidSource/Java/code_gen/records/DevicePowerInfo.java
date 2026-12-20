// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;

public record DevicePowerInfo(boolean power_saver_supported, boolean power_saver, int game_mode, boolean game_state_supported, boolean perf_hint_supported, boolean perf_session_active, double perf_preferred_rate_us, boolean simulated) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 6;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        DevicePowerInfoCodec.write(b, this);
    }
}
