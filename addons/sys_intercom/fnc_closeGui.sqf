#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Handles closing the intercom GUI.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * GUI successfully closed <BOOL>
 *
 * Example:
 * [1, true] call acre_sys_intercom_fnc_closeGui
 *
 * Public: No
 */

// Always reset, GUI could not be opened again if it was closed after leaving the vehicle
GVAR(guiOpened) = false;
GVAR(activeIntercom) = -1;

// The case of a player exiting a vehicle with UI opened is handled in the vehicle CBA EH
private _vehiclePlayer = vehicle acre_player;
if (_vehiclePlayer isEqualTo acre_player) exitWith {false};

[_vehiclePlayer, acre_player] call FUNC(updateVehicleInfoText);

if (GVAR(configChanged)) then {
    [_vehiclePlayer, acre_player] call FUNC(saveStationConfiguration);
};

true
