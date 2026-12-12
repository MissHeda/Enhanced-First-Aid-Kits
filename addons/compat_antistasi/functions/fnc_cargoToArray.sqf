#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * jn_fnc_arsenal_cargoToArray (config.cpp): JNA's own, with the kits counted as their kit's class
 * (fnc_toPrototypes). A kit the soldier carries then counts for a loadout that names the kit, and goes back into the
 * stock as a plain kit when he loads another.
 *
 * Arguments:
 * As jn_fnc_arsenal_cargoToArray
 *
 * Return Value:
 * As jn_fnc_arsenal_cargoToArray
 *
 * Public: No
 */

private _fnc_scriptName = "jn_fnc_arsenal_cargoToArray";

[_this call (["cargoToArray", JNA_FILE_CARGOTOARRAY] call FUNC(original))] call FUNC(toPrototypes)
