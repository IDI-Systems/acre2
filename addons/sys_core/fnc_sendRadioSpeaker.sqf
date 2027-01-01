#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sends everything the local player hears of a speaking unit on radios and through voice links to TeamSpeak.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Sources, each with volume, signal quality, signal model, is loudspeaker and position <ARRAY>
 * 2: Number of sources sent in this loop for each TeamSpeak ID, modified in place <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [unit, [[1, 1, 0, false, [0, 0, 0]]], createHashMap] call acre_sys_core_fnc_sendRadioSpeaker
 *
 * Public: No
 */

params ["_unit", "_params", "_sentRadioCounts"];

private _canUnderstand = [_unit] call FUNC(canUnderstand);
private _speakingId = GET_TS3ID(_unit);
private _radioCount = count _params;
_sentRadioCounts set [_speakingId, _radioCount];

// The plugin keeps playing radios it gets no more data for, silence those that are no longer heard
for "_i" from (_radioCount + 1) to (GVAR(sentRadioCounts) getOrDefault [_speakingId, 0]) do {
    _params pushBack SILENT_RADIO_PARAMS;
};

private _paramArray = ["r", _speakingId, !_canUnderstand, count _params];
_paramArray append (flatten _params);
["updateSpeakingData", _paramArray] call EFUNC(sys_rpc,callRemoteProcedure);
