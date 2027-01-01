#include "script_component.hpp"
/*
 * Author: Zorn
 * Subtitles: draws the lines of FUNC(getSubtitles) at the bottom centre of the screen, over the Zeus interface too:
 *   <arrow in the rough direction of the speaker> <language> <(whisper) or (shout)>
 * Without the arrow if the setting says so. The arrows stay in one column. Position: the game's layout editor. At the default position the lines move up in
 * aircraft, out of the way of the gauges, and above ACRE's volume bar where they would cover it, which depends on the
 * interface size. There are only as many as don't reach the middle of the screen.
 * Hidden together with the game's HUD (showHUD false). Only rewrites the controls when something changes.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Number of shown lines <NUMBER>
 *
 * Example:
 * [{call acre_sys_babel_fnc_updateSubtitles}, 0.1] call CBA_fnc_addPerFrameHandler;
 *
 * Public: No
 */

// nobody speaks or switched off, and no line left to hide
if (
    GVAR(subtitleState) isEqualTo []
    && {GVAR(speakers) isEqualTo [] || {(call FUNC(getDisplays)) select 2 isEqualTo SUBTITLES_OFF}}
) exitWith {0};

private _display = findDisplay ZEUS_DISPLAY;
if (isNull _display) then {_display = findDisplay 46};
if (isNull _display) exitWith {0};

// layout in rows and columns of the interface grid, so it follows the interface size
private _gridW = GRID_W;
private _gridH = GRID_H;
private _lineH = SUBTITLE_LINE * _gridH;
private _defaultY = SUBTITLES_DEFAULT_Y;
private _posX = profileNamespace getVariable ["IGUI_grid_ACRE_subtitles_X", SUBTITLES_DEFAULT_X];
private _posY = profileNamespace getVariable ["IGUI_grid_ACRE_subtitles_Y", _defaultY];
private _bottom = _posY + SUBTITLES_DEFAULT_H;
private _maxLines = SUBTITLES_MAX;
if (abs (_posY - _defaultY) < 0.01) then {
    if ((vehicle acre_player) isKindOf "Air") then {_bottom = _bottom - SUBTITLES_AIRCRAFT * _gridH};
    private _barY = VOLUME_BAR_Y;
    if (_bottom > _barY && {_bottom - SUBTITLES_DEFAULT_H < _barY + VOLUME_BAR_H}) then {_bottom = _barY};
    _maxLines = floor ((_bottom - safeZoneY - SUBTITLES_TOP * safeZoneH) / _lineH) max 1 min SUBTITLES_MAX;
};

private _lines = [];
if (shownHUD param [0, true]) then {
    _lines = [_maxLines] call FUNC(getSubtitles);
} else {
    GVAR(subtitleUnits) = []; // nobody has a line to keep
};

private _shown = _lines apply {_x select [0, 3]}; // without the speaker
private _look = [_display, _posX, _bottom, _lineH, GVAR(colorBase), GVAR(colorUnknown)];
if (_shown isEqualTo GVAR(subtitleState) && {_look isEqualTo GVAR(subtitleLook)}) exitWith {count _lines};
GVAR(subtitleState) = _shown;
GVAR(subtitleLook)  = _look;

// controls per line: [plate behind the arrow, text with its plate, arrow] - created on first use and for a new display
private _ctrls = uiNamespace getVariable [QGVAR(subtitleCtrls), []];
if (_ctrls isNotEqualTo [] && {ctrlParent ((_ctrls select 0) select 0) isNotEqualTo _display}) then {
    {{ctrlDelete _x} forEach _x} forEach _ctrls;
    _ctrls = [];
};
while {count _ctrls < SUBTITLES_MAX} do {
    private _line = ["RscText", "RscText", "RscPicture"] apply {_display ctrlCreate [_x, -1]};
    {_x ctrlEnable false} forEach _line;
    (_line select 0) ctrlSetBackgroundColor [0, 0, 0, 0.8];
    (_line select 1) ctrlSetBackgroundColor [0, 0, 0, 0.6];
    (_line select 1) ctrlSetFont ICON_TEXT_FONT;
    (_line select 2) ctrlSetText ICON_ARROW;
    _ctrls pushBack _line;
};
uiNamespace setVariable [QGVAR(subtitleCtrls), _ctrls];

// a small gap between the lines
private _plateH = 0.95 * _lineH;
private _arrowW = _plateH * _gridW / _gridH; // square on the screen

{
    _x params ["_plateCtrl", "_textCtrl", "_arrowCtrl"];
    private _isVisible = _forEachIndex < count _shown;
    {_x ctrlShow _isVisible} forEach _x;
    if (!_isVisible) then {continue};

    (_shown select _forEachIndex) params ["_text", "_isKnown", "_direction"];
    private _color = [GVAR(colorUnknown), GVAR(colorBase)] select _isKnown;
    private _y = _bottom - (_forEachIndex + 1) * _lineH;
    private _hasArrow = _direction >= 0;
    _plateCtrl ctrlShow _hasArrow;
    _arrowCtrl ctrlShow _hasArrow;

    _plateCtrl ctrlSetPosition [_posX, _y, _arrowW, _plateH];
    _plateCtrl ctrlCommit 0;

    _arrowCtrl ctrlSetPosition [_posX, _y, _arrowW, _plateH];
    _arrowCtrl ctrlSetTextColor _color;
    _arrowCtrl ctrlCommit 0;
    // after the commit: turned at the size the control has now, a new one still has another and the arrow gets distorted
    _arrowCtrl ctrlSetAngle [_direction * SUBTITLE_STEP, 0.5, 0.5];

    _textCtrl ctrlSetText _text;
    _textCtrl ctrlSetFontHeight _gridH;
    _textCtrl ctrlSetTextColor _color;
    // the width already has the engine's margin left and right
    _textCtrl ctrlSetPosition [_posX + ([0, _arrowW] select _hasArrow), _y, ctrlTextWidth _textCtrl, _plateH];
    _textCtrl ctrlCommit 0;
} forEach _ctrls;

count _lines
