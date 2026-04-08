classdef ENUM_GPS_FIXTYPE < Simulink.IntEnumType
    enumeration
        NO_GPS (MAV.GPS_FIX_TYPE_NO_GPS)
        NO_FIX (MAV.GPS_FIX_TYPE_NO_FIX)
        FIX_2D (MAV.GPS_FIX_TYPE_2D_FIX)
        FIX_3D (MAV.GPS_FIX_TYPE_3D_FIX)
        DGPS (MAV.GPS_FIX_TYPE_DGPS)
        RTK_FLOAT (MAV.GPS_FIX_TYPE_RTK_FLOAT)
        RTK_FIXED (MAV.GPS_FIX_TYPE_RTK_FIXED)
        STATIC (MAV.GPS_FIX_TYPE_STATIC)
        PPP (MAV.GPS_FIX_TYPE_PPP)
    end
    methods (Static = true)
        function retVal = getDescription()
            retVal = 'GPS Fixtype';
        end
        function retVal = getDefaultValue()
            retVal = ENUM_GPS_FIXTYPE.NO_GPS;
        end
        function retVal = addClassNameToEnumNames()
            retVal = true;
        end
    end
end

