#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            QGVAR(utilityRack),
            QGVAR(deskStation),
            QGVAR(portableStation),
            QGVAR(connectorBox),
            QGVAR(towerSmall1),
            QGVAR(towerSmall2),
            QGVAR(towerBig1),
            QGVAR(towerBig2),
            QGVAR(towerCommunication),
            QGVAR(moduleTower),
            QGVAR(moduleEdit)
        };
        weapons[] = {QUOTE(PORTABLE_ITEM)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"acre_main", "acre_api", "acre_sys_core", "acre_sys_gsa", "acre_sys_rack", "acre_sys_relay"};
        author = ECSTRING(main,Author);
        authors[] = {"Zorn"};
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgStations.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "RscEdit.hpp"
