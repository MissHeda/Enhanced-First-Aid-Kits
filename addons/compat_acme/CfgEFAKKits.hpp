// ACME stocked for ACM Extended: Everything the ACM compat holds plus the extras of ACM Extended - combat gauze, XStat, IV lines, EMMA.
//
// Only the registry entries are touched. What a kit holds and how much it takes is a default of the
// CBA settings, so a mission or a server that sets its own default contents keeps them.
//
// ACE's treatment list misses the straps, filters, folded litters and partially used batteries.
// ACME 1.5.0 stores charge in the class name. Keep each variant as is, including the empty one.
// Neither folded litter fits the stock IFAK.
class EFAK_Kits {
    class IFAK {
        capacity = 35;
        whitelist = "ACME_DragStraps, ACME_GasMaskFilter, ACME_VentBattery, ACME_VentBattery_*";
        defaultContents = "ACE_tourniquet 3 ACME_PressureBandage 8 ACME_EmergencyTraumaDressing 3 ACME_ElasticWrap 4 ACME_ChestSeal 2 ACME_SAMSplint 1 ACME_NPA 1 ACME_Paracetamol 2 ACME_AmmoniaInhalant 1 ACME_CombatGauze 2 ACME_NARBOA 1";
    };
    class AFAK {
        capacity = 100;
        whitelist = "ACME_DragStraps, ACME_GasMaskFilter, ACME_VentBattery, ACME_VentBattery_*, ACME_SKED_Item, ACME_TestZone_Talon";
        defaultContents = "ACE_tourniquet 6 ACME_PressureBandage 15 ACME_EmergencyTraumaDressing 8 ACME_ElasticWrap 10 ACME_ChestSeal 4 ACME_NCDKit 2 ACME_SAMSplint 3 ACME_NPA 2 ACME_IGel 1 ACME_SuctionBag 1 ACME_PulseOximeter 1 ACME_Paracetamol 4 ACME_Lozenge_Fentanyl 4 ACME_Inhaler_Penthrox 2 ACME_Vial_TXA 4 ACME_Vial_Epinephrine 2 ACME_Syringe_10 2 ACME_Syringe_1 2 ACME_IV_16g 4 ACME_IV_14g 2 ACME_IO_EZ 2 ACE_salineIV_250 2 ACE_plasmaIV_250 2 ACME_CombatGauze 5 ACME_XStat 1 ACME_NARBOA 2 ACME_IVLine 4 ACME_SalineFlush_10 2";
    };
    class MFAK {
        capacity = 320;
        whitelist = "ACME_DragStraps, ACME_GasMaskFilter, ACME_VentBattery, ACME_VentBattery_*, ACME_SKED_Item, ACME_TestZone_Talon";
        defaultContents = "ACE_tourniquet 8 ACME_PressureBandage 25 ACME_EmergencyTraumaDressing 15 ACME_ElasticWrap 20 ACME_ChestSeal 8 ACME_NCDKit 3 ACME_ChestTubeKit 2 ACME_SAMSplint 5 ACME_NPA 4 ACME_OPA 2 ACME_IGel 3 ACME_SuctionBag 3 ACME_CricKit 1 ACME_PocketBVM 1 ACME_PulseOximeter 2 ACME_Stethoscope 1 ACME_PressureCuff 1 ACME_Paracetamol 6 ACME_Lozenge_Fentanyl 6 ACME_Inhaler_Penthrox 3 ACME_Spray_Naloxone 2 ACME_AmmoniaInhalant 2 ACME_Vial_TXA 6 ACME_Vial_Epinephrine 6 ACME_Vial_Morphine 4 ACME_Vial_Ketamine 3 ACME_Vial_Atropine 2 ACME_Vial_Adenosine 2 ACME_Vial_Amiodarone 2 ACME_Vial_Lidocaine 2 ACME_Vial_Norepinephrine 2 ACME_Vial_Ondansetron 2 ACME_Syringe_10 6 ACME_Syringe_5 4 ACME_Syringe_3 4 ACME_Syringe_1 6 ACME_IV_16g 8 ACME_IV_14g 4 ACME_IV_18g 4 ACME_IO_EZ 4 ACME_IO_FAST 2 ACME_FieldBloodTransfusionKit_250 2 ACE_surgicalKit 1 ACE_suture 20 ACE_salineIV_500 2 ACE_salineIV_250 4 ACE_plasmaIV_500 2 ACE_plasmaIV_250 4 ACME_CombatGauze 10 ACME_XStat 2 ACME_NARSPEAR 4 ACME_NARBOA 2 ACME_IVLine 8 ACME_YTubing 4 ACME_SalineFlush_10 4 ACME_Thermometer 1 ACME_EMMA 1 ACME_PressureInfuser 1 ACME_Laryngoscope 1 ACME_ETTube 2 ACME_HPMK 1";
    };
    class MFAKPlus {
        capacity = 560;
        whitelist = "ACME_DragStraps, ACME_GasMaskFilter, ACME_VentBattery, ACME_VentBattery_*, ACME_SKED_Item, ACME_TestZone_Talon";
        defaultContents = "ACE_tourniquet 12 ACME_PressureBandage 40 ACME_EmergencyTraumaDressing 25 ACME_ElasticWrap 30 ACME_ChestSeal 14 ACME_NCDKit 5 ACME_ChestTubeKit 3 ACME_ThoracostomyKit 2 ACME_SAMSplint 8 ACME_NPA 6 ACME_OPA 4 ACME_IGel 5 ACME_SuctionBag 4 ACME_ACCUVAC 1 ACME_CricKit 2 ACME_BVM 1 ACME_OxygenTank_425 1 ACME_PocketBVM 1 ACME_PulseOximeter 3 ACME_Stethoscope 1 ACME_PressureCuff 1 ACME_AED 1 ACME_Paracetamol 10 ACME_Lozenge_Fentanyl 10 ACME_Inhaler_Penthrox 5 ACME_Spray_Naloxone 3 ACME_AmmoniaInhalant 3 ACME_Vial_TXA 10 ACME_Vial_Epinephrine 10 ACME_Vial_Morphine 6 ACME_Vial_Ketamine 6 ACME_Vial_Atropine 4 ACME_Vial_Adenosine 4 ACME_Vial_Amiodarone 4 ACME_Vial_Lidocaine 4 ACME_Vial_Norepinephrine 4 ACME_Vial_Ondansetron 4 ACME_Vial_CalciumGluconate 3 ACME_Vial_Ceftriaxone 3 ACME_Syringe_10 10 ACME_Syringe_5 6 ACME_Syringe_3 6 ACME_Syringe_1 10 ACME_IV_16g 12 ACME_IV_14g 8 ACME_IV_18g 8 ACME_IO_EZ 8 ACME_IO_FAST 4 ACME_FieldBloodTransfusionKit_500 2 ACME_FieldBloodTransfusionKit_250 4 ACE_surgicalKit 2 ACE_suture 40 ACE_salineIV_500 4 ACE_salineIV_250 6 ACE_plasmaIV_500 4 ACE_plasmaIV_250 6 ACME_CombatGauze 15 ACME_XStat 4 ACME_NARSPEAR 6 ACME_NARBOA 3 ACME_AAJT_S 1 ACME_IVLine 12 ACME_YTubing 6 ACME_SalineFlush_10 6 ACME_Thermometer 1 ACME_EMMA 1 ACME_PressureInfuser 2 ACME_Laryngoscope 1 ACME_ETTube 3 ACME_HPMK 1 ACME_BloodWarmer 1 ACME_SalineBag_100 4 ACME_MannitolBag 1 ACME_MagnesiumBag 1 ACME_HTSBag 1";
    };
    class NarcBox {
        capacity = 30;
        defaultContents = "ACME_Vial_Morphine 4 ACME_Vial_Ketamine 4 ACME_Vial_Fentanyl 2 ACME_Vial_Epinephrine 4 ACME_Vial_Adenosine 2 ACME_Vial_Atropine 2 ACME_Vial_Amiodarone 2 ACME_Vial_Lidocaine 2 ACME_Vial_TXA 4 ACME_Vial_Ondansetron 2 ACME_Lozenge_Fentanyl 4 ACME_Spray_Naloxone 2 ACME_Syringe_10 4 ACME_Syringe_5 2 ACME_Syringe_3 2 ACME_Syringe_1 4 ACME_Vial_Midazolam 2 ACME_Vial_Norepinephrine 2 ACME_Vial_CalciumGluconate 2";
        whitelist = "ACME_Vial_*, ACME_Ampule_*, ACME_Syringe_*, ACME_Lozenge_*, ACME_Spray_*, ACME_Inhaler_*, ACME_Paracetamol*, ACME_AmmoniaInhalant, ACE_morphine, ACE_epinephrine, ACE_adenosine, ACE_painkillers";
    };
};
