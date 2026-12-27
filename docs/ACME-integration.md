# ACM Extended and EFAK kits

EFAK (Enhanced First Aid Kits) is an ACE3 mod: an IFAK, AFAK, MFAK or MFAK+ is a single inventory
item whose **contents are virtual** - a list of `[class, count]` pairs stored per kit instance and
replicated by the server. Nothing inside a kit is an inventory item until it is taken out.

ACE medical treatments use what is inside a kit because EFAK redefines
`ace_medical_treatment_fnc_hasItem` and `ace_medical_treatment_fnc_useItem` (plus the item counts of
the ACE medical menu).

ACM Extended's own windows and actions - chest seal, IV, syringe kit, laryngoscopy, suction,
thoracostomy, ventilator, transfusion, EMMA, vials, CPR with a BVM, AED, oxygen - read and take the
medic's supplies themselves. ACM Extended routes all of that through three functions of its own that
ask EFAK when it is loaded (ACM Extended `docs/inventory-api.md`):

| ACM Extended | asks EFAK |
|---|---|
| `ACME_fnc_itemCount [unit, class]` | `efak_medical_fnc_countItem` |
| `ACME_fnc_itemTake [unit, class]` | `efak_medical_fnc_takeItem` |
| `ACME_fnc_itemList [unit, mode]` | `efak_medical_fnc_listItems` |
| portable oxygen, M9 and D (`ACME_fnc_oxygenTankCarried`, `useOxygenTankReserve`) | `efak_medical_fnc_countItem`, `efak_medical_fnc_drawCharge` |

## Packing ACME 1.5.0 equipment

With the default medical filter, all four first aid kits accept drag straps, gas mask filters and
ventilator batteries at any charge. A battery saved at 37% stays at 37% when the kit is restored.
The AFAK, MFAK and MFAK+ also accept the folded SKED and Talon if there is room. They need 65
and 85 units of free capacity respectively. The stock IFAK holds 35.

These exceptions use the kits' default whitelists. A mission that supplies its own whitelist
replaces that default. To allow the same items, include `ACME_DragStraps`, `ACME_GasMaskFilter`,
`ACME_VentBattery` and `ACME_VentBattery_*`, plus `ACME_SKED_Item` and `ACME_TestZone_Talon` for litters.
Blacklists and packing limits still apply.

## Compatibility addon

With such an ACM Extended (1.3 and later), `efak_compat_acme`:

- sets the kits' default contents, in ACME_ classes;
- sets the interactions the ACM compat changes for plain ACM (syringes, BVM with portable oxygen,
  oxygen refill, AED) back to ACM Extended's own, and the ACM compat's function overrides run ACM
  Extended's own functions;
- keeps the gas mask filter kit-aware, which ACM Extended still looks for loose only.
- lets sealed IV start kits (`ACME_IVStartKit_14g/16g/18g/20g`) packed in a kit count as what they
  hold. ACM Extended looks for sealed ones loose in uniform, vest and backpack only
  (`ACME_fnc_ivStartKitStock`), so a packed one used to be invisible. They are registered in `EFAK_Packs`
  (prefix and the config array `ACME_ivStartKitContents`): `countItem`, `listItems` and ACE's item checks see
  their contents, and `takeItem` opens one inside the kit when nothing loose or unpacked is left - one item is
  taken, the rest stays in the kit (EFAK 1.4.4).

## ACM_ to ACME_ (ACM Extended 1.3)

ACM Extended 1.3 renamed every item class from `ACM_` to `ACME_`. Kits saved before then - in a
loadout, respawn gear, an Eden attribute or a server's default contents - get the new class wherever
the old one is gone and an `ACME_` one has its name (`efak_core_fnc_migrateClass`, registered in
`EFAK_Renamed` by `efak_compat_acme`). The loadouts saved in ACE Arsenal are carried over once at
mission start, loose items included; the profile keeps the old ones under
`efak_arsenal_loadoutsBeforeRename`. Four classes got another name and are mapped one by one (HTS 3%,
Mannitol push, calcium chloride, the Guedel tube, now the OPA). The way back is registered too (`efak_compat_acm`): a profile that
plays plain ACM again gets its `ACM_` classes back. Whitelists and blacklists a server set with `ACM_` patterns are
not rewritten.

## Older ACM Extended versions

ACM Extended before 1.2.4 has no `ACME_fnc_itemCount` and reads the inventory directly, so it sees
nothing in a kit. EFAK used to carry generated copies of its functions for those versions; they were
removed in EFAK 1.0.2, once ACME 1.2.4 with the hooks was on the Workshop.

## EFAK's public API

| Function | Arguments | Returns |
|---|---|---|
| `efak_medical_fnc_countItem` | `[unit, class]` | loose + in the unit's kits that treatments may use `<NUMBER>` |
| `efak_medical_fnc_takeItem` | `[unit, class]` | takes a loose one, else one out of a kit `<BOOL>` |
| `efak_medical_fnc_listItems` | `[unit, mode]` | ACE's `uniqueItems` list plus the classes in usable kits `<ARRAY>` |
| `efak_medical_fnc_drawCharge` | `[unit, magazineClass, emptyClass]` | one round from a multi-round magazine inside a kit, which stays there opened; rounds left, `-1` when no kit holds one `<NUMBER>` |
| `efak_medical_fnc_useCharge` | `[unit, kitClass, magazineClass]` | the same for a given kit `<NUMBER>` |
| `efak_core_fnc_getCarriedKits` | `[unit]` | kit instance classes the unit carries `<ARRAY>` |
| `efak_core_fnc_getContents` | `[kitClass]` | `[[class, count], ...]` of that kit |
| `efak_core_fnc_getCharges` | `[kitClass, class]` | rounds of each opened magazine of that class in the kit `<ARRAY>` |
| `efak_medical_fnc_canUseKit` | `[kitClass]` | whether the mission lets treatments use this kit type `<BOOL>` |

Notes:

- Kit contents are global state owned by the server; `takeItem` and `drawCharge` work on a remote
  patient's kits as well (they write through `efak_core_fnc_setContents`, a global event).
- A loose item is always taken before anything in a kit.
- Per kit type the mission can switch "Treat out of this kit" off; the functions then ignore those
  kits.
- Filled syringes (`ACM_Syringe_*` / `ACME_Syringe_*` magazines, the dose stored as rounds) never go
  into a kit (`EFAK_Excluded` in `efak_compat_acm` and `efak_compat_acme`).
