/datum/species/kroot/aquatic
	name = SPECIES_KROOT_AQUATIC
	name_plural = SPECIES_KROOT_AQUATIC

	genders = list(MALE, FEMALE, PLURAL)

	unarmed_types = list(/datum/unarmed_attack/stomp, /datum/unarmed_attack/tail, /datum/unarmed_attack/claws, /datum/unarmed_attack/punch, /datum/unarmed_attack/bite/sharp, /datum/unarmed_attack/bite/venom)
	darksight_range = 5
	darksight_tint = DARKTINT_GOOD
	slowdown = 0.1
	blood_volume = 700
	water_soothe_amount = 5
	spawn_flags = SPECIES_IS_RESTRICTED | SPECIES_NO_FBP_CONSTRUCTION | SPECIES_NO_FBP_CHARGEN | SPECIES_NO_ROBOTIC_INTERNAL_ORGANS
	// Rogue Trader's aquatic variant; see https://wh40k.lexicanum.com/wiki/Krootor for aquatic Kroot strains.
	description = "An aquatic strain of Kroot with gills."

	base_auras = list(
		/obj/aura/regenerating/human/kroot/aquatic
		)

	override_organ_types = list(
		BP_LUNGS = /obj/item/organ/internal/lungs/gills
	)

	ingest_amount = 15

/datum/species/kroot/aquatic/can_float(mob/living/carbon/human/H)
	if(!H.is_physically_disabled())
		if(H.encumbrance() < 2)
			return TRUE
	return FALSE
