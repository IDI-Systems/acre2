#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Opens the dialog with the settings of a station or connector box for Zeus.
 *
 * Arguments:
 * 0: Station or connector box <OBJECT>
 *
 * Return Value:
 * Dialog opened <BOOL>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_openEdit
 *
 * Public: No
 */

params ["_object"];

if (isNull _object || {!createDialog QGVAR(edit)}) exitWith {false};

private _display = uiNamespace getVariable [QGVAR(editDisplay), displayNull];
private _lines = [_object] call FUNC(getEditLines);
private _top = 0.5 - (count _lines * EDIT_ROW + 0.11) / 2;
private _bottom = _top + 0.065 + count _lines * EDIT_ROW;

{
    _x params ["_idc", "_position"];

    private _control = _display displayCtrl _idc;
    _control ctrlSetPosition _position;
    _control ctrlCommit 0;
} forEach [
    [IDC_EDIT_TITLE, [EDIT_X, _top, EDIT_W, 0.045]],
    [IDC_EDIT_BACKGROUND, [EDIT_X, _top + 0.05, EDIT_W, count _lines * EDIT_ROW + 0.01]],
    [1, [EDIT_X + EDIT_W - 0.12, _bottom, 0.12, 0.045]], // OK
    [2, [EDIT_X, _bottom, 0.12, 0.045]] // Cancel
];
(_display displayCtrl IDC_EDIT_TITLE) ctrlSetText getText (configOf _object >> "displayName");

private _controls = [];
{
    _x params ["", "_name", "_choices", "_value"];
    private _y = _top + 0.06 + EDIT_ROW * _forEachIndex;

    private _label = _display ctrlCreate ["RscText", -1];
    _label ctrlSetPosition [EDIT_X + 0.01, _y, 0.27, EDIT_ROW - 0.01];
    _label ctrlSetText _name;
    _label ctrlCommit 0;

    private _control = _display ctrlCreate [["RscCombo", "RscEdit"] select (_choices isEqualTo []), -1];
    _control ctrlSetPosition [EDIT_X + 0.29, _y, EDIT_W - 0.3, EDIT_ROW - 0.01];
    _control ctrlCommit 0;
    if (_choices isEqualTo []) then {
        _control ctrlSetText format ["%1", _value];
    } else {
        {
            _control lbAdd (_x select 1);
        } forEach _choices;
        _control lbSetCurSel (_choices findIf {(_x select 0) isEqualTo _value});
    };
    _controls pushBack _control;
} forEach _lines;

_display setVariable [QGVAR(editData), [_object, _lines, _controls]];
_display displayAddEventHandler ["Unload", {
    params ["_display", "_exitCode"];

    if (_exitCode != 1) exitWith {}; // Not closed with OK

    (_display getVariable QGVAR(editData)) params ["_object", "_lines", "_controls"];
    private _changes = [];
    {
        _x params ["_variable", "", "_choices", "_before"];
        private _control = _controls select _forEachIndex;

        private _value = if (_choices isEqualTo []) then {
            [ctrlText _control, parseNumber ctrlText _control] select (_before isEqualType 0)
        } else {
            (_choices param [lbCurSel _control, [_before]]) select 0
        };
        if (_value isNotEqualTo _before) then {
            _changes pushBack [_variable, _value];
        };
    } forEach _lines;

    if (_changes isNotEqualTo []) then {
        [QGVAR(applySettings), [_object, _changes]] call CBA_fnc_serverEvent;
    };
}];

true
