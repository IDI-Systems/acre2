#include "script_component.hpp"
/*
 * Author: Zorn
 * Channel and push-to-talk key of one of the player's own radios, for the radio line and the hint.
 * The channel reads as the radio itself shows it: ACRE's own channel description (the text of its transmit hint),
 * shortened. PRC-343 "B1 - CH16" (block, channel), PRC-148 "G01 - <channel label>", PRC-152 and PRC-117F
 * "03 - <channel name>", the PRC-77 (no channels) its frequency, "45.00 MHz". "CH3" without a description.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * 0: Channel <STRING>
 * 1: Push-to-talk key, "" if the radio is not on one of the three <STRING>
 *
 * Example:
 * (["ACRE_PRC152_ID_3"] call acre_sys_babel_fnc_getRadioInfo) params ["_channel", "_ptt"];
 *
 * Public: No
 */

params [["_radioId", "", [""]]];

private _description = [_radioId, "getChannelDescription"] call EFUNC(sys_data,dataEvent);
private _channel = if (isNil "_description" || {!(_description isEqualType "")} || {_description isEqualTo ""}) then {
    format ["CH%1", [_radioId] call EFUNC(api,getRadioChannel)]
} else {
    {
        _description = [_description, _x select 0, _x select 1] call CBA_fnc_replace;
    } forEach [["Frequency: ", ""], ["Block ", "B"], ["Channel ", "CH"], [" -- Network ID ", " NET "]];
    _description
};

private _pttIndex = (([] call EFUNC(api,getMultiPushToTalkAssignment)) select [0, 3]) find _radioId;

[_channel, ["", format ["%1 %2", LLSTRING(ptt), _pttIndex + 1]] select (_pttIndex >= 0)]
