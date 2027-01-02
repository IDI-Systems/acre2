#include "script_component.hpp"
/*
 * Author: Zorn
 * A player wants to pack up a portable station. The server decides, see fnc_packUpServer.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [cursorObject, player] call acre_sys_station_fnc_packUp
 *
 * Public: No
 */

params ["_station", "_unit"];

if !([_station] call FUNC(isEmpty)) exitWith {
    [[ICON_RADIO_CALL], [LLSTRING(packUp_notEmpty)]] call CBA_fnc_notify;
};

if !(_unit canAdd QUOTE(PORTABLE_ITEM)) exitWith {
    [[ICON_RADIO_CALL], [LELSTRING(sys_gsa,inventoryFull)]] call CBA_fnc_notify;
};

[QGVAR(packUp), [_station, _unit]] call CBA_fnc_serverEvent;
