#include "script_component.hpp"
/*
 * Author: Zorn
 * Draw3D handler: draws the Zeus tags (FUNC(drawZeus)) first, so the speech bubbles come out on top of them,
 * then drops units that stopped speaking from the speaker list and draws the speech bubbles above the others,
 * see FUNC(getIcons). showHUD false hides them by itself - the engine does that for drawIcon3D.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * addMissionEventHandler ["Draw3D", {call acre_sys_babel_fnc_draw}];
 *
 * Public: No
 */

call FUNC(drawZeus);

if (GVAR(speakers) isEqualTo []) exitWith {};

// drop units that stopped speaking longer ago than the linger time, or whose stop event never came
private _now = CBA_missionTime;
GVAR(speakers) = GVAR(speakers) select {
    alive _x && {(_x getVariable [QGVAR(speakingUntil), 0]) > _now}
};

// notification only: bubbles just for Zeus, where there are no notifications
if (GVAR(speakerMode) isEqualTo SPEAKER_OFF) exitWith {};
if (GVAR(speakerMode) isEqualTo SPEAKER_NOTIFICATION && {isNull findDisplay ZEUS_DISPLAY}) exitWith {};

{drawIcon3D (_x select 2)} forEach (call FUNC(getIcons));
