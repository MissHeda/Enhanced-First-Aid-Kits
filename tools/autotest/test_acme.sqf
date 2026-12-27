// EFAK 1.4.7 + ACM Extended 1.5.0 - automatic in-game test. Paste into the debug console, Local Exec, in SP.
// Changes the player's inventory and adds then removes one test loadout in ACE Arsenal.
// Result: hint, RPT ("EFAK-TEST") and clipboard.
0 spawn {
    private _log = [];
    private _ok = 0; private _fail = 0;
    private _check = {
        params ["_name", "_pass", ["_info", ""]];
        if (_pass) then {_ok = _ok + 1} else {_fail = _fail + 1};
        private _line = format ["%1 %2 %3", ["FAIL", "ok  "] select _pass, _name, _info];
        _log pushBack _line; diag_log ("EFAK-TEST " + _line);
    };
    private _clear = {
        {player removeMagazines _x} forEach ["ACME_OxygenTank_255", "ACME_OxygenTank_425", "ACME_OxygenTank_255_Empty", "ACME_OxygenTank_425_Empty"];
        removeBackpack player; player addBackpack "B_Carryall_mcamo";
    };
    private _patient = (group player) createUnit ["B_Soldier_F", player getPos [2, getDir player], [], 0, "NONE"];
    sleep 1;

    // Config and renames
    ["BVM condition is ACME's", "'portable'" in getText (configFile >> "ace_medical_treatment_actions" >> "UseBVM_PortableOxygen" >> "condition")] call _check;
    ["Syringe condition is ACME's", "ACME_Syringe_10" in getText (configFile >> "ace_medical_treatment_actions" >> "UseSyringe_10" >> "condition")] call _check;
    if (isNil "efak_core_fnc_migrateClass") then {["renames (efak_core_fnc_migrateClass)", false, "missing"] call _check} else {
    {
        _x params ["_in", "_want"];
        private _got = [_in] call efak_core_fnc_migrateClass;
        [format ["rename %1", _in], _got isEqualTo _want, _got] call _check;
    } forEach [["ACM_PressureBandage", "ACME_PressureBandage"], ["ACM_Mannitol_100", "ACME_MannitolVial"], ["acm_vial_hts3", "ACME_HTSBag"], ["ACE_fieldDressing", "ACE_fieldDressing"], ["ACM_MedicalSupplyCrate_Basic", "ACM_MedicalSupplyCrate_Basic"], ["", ""], ["Quatsch", "Quatsch"]];
    // Every ACM_ class plain ACM's kits held, and the Guedel tube ACM Extended maps itself, lands on a class that exists.
    private _lost = (["ACM_ACCUVAC", "ACM_AED", "ACM_AmmoniaInhalant", "ACM_BVM", "ACM_ChestSeal", "ACM_ChestTubeKit", "ACM_CricKit", "ACM_ElasticWrap", "ACM_EmergencyTraumaDressing", "ACM_FieldBloodTransfusionKit_250", "ACM_FieldBloodTransfusionKit_500", "ACM_IGel", "ACM_IO_EZ", "ACM_IO_FAST", "ACM_IV_14g", "ACM_IV_16g", "ACM_IV_18g", "ACM_Inhaler_Penthrox", "ACM_Lozenge_Fentanyl", "ACM_NCDKit", "ACM_NPA", "ACM_OPA", "ACM_OxygenTank_425", "ACM_Paracetamol", "ACM_PocketBVM", "ACM_PressureBandage", "ACM_PressureCuff", "ACM_PulseOximeter", "ACM_SAMSplint", "ACM_Spray_Naloxone", "ACM_Stethoscope", "ACM_SuctionBag", "ACM_Syringe_1", "ACM_Syringe_10", "ACM_Syringe_3", "ACM_Syringe_5", "ACM_ThoracostomyKit", "ACM_Vial_Adenosine", "ACM_Vial_Amiodarone", "ACM_Vial_Atropine", "ACM_Vial_CalciumGluconate", "ACM_Vial_Ceftriaxone", "ACM_Vial_Epinephrine", "ACM_Vial_Fentanyl", "ACM_Vial_Ketamine", "ACM_Vial_Lidocaine", "ACM_Vial_Morphine", "ACM_Vial_Norepinephrine", "ACM_Vial_Ondansetron", "ACM_Vial_TXA", "ACM_GuedelTube"]) select {isNull (([_x] call efak_core_fnc_migrateClass) call CBA_fnc_getItemConfig)};
    ["old ACM kit items survive the rename", _lost isEqualTo [], str _lost] call _check;
    private _parsed = ["ACM_PressureBandage 5 ACM_Vial_HTS3 1 Quatsch 3"] call efak_core_fnc_parseContents;
    ["old kit contents", _parsed isEqualTo [["ACME_PressureBandage", 5], ["ACME_HTSBag", 1]], str _parsed] call _check;

    };

    // Loose tanks: M9, then D (the bug report)
    {
        _x params ["_tank", "_full"];
        call _clear;
        player addItemToBackpack "ACME_NRBMask"; player addItemToBackpack "ACME_PocketBVM";
        player addMagazine [_tank, _full];
        [format ["NRB source, loose %1", _tank], ([player, _patient] call ACME_fnc_nrbOxygenSource) isEqualTo player] call _check;
        [format ["BVM portable, loose %1", _tank], [player, _patient, "portable"] call ACME_fnc_bvmOxygenSourceAllowed] call _check;
        private _drew = [player] call ACM_breathing_fnc_useOxygenTankReserve;
        private _left = (magazinesAmmo player select {(_x select 0) == _tank}) apply {_x select 1};
        [format ["draw, loose %1", _tank], _drew && {_left isEqualTo [_full - 1]}, str _left] call _check;
    } forEach [["ACME_OxygenTank_255", 170], ["ACME_OxygenTank_425", 283]];

    // Tank only in a kit
    call _clear;
    player addItemToBackpack "efak_MFAKPlus";
    private _t = time + 20;
    waitUntil {sleep 0.5; time > _t || {(([player] call efak_core_fnc_getCarriedKits) findIf {count ([_x] call efak_core_fnc_getContents) > 0}) >= 0}};
    private _kit = ([player] call efak_core_fnc_getCarriedKits) param [0, ""];
    ["MFAK+ is a filled kit", _kit isNotEqualTo "" && {count ([_kit] call efak_core_fnc_getContents) > 0}, _kit] call _check;
    ["tank in kit counted", ([player, "ACME_OxygenTank_425"] call ACME_fnc_itemCount) > 0] call _check;
    ["NRB source, tank in kit", ([player, _patient] call ACME_fnc_nrbOxygenSource) isEqualTo player] call _check;
    ["BVM portable, tank in kit", [player, _patient, "portable"] call ACME_fnc_bvmOxygenSourceAllowed] call _check;
    ["draw from kit", [player] call ACM_breathing_fnc_useOxygenTankReserve] call _check;
    ["tank stays in kit", ((magazinesAmmo player) findIf {"OxygenTank" in (_x select 0)}) < 0 && {([player, "ACME_OxygenTank_425"] call ACME_fnc_itemCount) > 0}] call _check;
    ["syringe in kit counted", ([player, "ACME_Syringe_10"] call ACME_fnc_itemCount) > 0] call _check;
    ["AED in kit counted", ([player, "ACME_AED"] call ACME_fnc_itemCount) > 0] call _check;

    // ACME 1.5.0, stock medical filters. Leave a tourniquet in the kit so it never empties.
    private _batteries = call ACME_fnc_ventBatteryItems;
    private _litters = ["ACME_SKED_Item", "ACME_TestZone_Talon"];
    private _small = ["ACME_DragStraps", "ACME_GasMaskFilter"];
    {
        private _type = _x;
        private _expected = _small + _batteries;
        if (_type != "efak_IFAK") then {_expected append _litters};
        private _missing = _expected select {!(([_type, _x] call efak_core_fnc_isItemAllowed) select 0)};
        ["ACME equipment and battery charges accepted by " + _type, _missing isEqualTo [], str count _missing] call _check;
    } forEach ["efak_IFAK", "efak_AFAK", "efak_MFAK", "efak_MFAKPlus"];
    ["NarcBox still rejects batteries", !((["efak_NarcBox", "ACME_VentBattery_37"] call efak_core_fnc_isItemAllowed) select 0)] call _check;
    ["medical filter still rejects maps", !(([_kit, "ItemMap"] call efak_core_fnc_isItemAllowed) select 0)] call _check;
    [_kit, [["ACE_tourniquet", 1]]] call efak_core_fnc_setContents;
    ["Talon still subject to capacity", !(([_kit, "ACME_TestZone_Talon", 10] call efak_core_fnc_canPackItem) select 0)] call _check;
    private _gear = _litters + _small + ["ACME_BloodWarmer", "ACME_Ventilator", "ACME_TempusPro_Item", "ACME_HPMK"];
    {
        player removeItems _x;
        player addItemToBackpack _x;
        private _packed = [player, _kit, _x] call efak_core_fnc_packItem;
        ["pack " + _x, _packed == 1 && {!(_x in items player)}] call _check;
        player removeItems _x;
    } forEach (_gear + ["ACME_VentBattery_37"]);

    private _tree = [_kit] call efak_core_fnc_getContentsTree;
    [_kit, _tree] call efak_core_fnc_restoreContents;
    sleep 1;
    private _listed = [player, 0] call ACME_fnc_itemList;
    {
        ["lay out from kit " + _x, [player, _x] call acme_sked_fnc_canLayOutItem] call _check;
    } forEach _litters;
    {
        ["restored and listed " + _x, _x in _listed && {([player, _x, false] call ACME_fnc_itemCount) == 1}] call _check;
        ["take once " + _x, [player, _x] call ACME_fnc_itemTake && {!([player, _x] call ACME_fnc_itemTake)}] call _check;
    } forEach _gear;
    private _battery = [player, _patient, _batteries] call ACME_fnc_treatmentSupplyTake;
    ["restored battery retains 37% charge", ([_battery param [1, ""]] call ACME_fnc_ventBatteryCharge) == 37, str _battery] call _check;
    if (_battery isNotEqualTo []) then {[_battery, false] call ACME_fnc_treatmentSupplyRefund};
    ["battery debited once", ([player, _patient, _batteries] call ACME_fnc_treatmentSupplyTake) isEqualTo []] call _check;

    // Sealed IV start kits packed in a kit (EFAK 1.4.4, EFAK_Packs): count as what they hold, opened in the kit
    private _pack = "ACME_IVStartKit_16g";
    private _packHolds = getArray (configFile >> "CfgWeapons" >> _pack >> "ACME_ivStartKitContents");
    ["IV start kit has contents", "ACME_IV_16g" in _packHolds, str _packHolds] call _check;
    {player removeItems _x} forEach (["ACME_IV_16g", _pack] + _packHolds);
    [_kit, [[_pack, 2]]] call efak_core_fnc_setContents;
    sleep 1;
    private _ofKit = {([_kit] call efak_core_fnc_getContents) select {(_x select 0) == (_this select 0)} apply {_x select 1}};
    private _per = {_x == "ACME_IV_16g"} count _packHolds;
    ["packed IV kit: catheters counted", ([player, "ACME_IV_16g"] call ACME_fnc_itemCount) == 2 * _per, str ([player, "ACME_IV_16g"] call ACME_fnc_itemCount)] call _check;
    ["packed IV kit: listed", "ACME_IV_16g" in ([player, 0] call ACME_fnc_itemList)] call _check;
    ["packed IV kit: ACE hasItem", [player, player, ["ACME_IV_16g"]] call ace_medical_treatment_fnc_hasItem] call _check;
    ["packed IV kit: take", [player, "ACME_IV_16g"] call ACME_fnc_itemTake] call _check;
    sleep 1;
    ["packed IV kit: one pack opened", ([_pack] call _ofKit) isEqualTo [1], str ([_kit] call efak_core_fnc_getContents)] call _check;
    private _rest = _packHolds - ["ACME_IV_16g"];
    ["packed IV kit: rest stays in kit", (_rest arrayIntersect _rest) findIf {private _c = _x; ([_c] call _ofKit) isNotEqualTo [{_x == _c} count _rest]} < 0, str ([_kit] call efak_core_fnc_getContents)] call _check;
    ["packed IV kit: nothing loose", !("ACME_IV_16g" in items player) && {!(_pack in items player)}] call _check;
    ["packed IV kit: one catheter less", ([player, "ACME_IV_16g"] call ACME_fnc_itemCount) == 2 * _per - 1] call _check;
    // The opened pack's catheters go first, the second pack stays sealed until they are used up.
    if (_per > 1) then {
        [player, "ACME_IV_16g"] call ACME_fnc_itemTake;
        sleep 1;
        ["packed IV kit: opened pack used first", ([_pack] call _ofKit) isEqualTo [1], str ([_kit] call efak_core_fnc_getContents)] call _check;
    };
    private _takes = 1 + ([0, 1] select (_per > 1));
    while {_takes < 2 * _per && {[player, "ACME_IV_16g"] call ACME_fnc_itemTake}} do {_takes = _takes + 1; sleep 0.5};
    sleep 1;
    ["packed IV kit: every catheter taken", _takes == 2 * _per, str _takes] call _check;
    ["packed IV kit: both packs opened", ([_pack] call _ofKit) isEqualTo [] && {([player, "ACME_IV_16g"] call ACME_fnc_itemCount) == 0}, str ([_kit] call efak_core_fnc_getContents)] call _check;
    ["packed IV kit: no more to take", !([player, "ACME_IV_16g"] call ACME_fnc_itemTake)] call _check;

    // The IV minigame's own path (bug video): a 14G kit in an MFAK+, tray counts, inserting takes through
    // ACME_fnc_treatmentSupplyTake with worn supplies only.
    {player removeItems _x} forEach ["ACME_IVStartKit_14g", "ACME_IV_14g", "ACME_NARBOA", "ACME_AlcoholPrepPad"];
    [_kit, [["ACME_IVStartKit_14g", 1]]] call efak_core_fnc_setContents;
    sleep 1;
    ["IV minigame: 14G in tray", ([player, "ACME_IV_14g", false] call ACME_fnc_itemCount) > 0] call _check;
    ["IV minigame: band in tray", ([player, "ACME_NARBOA", false] call ACME_fnc_itemCount) > 0] call _check;
    private _receipt = [player, _patient, ["ACME_IV_14g"], false, true] call ACME_fnc_treatmentSupplyTake;
    ["IV minigame: insert takes a 14G", count _receipt == 4 && {(_receipt select 1) == "ACME_IV_14g"}, str _receipt] call _check;
    if (count _receipt == 4) then {[_receipt, false] call ACME_fnc_treatmentSupplyRefund};
    sleep 1;
    ["IV minigame: kit opened in the MFAK+", !("ACME_IVStartKit_14g" in (([_kit] call efak_core_fnc_getContents) apply {_x select 0})), str ([_kit] call efak_core_fnc_getContents)] call _check;

    if (isNil "efak_arsenal_fnc_migrateSavedLoadouts") then {["arsenal migration", false, "missing"] call _check} else {
    // ACE Arsenal loadout saved before the rename
    private _key = "ace_arsenal_saved_loadouts";
    private _old = getUnitLoadout player;
    (_old select 5) set [1, [["ACM_PressureBandage", 5], ["ACM_Vial_HTS3", 1]]];
    private _saved = profileNamespace getVariable [_key, []];
    _saved pushBack ["EFAK-TEST", _old];
    profileNamespace setVariable [_key, _saved];
    call efak_arsenal_fnc_migrateSavedLoadouts;
    private _entry = (profileNamespace getVariable [_key, []]) select {(_x select 0) == "EFAK-TEST"};
    private _items = if (_entry isEqualTo []) then {[]} else {(_entry select 0 select 1) select 5 select 1};
    ["arsenal loadout carried over", _items isEqualTo [["ACME_PressureBandage", 5], ["ACME_HTSBag", 1]], str _items] call _check;
    ["profile keeps a backup", !isNil {profileNamespace getVariable "efak_arsenal_loadoutsBeforeRename"}] call _check;
    profileNamespace setVariable [_key, (profileNamespace getVariable [_key, []]) select {(_x select 0) != "EFAK-TEST"}];
    saveProfileNamespace;

    };

    deleteVehicle _patient;
    private _text = format ["EFAK-TEST: %1 ok, %2 FAIL", _ok, _fail] + endl + (_log joinString endl);
    copyToClipboard _text;
    hint _text;
    diag_log ("EFAK-TEST " + format ["%1 ok, %2 FAIL", _ok, _fail]);
};
