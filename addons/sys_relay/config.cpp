#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {QGVAR(towerMedium), QGVAR(towerLarge)};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"acre_main", "acre_sys_core", "acre_sys_rack", "acre_sys_signal"};
        author = ECSTRING(main,Author);
        authors[] = {"Zorn"};
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgRelayRadios.hpp"
#include "CfgVehicles.hpp"
