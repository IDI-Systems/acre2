#include "..\script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets the desired channel as current.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event: "setCurrentChannel" <STRING> (Unused)
 * 2: Event data, in the same 340-offset numbering FUNC(getCurrentChannel) returns <NUMBER>
 * 3: Radio data <HASH>
 * 4: Remote <BOOL> (Unused)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["ACRE_FUSPRECHF_ID_1", "setCurrentChannel", 345, _radioData, false] call acre_sys_scr300_fnc_setCurrentChannel
 *
 * Public: No
 */

TRACE_1("",_this);
params ["_radioId", "", "_eventData", "_radioData", ""];

//derive raw channel from event data and remove UI offset
private _rawChannel = _eventData;

private _channelsCount = count ([_radioId, "getState", "channels"] call EFUNC(sys_data,dataEvent)) - 1;
_rawChannel = (0 max _rawChannel) min _channelsCount;

TRACE_1("SETTING CURRENT CHANNEL",_this);
HASH_SET(_radioData,"currentChannel",_rawChannel);
