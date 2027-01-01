#include "script_component.hpp"
/*
 * Author: 3Mydlo3, ACRE2Team
 * Sets the local player's initial direct speech volume level from the settings.
 * Group leaders use their own setting.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call acre_sys_gui_fnc_setInitialVolumeLevel
 *
 * Public: No
 */

GVAR(volumeLevel) = [GVAR(initialVolumeLevel), GVAR(initialVolumeLevelLeader)] select (acre_player isEqualTo leader acre_player);
TRACE_1("initial volume level",GVAR(volumeLevel));

// Force sending, as the plugin keeps the level from the previous mission
[GVAR(volumeLevel), true] call FUNC(setVoiceCurveLevel);
