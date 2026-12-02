#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * The class an item has today, when the mod it comes from renamed it: a kit or a loadout saved
 * before the rename still names the old class. A compat addon lists the renames in EFAK_Renamed,
 * e.g. ACM Extended 1.3, which renamed every ACM_ class to ACME_:
 *
 *     class EFAK_Renamed {
 *         class ACME {prefixes[] = {{"ACM_", "ACME_"}};};
 *     };
 *
 * A class is only renamed when it no longer exists and the new one does, so a class the old name
 * still stands for (plain ACM, or ACM's own ACM_ classes ACM Extended kept) stays as it is.
 *
 * Arguments:
 * 0: Class <STRING>
 *
 * Return Value:
 * The class it is now, or the class as given <STRING>
 *
 * Example:
 * ["ACM_PressureBandage"] call efak_core_fnc_migrateClass; // "ACME_PressureBandage" with ACM Extended 1.3
 *
 * Public: Yes
 */

params [["_class", "", [""]]];

if (isNil QGVAR(renamedPrefixes)) then {
    GVAR(renamedPrefixes) = [];
    {
        {
            if (_x isEqualTypeArray ["", ""] && {(_x select 0) isNotEqualTo ""}) then {
                GVAR(renamedPrefixes) pushBack [toLowerANSI (_x select 0), _x select 1];
            };
        } forEach (getArray (_x >> "prefixes"));
    } forEach ("true" configClasses (configFile >> "EFAK_Renamed"));
    GVAR(renamedCache) = createHashMap;
};

if (GVAR(renamedPrefixes) isEqualTo [] || {_class isEqualTo ""}) exitWith {_class};

private _key = toLowerANSI _class;
private _cached = GVAR(renamedCache) get _key;
if (!isNil "_cached") exitWith {[_class, _cached] select (_cached isNotEqualTo "")};

private _exists = {
    params ["_name"];
    isClass (configFile >> "CfgWeapons" >> _name)
    || {isClass (configFile >> "CfgMagazines" >> _name)}
    || {isClass (configFile >> "CfgGlasses" >> _name)}
    || {isClass (configFile >> "CfgVehicles" >> _name)}
};

// "" in the cache: nothing to rename.
private _result = "";

if !([_class] call _exists) then {
    {
        _x params ["_from", "_to"];
        if (_key find _from == 0) exitWith {
            private _renamed = _to + (_class select [count _from]);
            if ([_renamed] call _exists) then {
                _result = _renamed;
            };
        };
    } forEach GVAR(renamedPrefixes);
};

GVAR(renamedCache) set [_key, _result];

[_class, _result] select (_result isNotEqualTo "")
