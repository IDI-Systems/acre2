#include "script_component.hpp"
/*
 * Author: Zorn
 * Gives a unit the item of the portable station it has packed up. It lies on the ground if there is no space for it any more. Runs
 * where the unit is local.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call acre_sys_station_fnc_giveItem
 *
 * Public: No
 */

params ["_unit"];

if (EGVAR(sys_core,aceLoaded) && {stance _unit == "STAND"}) then {
    [_unit, "AmovPercMstpSrasWrflDnon_diary"] call ace_common_fnc_doAnimation;
};

if (alive _unit && {_unit canAdd QUOTE(PORTABLE_ITEM)}) exitWith {
    _unit addItem QUOTE(PORTABLE_ITEM);
};

private _holder = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_holder setPosASL (getPosASL _unit);
_holder addItemCargoGlobal [QUOTE(PORTABLE_ITEM), 1];
