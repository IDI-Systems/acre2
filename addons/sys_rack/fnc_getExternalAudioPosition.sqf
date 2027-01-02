#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns where the speaker of a radio is.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Position ASL <ARRAY>
 *
 * Example:
 * ["ACRE_PRC152_ID_1"] call acre_sys_rack_fnc_getExternalAudioPosition
 *
 * Public: No
 */

params ["_radioId"];

if !([_radioId] call FUNC(hasSpeaker)) exitWith {
    [_radioId, "getExternalAudioPosition"] call EFUNC(sys_data,physicalEvent)
};

private _object = [_radioId] call EFUNC(sys_radio,getRadioObject);

_object modelToWorldVisualWorld (_object selectionPosition ["speaker", "Memory"])
