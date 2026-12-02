#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * Carries the loadouts saved in ACE Arsenal over a mod's class rename (EFAK_Renamed, e.g. ACM
 * Extended 1.3's ACM_ -> ACME_): the old classes would be gone from every one of them, loose items
 * and kit contents alike. Only the loadouts themselves are touched, never their names. The profile
 * keeps the loadouts as they were under efak_arsenal_loadoutsBeforeRename, once, the first time
 * anything is renamed.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Number of loadouts changed <NUMBER>
 *
 * Example:
 * call efak_arsenal_fnc_migrateSavedLoadouts;
 *
 * Public: No
 */

private _saved = profileNamespace getVariable ["ace_arsenal_saved_loadouts", []];

if !(_saved isEqualType []) exitWith {0};

private _changed = 0;

private _migrated = _saved apply {
    if !(_x isEqualType [] && {count _x >= 2}) then {_x} else {
        ([_x select 1] call EFUNC(core,migrateData)) params ["_loadout", "_renamed"];

        if (_renamed > 0) then {
            _changed = _changed + 1;
            private _entry = +_x;
            _entry set [1, _loadout];
            _entry
        } else {_x};
    };
};

if (_changed > 0) then {
    if (isNil {profileNamespace getVariable QGVAR(loadoutsBeforeRename)}) then {
        profileNamespace setVariable [QGVAR(loadoutsBeforeRename), _saved];
    };
    profileNamespace setVariable ["ace_arsenal_saved_loadouts", _migrated];
    saveProfileNamespace;
    INFO_1("%1 saved ACE Arsenal loadouts carried over to renamed classes.",_changed);
};

_changed
