#include "script_component.hpp"
/*
 * Author: Zorn
 * Handles ACRE's "acre_remoteStartedSpeaking" event: remembers the unit, so its language can be shown above it.
 * ACRE stores the speaker's language on the unit before the event fires.
 *
 * Arguments:
 * 0: Speaking unit <OBJECT>
 * 1: ACRE speaking type <NUMBER>
 * 2: Radio ID <STRING> (radio: the transmitting radio)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_unit, 0, ""] call acre_sys_babel_fnc_onRemoteStartedSpeaking;
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_speakingType", -1, [0]], ["_radioId", "", [""]]];

if (isNull _unit || !(_speakingType in SPEAKING_TYPES_NEARBY)) exitWith {};

// until the stop event sets the linger time - the timeout only matters if that event never comes
_unit setVariable [QGVAR(speakingUntil), CBA_missionTime + SPEAKING_TIMEOUT];
GVAR(speakers) pushBackUnique _unit;

// radio: also listed on the radio HUD, with the own radios that receive it
if (_speakingType isEqualTo SPEAKING_TYPE_RADIO) then {
    [_unit, _radioId] call FUNC(onRadioTransmission);
};
