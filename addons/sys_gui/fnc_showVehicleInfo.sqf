#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Show or hide Vehicle Info UI. Always hides it if disabled in the settings.
 *
 * Arguments:
 * 0: Show <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [true] call acre_sys_gui_fnc_showVehicleInfo
 *
 * Public: No
 */

params ["_show"];
TRACE_1("show vehicle info",_show);

if (_show && {GVAR(showVehicleInfo)}) then {
    (QGVAR(vehicleInfo) call BIS_fnc_rscLayer) cutRsc [QGVAR(vehicleInfo), "PLAIN", 0, false];
} else {
    (QGVAR(vehicleInfo) call BIS_fnc_rscLayer) cutText ["", "PLAIN"];
};
