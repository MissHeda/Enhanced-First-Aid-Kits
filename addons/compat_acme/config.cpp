#include "script_component.hpp"

// Loads only when ACM Extended is there: an addon whose required addons are missing is skipped,
// quietly. ACM Extended brings ACM with it, so the ACM compat is loaded as well - and this one after
// it, so what is set here is what counts.
//
// For ACM Extended 1.3 and later. 1.3 renamed every item class from ACM_ to ACME_ and reads, takes
// and draws supplies itself through ACME_fnc_itemCount, itemTake, itemList and oxygenTankCarried,
// which ask EFAK's public API (efak_medical_fnc_countItem, takeItem, listItems, drawCharge). So this
// compat mostly stands aside:
// - the kit contents, in ACME_ classes (CfgEFAKKits.hpp);
// - the ACM compat's interactions, written for plain ACM's ACM_ classes, are set back to ACM
//   Extended's own below. Its function overrides already step aside for ACM Extended at runtime
//   (efak_compat_acm_useCopies);
// - the gas mask filter, which ACM Extended still looks for in the unit's own inventory only.
// Kits and loadouts saved with the old ACM_ classes are carried over by efak_core_fnc_migrateClass.

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "efak_compat_acm",
            "efak_medical",
            "ACM_core",
            "ACM_Extended"
        };
        skipWhenMissingDependencies = 1;
        author = "Miss Heda";
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgEFAKKits.hpp"

// Filled syringes keep the drawn dose as their rounds and are meant to be used, not stored (see the
// ACM compat). ACM Extended's are ACME_Syringe_*.
class EFAK_Excluded {
    class ACME {
        magazinePrefixes[] = {"ACME_Syringe_"};
    };
};

// A sealed IV start kit (14, 16, 18 and 20G) packed in a kit counts as what it holds, and taking one of
// those opens it inside the kit, the rest staying there (efak_medical_fnc_packContents). ACM Extended
// itself only looks for sealed ones loose in uniform, vest and backpack (ACME_fnc_ivStartKitStock).
class EFAK_Packs {
    class ACME {
        prefixes[] = {"ACME_IVStartKit_"};
        contents = "ACME_ivStartKitContents";
    };
};

// ACM Extended 1.3 renamed every ACM_ class to ACME_. Kits and ACE Arsenal loadouts saved before then
// get the new classes where an ACME_ one stands for an ACM_ one that is gone (efak_core_fnc_migrateClass).
class EFAK_Renamed {
    class ACME {
        // Renamed to another name than ACME_ + the old one.
        classes[] = {
            {"ACM_Vial_HTS3", "ACME_HTSBag"},
            {"ACM_Mannitol_100", "ACME_MannitolVial"},
            {"ACM_CaCl2_10", "ACME_Vial_CalciumChloride"},
            // ACM Extended registers this with ACE (ACM_airway), but the class is gone, so ACE turns it down ("Item doesn't exist").
            {"ACM_GuedelTube", "ACME_OPA"}
        };
        prefixes[] = {{"ACM_", "ACME_"}};
    };
};

// ACM Extended 1.3.2's own conditions and statements, which already ask EFAK. The ACM compat changes
// these for plain ACM, with ACM_ classes that ACM Extended no longer has.
class ACE_Medical_Treatment_Actions {
    class OpenTransfusionMenu;
    class UseSyringe_10: OpenTransfusionMenu {
        condition = "([_medic, 'ACME_Syringe_10'] call ACME_fnc_itemCount) > 0";
    };
    class UseSyringe_5: UseSyringe_10 {
        condition = "([_medic, 'ACME_Syringe_5'] call ACME_fnc_itemCount) > 0";
    };
    class UseSyringe_3: UseSyringe_10 {
        condition = "([_medic, 'ACME_Syringe_3'] call ACME_fnc_itemCount) > 0";
    };
    class UseSyringe_1: UseSyringe_10 {
        condition = "([_medic, 'ACME_Syringe_1'] call ACME_fnc_itemCount) > 0";
    };

    // Either tank, M9 or D, loose or packed in a kit (ACME_fnc_oxygenTankCarried).
    class UseBVM_Oxygen;
    class UseBVM_PortableOxygen: UseBVM_Oxygen {
        condition = "[_medic, _patient] call ACM_breathing_fnc_canUseBVM && {[_medic, _patient, 'portable'] call ACME_fnc_bvmOxygenSourceAllowed}";
    };
};

class CfgVehicles {
    class LandVehicle;
    class Car: LandVehicle {
        class ACE_Actions {
            class ACE_MainActions {
                // ACM Extended takes the empty tank out of a kit itself (ACME_fnc_itemTake); the full one
                // comes back loose.
                class ACM_Action_Refill_PortableOxygenTank_425 {
                    condition = "[_player, _target] call ACM_breathing_fnc_canRefillOxygenTank";
                    statement = "[_player] call ACM_breathing_fnc_refillOxygenTank";
                };
            };
        };
    };

    class Man;
    class CAManBase: Man {
        class ACE_Actions {
            class ACM_Action_GasMask_Other {
                class ACM_Action_PutOnGasMask_Other;
                class ACM_Action_ReplaceGasMaskFilter_Other: ACM_Action_PutOnGasMask_Other {
                    condition = "([_target] call ACM_cbrn_fnc_isWearingGasMask && {([_target] call ACM_cbrn_fnc_hasFilter || [_player] call ACM_cbrn_fnc_hasFilter || {([_player, 'ACME_GasMaskFilter'] call efak_medical_fnc_countItem) > 0} || {([_target, 'ACME_GasMaskFilter'] call efak_medical_fnc_countItem) > 0})})";
                    statement = "if (([_player, 'ACME_GasMaskFilter'] call efak_medical_fnc_unpackForUse) isEqualTo '') then {[_target, 'ACME_GasMaskFilter'] call efak_medical_fnc_unpackForUse}; [_player] call ACM_cbrn_fnc_replaceFilter";
                };
            };
        };

        class ACE_SelfActions {
            class ACM_Equipment {
                class ACM_AED_Interactions {
                    condition = "([_player, 'ACME_AED'] call ACME_fnc_itemCount) > 0";
                };
            };

            class ACE_Equipment {
                class ACM_Action_GasMask {
                    class ACM_Action_PutOnGasMask;
                    class ACM_Action_ReplaceGasMaskFilter: ACM_Action_PutOnGasMask {
                        condition = "(([_player] call ACM_cbrn_fnc_canReplaceFilter) || {([_player, 'ACME_GasMaskFilter'] call efak_medical_fnc_countItem) > 0 && {(_player call ACM_cbrn_fnc_isWearingGasMask) || {[_player] call ACM_cbrn_fnc_hasGasMask}}})";
                        statement = "[_player, 'ACME_GasMaskFilter'] call efak_medical_fnc_unpackForUse; [_player] call ACM_cbrn_fnc_replaceFilter";
                    };
                };
            };
        };
    };
};
