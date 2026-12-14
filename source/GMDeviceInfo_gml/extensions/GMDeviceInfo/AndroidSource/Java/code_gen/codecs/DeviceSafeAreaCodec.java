// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class DeviceSafeAreaCodec {
    private DeviceSafeAreaCodec()
    {
    }
    public static DeviceSafeArea read(ByteBuffer b)
    {
        boolean supported = GMExtWire.readBool(b);

        double left = GMExtWire.readF64(b);

        double top = GMExtWire.readF64(b);

        double right = GMExtWire.readF64(b);

        double bottom = GMExtWire.readF64(b);

        double width = GMExtWire.readF64(b);

        double height = GMExtWire.readF64(b);

        return new DeviceSafeArea(supported, left, top, right, bottom, width, height);
    }

    public static void write(GMExtWire.IByteWriter b, DeviceSafeArea obj)
    {
        GMExtWire.writeBool(b, obj.supported());

        GMExtWire.writeF64(b, obj.left());

        GMExtWire.writeF64(b, obj.top());

        GMExtWire.writeF64(b, obj.right());

        GMExtWire.writeF64(b, obj.bottom());

        GMExtWire.writeF64(b, obj.width());

        GMExtWire.writeF64(b, obj.height());

    }
}