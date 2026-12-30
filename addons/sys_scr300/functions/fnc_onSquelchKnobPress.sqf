#include "..\script_component.hpp"
/*
 * Author: ACRE2Team
 * Handles the event of turning the channel radio knob or changing the block. It essentially sets a new channel as active
 * and plays the necessary sounds.
 *
 * Arguments:
 * 0: Array with the second entry identifying if it was a left or right click <ARRAY>
 * 1: Is changing block <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [["", 0], 0] call acre_sys_scr300_fnc_onSquelchKnobPress
 *
 * Public: No
 */

params ["_handlerarray", "_knob"];

private _key = _handlerarray select 1;

private _currentDirection = -1;
if (_key == 0) then {
    // left click
    _currentDirection = 1;
};

private _currentSquelch =  GET_STATE("squelch");

private _newSquelch = _currentSquelch;

if (_knob == 0) then {
    _newSquelch = ((_newSquelch + _currentDirection) max 0) min 3;
};

TRACE_2("Squelch",_newSquelch,_currentSquelch);
if (_newSquelch != _currentSquelch) then {
    SET_STATE("squelch",_newSquelch);

    ["Acre_GenericClick", [0,0,0], [0,0,0], 1, false] call EFUNC(sys_sounds,playSound);
    [MAIN_DISPLAY] call FUNC(render);
};
