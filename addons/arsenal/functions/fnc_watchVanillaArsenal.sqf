#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * A vanilla arsenal opened (BIS's "arsenalOpened", which Antistasi's arsenal raises as well): its saved loadouts
 * are carried over now (fnc_migrateVanillaLoadouts), and again each time its Save / Load dialog comes up (IDC 35919,
 * shown by its fade), while the display is open. Antistasi's arsenal takes over the dialog's buttons, so the dialog is
 * watched rather than its buttons hooked.
 *
 * Arguments:
 * 0: The arsenal's display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call efak_arsenal_fnc_watchVanillaArsenal;
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

call FUNC(migrateVanillaLoadouts);

if (isNull _display) exitWith {};

[{
    params ["_args", "_handle"];
    _args params ["_display", "_shown"];

    if (isNull _display) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
    };

    private _template = _display displayCtrl 35919;
    private _now = !isNull _template && {ctrlFade _template == 0};

    if (_now && {!_shown}) then {
        call FUNC(migrateVanillaLoadouts);
    };

    _args set [1, _now];
}, 0, [_display, false]] call CBA_fnc_addPerFrameHandler;
