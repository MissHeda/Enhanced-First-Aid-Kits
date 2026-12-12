#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * The loadouts saved in the vanilla arsenal (BIS_fnc_saveInventory, profile variable bis_fnc_saveInventory_data -
 * Antistasi's arsenal uses the same) name each carried kit by its instance class (efak_IFAK_7): the vanilla arsenal
 * cannot hand those out and Antistasi's stock does not hold them, so such a loadout loaded without its kits
 * ("These items were not in the Arsenal", ItsNotHardItsEZ, Discord 2026-12-12). Every kit instance in the uniform,
 * vest and backpack of a saved loadout is set to its kit's own class; it is filled like any new kit when it is
 * loaded. The vanilla save never kept what a kit held, so nothing is lost. Only changed loadouts are written.
 *
 * Runs when an arsenal opens and whenever its Save / Load dialog comes up (fnc_watchVanillaArsenal), so a loadout
 * saved a moment ago loads with its kits too.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Number of loadouts changed <NUMBER>
 *
 * Example:
 * call efak_arsenal_fnc_migrateVanillaLoadouts;
 *
 * Public: No
 */

private _saved = profileNamespace getVariable ["bis_fnc_saveInventory_data", []];

if !(_saved isEqualType []) exitWith {0};

private _fnc_base = {
    if !(_this isEqualType "") exitWith {""};

    private _config = configFile >> "CfgWeapons" >> _this;

    if (isClass _config && {getNumber (_config >> "EFAK_prototype") == 0} && {isNumber (_config >> "EFAK_instanceId")}) then {
        getText (_config >> "ace_arsenal_uniqueBase")
    } else {""};
};

private _changed = 0;

// [name, data, name, data, ...]; data select 0, 1, 2: [container class, [classes]].
for "_i" from 1 to (count _saved) - 1 step 2 do {
    private _data = _saved select _i;
    private _touched = false;

    if (_data isEqualType []) then {
        {
            private _container = _data param [_x, []];

            if (_container isEqualType [] && {(_container param [1, 0]) isEqualType []}) then {
                private _items = _container select 1;

                {
                    private _base = _x call _fnc_base;

                    if (_base isNotEqualTo "") then {
                        _items set [_forEachIndex, _base];
                        _touched = true;
                    };
                } forEach _items;
            };
        } forEach [0, 1, 2];
    };

    if (_touched) then {
        _changed = _changed + 1;
    };
};

if (_changed > 0) then {
    profileNamespace setVariable ["bis_fnc_saveInventory_data", _saved];
    saveProfileNamespace;
    INFO_1("%1 loadouts saved in the vanilla arsenal now name their kits by type.",_changed);
};

_changed
