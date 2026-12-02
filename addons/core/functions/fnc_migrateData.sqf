#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * Renames the item classes in a loadout or any other nested data saved before a mod renamed them
 * (efak_core_fnc_migrateClass): every string in the arrays and hashmap values, at any depth. Strings
 * that are no renamed class stay as they are. Hashmap keys are left alone.
 *
 * Arguments:
 * 0: Data <ANY>
 *
 * Return Value:
 * [data with the classes renamed (a copy where anything changed), number of strings renamed] <ARRAY>
 *
 * Example:
 * [getUnitLoadout player] call efak_core_fnc_migrateData;
 *
 * Public: Yes
 */

params ["_data"];

if (isNil "_data") exitWith {[nil, 0]};

private _renamed = 0;

private _walk = {
    params ["_value", "_depth"];

    // Loadouts are a few levels deep; this only guards against data that is not one.
    if (_depth > 32) exitWith {_value};

    switch (true) do {
        case (_value isEqualType ""): {
            private _new = [_value] call FUNC(migrateClass);
            if (_new isNotEqualTo _value) then {_renamed = _renamed + 1};
            _new
        };
        case (_value isEqualType []): {
            _value apply {[_x, _depth + 1] call _walk}
        };
        case (_value isEqualType createHashMap): {
            private _map = createHashMap;
            {_map set [_x, [_y, _depth + 1] call _walk]} forEach _value;
            _map
        };
        default {_value};
    };
};

private _result = [_data, 0] call _walk;

[[_data, _result] select (_renamed > 0), _renamed]
