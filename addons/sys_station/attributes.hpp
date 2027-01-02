// 3DEN attributes, for the objects and the module

// The model shows its size in 3DEN too
#define RADIO_ATTRIBUTE(slot,default) \
    class GVAR(radio##slot) { \
        displayName = CSTRING(radio##slot); \
        tooltip = CSTRING(radio_tooltip); \
        property = QGVAR(radio##slot); \
        control = "Combo"; \
        typeName = "STRING"; \
        defaultValue = default; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(radio##slot),_value)]; if (is3DEN) then {[_this] call FUNC(updateLook)}); \
        class Values { \
            class none { name = CSTRING(none); value = ""; }; \
            class prc117f { name = "AN/PRC-117F"; value = "ACRE_PRC117F"; }; \
            class prc152 { name = "AN/PRC-152"; value = "ACRE_PRC152"; }; \
            class prc148 { name = "AN/PRC-148"; value = "ACRE_PRC148"; }; \
            class prc77 { name = "AN/PRC-77"; value = "ACRE_PRC77"; }; \
            class sem70 { name = "SEM 70"; value = "ACRE_SEM70"; }; \
        }; \
    }

#define CHANNEL_ATTRIBUTE(slot) \
    class GVAR(channel##slot) { \
        displayName = CSTRING(channel##slot); \
        tooltip = CSTRING(channel_tooltip); \
        property = QGVAR(channel##slot); \
        control = "EditShort"; \
        typeName = "NUMBER"; \
        validate = "number"; \
        defaultValue = QUOTE(slot); \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(channel##slot),_value)]); \
    }

#define MODE_ATTRIBUTE \
    class GVAR(mode) { \
        displayName = CSTRING(mode); \
        tooltip = CSTRING(mode_tooltip); \
        property = QGVAR(mode); \
        control = "Combo"; \
        typeName = "STRING"; \
        defaultValue = "'relay'"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(mode),_value)]); \
        class Values { \
            class relay { name = CSTRING(modeRelay); value = MODE_RELAY; }; \
            class operator { name = CSTRING(modeOperator); value = MODE_OPERATOR; }; \
        }; \
    }

#define PRESET_ATTRIBUTE \
    class GVAR(preset) { \
        displayName = CSTRING(preset); \
        tooltip = CSTRING(preset_tooltip); \
        property = QGVAR(preset); \
        control = "Edit"; \
        typeName = "STRING"; \
        defaultValue = "'default'"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(preset),_value)]); \
    }

#define STATION_ATTRIBUTES \
    PRESET_ATTRIBUTE; \
    RADIO_ATTRIBUTE(1,"'ACRE_PRC117F'"); \
    CHANNEL_ATTRIBUTE(1); \
    RADIO_ATTRIBUTE(2,"''"); \
    CHANNEL_ATTRIBUTE(2); \
    RADIO_ATTRIBUTE(3,"''"); \
    CHANNEL_ATTRIBUTE(3); \
    RADIO_ATTRIBUTE(4,"''"); \
    CHANNEL_ATTRIBUTE(4); \
    RADIO_ATTRIBUTE(5,"''"); \
    CHANNEL_ATTRIBUTE(5)

// Arma doesn't return what an object is synchronized with, so it is the name
#define LINK_ATTRIBUTE \
    class GVAR(linkName) { \
        displayName = CSTRING(linkName); \
        tooltip = CSTRING(linkName_tooltip); \
        property = QGVAR(linkName); \
        control = "Edit"; \
        typeName = "STRING"; \
        defaultValue = "''"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(linkName),_value)]); \
    }

#define ANTENNA_ATTRIBUTE(socket) \
    class GVAR(antenna##socket) { \
        displayName = CSTRING(antenna##socket); \
        tooltip = CSTRING(antenna_tooltip); \
        property = QGVAR(antenna##socket); \
        control = "Combo"; \
        typeName = "STRING"; \
        defaultValue = "'ACRE_123CM_VHF_TNC'"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(antenna##socket),_value)]); \
        class Values { \
            class tower { name = CSTRING(antennaTower); value = "ACRE_123CM_VHF_TNC"; }; \
            class groundSpike { name = CSTRING(antennaGroundSpike); value = "ACRE_243CM_VHF_TNC"; }; \
            class groundSpikeMast { name = CSTRING(antennaGroundSpikeMast); value = "ACRE_643CM_VHF_TNC"; }; \
        }; \
    }

// 0: taken from the tower
#define BOX_ATTRIBUTES \
    class GVAR(socketCount) { \
        displayName = CSTRING(socketCount); \
        tooltip = CSTRING(socketCount_tooltip); \
        property = QGVAR(socketCount); \
        control = "Combo"; \
        typeName = "NUMBER"; \
        defaultValue = "0"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(socketCount),_value)]); \
        class Values { \
            class automatic { name = CSTRING(automatic); value = 0; }; \
            class sockets2 { name = "2"; value = 2; }; \
            class sockets3 { name = "3"; value = 3; }; \
            class sockets4 { name = "4"; value = 4; }; \
            class sockets5 { name = "5"; value = 5; }; \
            class sockets6 { name = "6"; value = 6; }; \
        }; \
    }; \
    class GVAR(antennaHeight) { \
        displayName = CSTRING(antennaHeight); \
        tooltip = CSTRING(antennaHeight_tooltip); \
        property = QGVAR(antennaHeight); \
        control = "EditShort"; \
        typeName = "NUMBER"; \
        validate = "number"; \
        defaultValue = "0"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(antennaHeight),_value)]); \
    }; \
    ANTENNA_ATTRIBUTE(1); \
    ANTENNA_ATTRIBUTE(2); \
    ANTENNA_ATTRIBUTE(3); \
    ANTENNA_ATTRIBUTE(4); \
    ANTENNA_ATTRIBUTE(5); \
    ANTENNA_ATTRIBUTE(6)
