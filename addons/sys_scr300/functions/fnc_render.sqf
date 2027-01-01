#include "..\script_component.hpp"
/*
 * Author: ACRE2Team
 * Renders the radio when opened.
 *
 * Arguments:
 * 0: Display identifier <NUMBER>
 *
 * Return Value:
 * True <BOOL>
 *
 * Example:
 * [DisplayID] call acre_sys_scr300_fnc_render
 *
 * Public: No
 */

#define RADIO_CTRL(var1) (_display displayCtrl var1)


params ["_display"];

private _currentAbsChannel = [GVAR(currentRadioId)] call FUNC(getCurrentChannelInternal);
private _currentChannel = _currentAbsChannel;


//private _currentChannelKnobState = _currentChannelArray select 0; //channel from 0 to 15
private _currentVolume = GET_STATE("volume"); //from 0 to 1
private _currentVolumeKnobState = round (_currentVolume * 5);

private _currentSquelchState = GET_STATE("squelch");

{_x ctrlEnable false;} forEach [RADIO_CTRL(201),RADIO_CTRL(202),RADIO_CTRL(203)];

{
    (RADIO_CTRL(_x)) ctrlSetFade 0;
    (RADIO_CTRL(_x)) ctrlCommit 0;
} forEach [106,107,108];

RADIO_CTRL(106) ctrlSetText format [QPATHTOF(Data\knobs\channel\scr300_frequency_%1.paa), _currentChannel];
RADIO_CTRL(107) ctrlSetText format [QPATHTOF(Data\knobs\volume\scr300_volume_%1.paa), _currentVolumeKnobState];
RADIO_CTRL(108) ctrlSetText format [QPATHTOF(Data\knobs\squelch\scr300_squelch_%1.paa), _currentSquelchState];
RADIO_CTRL(201) ctrlSetTooltip format ["%1: %2",LELSTRING(sys_radio,ui_CurrentChannel), _currentChannel];
RADIO_CTRL(202) ctrlSetTooltip format ["%1: %2%3", LELSTRING(sys_radio,ui_CurrentVolume),round (_currentVolume * 100), "%"];
RADIO_CTRL(203) ctrlSetTooltip format ["%1: %2", "Current Squelch", _currentSquelchState];

{_x ctrlEnable true;} forEach [RADIO_CTRL(201),RADIO_CTRL(202),RADIO_CTRL(203)];

TRACE_3("rendering",_currentChannel,_currentVolume,EGVAR(sys_radio,currentRadioDialog));
true
