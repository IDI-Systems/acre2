#include "script_component.hpp"

if (!hasInterface) exitWith {};

["ace_arsenal_displayOpened", {
    params ["_display"];
    EGVAR(sys_core,arsenalOpen) = true;
    [_display] call EFUNC(sys_core,addDisplayPassthroughKeys);
}] call CBA_fnc_addEventHandler;

["ace_arsenal_displayClosed", {
    EGVAR(sys_core,arsenalOpen) = false;
}] call CBA_fnc_addEventHandler;

["ace_arsenal_rightPanelFilled", {
    #define IDC_buttonUniform 2010
    #define IDC_buttonVest 2012
    #define IDC_buttonBackpack 2014
    #define IDC_buttonMisc 38
    #define IDC_rightTabContentListnBox 15

    params ["_display", "_leftPanelIDC", "_rightPanelIDC"];

    if (_leftPanelIDC in [IDC_buttonUniform, IDC_buttonVest, IDC_buttonBackpack] && {_rightPanelIDC == IDC_buttonMisc}) then {
        private _rightPanel = _display displayCtrl IDC_rightTabContentListnBox;
        (lnbSize _rightPanel) params ["_rows"];

        for "_r" from 0 to (_rows - 1) do {
            private _data = _rightPanel lnbData [_r, 0];
            if (_data call EFUNC(api,isRadio)) then {
                _rightPanel lnbSetText [[_r, 1], _data call EFUNC(sys_core,getDescriptiveName)];
            };
        };
    };
}] call CBA_fnc_addEventHandler;

["ace_respawn_saveGear", {
    params ["_unit"];

    private _filteredLoadout = [_unit] call EFUNC(api,filterUnitLoadout);
    _unit setVariable ["ace_respawn_unitGear", _filteredLoadout];
    TRACE_1("applied loadout filter on ace_respawn_saveGear",_filteredLoadout);
}] call CBA_fnc_addEventHandler;

// ACE blocks input with its own dialog while unconscious, which does not pass through CBA keybinds
["ace_unconscious", {
    params ["_unit", "_unconscious"];
    if (!_unconscious || {!(_unit in [player, acre_player])}) exitWith {};

    // Dialog is recreated after using Zeus, pause menu etc., so keep checking for a new one
    [{
        params ["_unit", "_pfhID"];

        if (!alive _unit || {!(_unit getVariable ["ACE_isUnconscious", false])}) exitWith {
            [_pfhID] call CBA_fnc_removePerFrameHandler;
        };

        private _display = uiNamespace getVariable ["ace_common_dlgDisableMouse", displayNull];
        if (isNull _display || {_display getVariable [QGVAR(passthroughKeysAdded), false]}) exitWith {};

        _display setVariable [QGVAR(passthroughKeysAdded), true];
        [_display, false] call EFUNC(sys_core,addDisplayPassthroughKeys);
    }, 0.25, _unit] call CBA_fnc_addPerFrameHandler;
}] call CBA_fnc_addEventHandler;

// Notification displays
[IDD_SPEC_DISPLAY] call EFUNC(api,addNotificationDisplay);
[IDD_ace_arsenal] call EFUNC(api,addNotificationDisplay);

// ACE Arsenal Right Panel Tab
if ("ace_arsenal" call CBA_fnc_isModLoaded) then {
    private _radios = "(getNumber(_x >> 'acre_isRadio')) == 1" configClasses (configFile >> "CfgWeapons") apply {configName _x};
    private _gsaItems = getArray(configFile >> "CfgPatches" >> "acre_sys_gsa" >> "weapons");

    GVAR(arsenalButton) = [
        _radios + _gsaItems,
        LLSTRING(radios),
        "a3\modules_f_curator\data\portraitradio_ca.paa"
    ] call ace_arsenal_fnc_addRightPanelButton;
};
