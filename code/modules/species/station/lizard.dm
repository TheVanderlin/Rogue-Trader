/datum/species/kroot
	name = SPECIES_KROOT
	name_plural = SPECIES_KROOT
	icobase = 'icons/mob/human_races/species/unathi/r_kroot.dmi'
	deform = 'icons/mob/human_races/species/unathi/deformed.dmi'
	preview_icon = 'icons/mob/kroot.dmi'
	bandages_icon = 'icons/mob/bandage.dmi'
	base_color = "#ffffff"
	limb_blend = ICON_MULTIPLY
	tail_blend = ICON_MULTIPLY
	hidden_from_codex = FALSE
	skin_material =   MATERIAL_SKIN_GENERIC
	icon_template = 'icons/mob/human_races/species/unathi/template.dmi'

	unarmed_types = list(/datum/unarmed_attack/stomp/strong, /datum/unarmed_attack/claws/strong, /datum/unarmed_attack/punch/strong, /datum/unarmed_attack/bite/sharp/strong)
	primitive_form = "Stok"
	darksight_range = 5
	darksight_tint = DARKTINT_MODERATE
	gluttonous = GLUT_TINY
	strength = STR_HIGH
	breath_pressure = 12
	slowdown = -1
	brute_mod = 0.60
	burn_mod = 0.65
	stun_mod = 0.65
	oxy_mod = 0.8
	weaken_mod = 0.6
	flash_mod = 1.2
	toxins_mod = 0.3
	radiation_mod = 0.4
	blood_volume = 800
	silent_steps = TRUE

	health_hud_intensity = 2
	hunger_factor = DEFAULT_HUNGER_FACTOR * 1.8

	min_age = 18
	max_age = 260

	body_temperature = 313.15

	// https://wh40k.lexicanum.com/wiki/Kroot (Biology and Culture)
	description = "The Kroot are humanoid xenos of avian ancestry from Pech. Their wiry build conceals powerful muscles. They serve as mercenaries across the galaxy, seeking genetic material under the guidance of their Shapers."

	cold_level_1 = 210
	cold_level_2 = 170
	cold_level_3 = 120

	heat_level_1 = 390
	heat_level_2 = 450
	heat_level_3 = 1200

	hazard_high_pressure = HAZARD_HIGH_PRESSURE * 1.2
	warning_high_pressure = WARNING_HIGH_PRESSURE * 1.2
	warning_low_pressure = 35
	hazard_low_pressure = 10
	species_flags = SPECIES_FLAG_NEED_DIRECT_ABSORB | SPECIES_FLAG_NO_SLIP | SPECIES_FLAG_NO_MINOR_CUT | SPECIES_FLAG_NO_TANGLE
	spawn_flags = SPECIES_NO_FBP_CONSTRUCTION | SPECIES_NO_FBP_CHARGEN | SPECIES_NO_ROBOTIC_INTERNAL_ORGANS | SPECIES_CAN_JOIN
	appearance_flags = SPECIES_APPEARANCE_HAS_HAIR_COLOR | SPECIES_APPEARANCE_HAS_LIPS | SPECIES_APPEARANCE_HAS_UNDERWEAR | SPECIES_APPEARANCE_HAS_SKIN_TONE_NORMAL |SPECIES_APPEARANCE_HAS_SKIN_COLOR | SPECIES_APPEARANCE_HAS_EYE_COLOR
	blood_color = "#f24b2e"
	organs_icon = 'icons/mob/human_races/species/unathi/organs.dmi'

	move_trail = /obj/decal/cleanable/blood/tracks/claw

	heat_discomfort_level = 335
	heat_discomfort_strings = list(
		"You feel uncomfortably warm.",
		"The heat is beginning to wear on you.",
		"You feel overheated."
		)

	cold_discomfort_level = 265
	cold_discomfort_strings = list(
		"You feel chilly.",
		"You feel sluggish and cold.",
		"Your quills rise against the cold."
		)
	breathing_sound = 'sound/voice/lizard.ogg'

	base_auras = list(
		/obj/aura/regenerating/human/kroot
		)

	inherent_verbs = list(
		/mob/living/carbon/human/proc/diona_heal_toggle,
		/mob/living/carbon/human/proc/kroot_eat
		)

	has_organ = list(
		BP_HEART =    /obj/item/organ/internal/heart,
		BP_STOMACH =  /obj/item/organ/internal/stomach/kroot,
		BP_LUNGS =    /obj/item/organ/internal/lungs,
		BP_LIVER =    /obj/item/organ/internal/liver,
		BP_KIDNEYS =  /obj/item/organ/internal/kidneys,
		BP_EYES =   /obj/item/organ/internal/eyes/kroot,
		BP_BRAIN =  /obj/item/organ/internal/brain/kroot
		)

	descriptors = list(
		/datum/mob_descriptor/height = 2,
		/datum/mob_descriptor/build = 2
		)

	available_cultural_info = list(
		TAG_CULTURE = list(
			CULTURE_KROOT_PECH,
			CULTURE_KROOT_FRONTIER,
			CULTURE_KROOT_WARSPHERE,
		),
		TAG_HOMEWORLD = list(
			HOME_SYSTEM_PECH,
			HOME_SYSTEM_OFFWORLD
		),
		TAG_FACTION = list(
			FACTION_KROOT,
			FACTION_KROOT_WILD
		),
		TAG_RELIGION =  list(
			RELIGION_OTHER,
			RELIGION_KROOT_ANCESTORS
		)
	)
	default_cultural_info = list(
		TAG_CULTURE   = CULTURE_KROOT_PECH,
		TAG_HOMEWORLD = HOME_SYSTEM_PECH,
		TAG_FACTION   = FACTION_KROOT_WILD,
		TAG_RELIGION  = RELIGION_KROOT_ANCESTORS
	)
	pain_emotes_with_pain_level = list(
			list(/singleton/emote/audible/wheeze, /singleton/emote/audible/roar, /singleton/emote/audible/bellow, /singleton/emote/audible/howl) = 80,
			list(/singleton/emote/audible/grunt, /singleton/emote/audible/groan, /singleton/emote/audible/wheeze, /singleton/emote/audible/hiss) = 50,
			list(/singleton/emote/audible/grunt, /singleton/emote/audible/groan, /singleton/emote/audible/hiss) = 20,
		)

	exertion_effect_chance = 10
	exertion_hydration_scale = 1
	exertion_reagent_scale = 5
	exertion_reagent_path = /datum/reagent/lactate
	exertion_emotes_biological = list(
		/singleton/emote/exertion/biological,
		/singleton/emote/exertion/biological/breath,
		/singleton/emote/exertion/biological/pant
	)

	ingest_amount = 20

	traits = list(
		/singleton/trait/boon/filtered_blood = TRAIT_LEVEL_EXISTS,
		/singleton/trait/boon/cast_iron_stomach = TRAIT_LEVEL_EXISTS,
		/singleton/trait/malus/sugar = TRAIT_LEVEL_MAJOR
	)

	footwear_trail_overrides = list(
		/obj/item/clothing = /obj/decal/cleanable/blood/tracks/claw // Needs to apply to both shoes and space suits.
	)

/datum/species/kroot/equip_survival_gear(mob/living/carbon/human/H)
	..()
	H.equip_to_slot_or_del(new /obj/item/clothing/shoes/sandal(H),slot_shoes)

/datum/species/kroot/get_bodytype(mob/living/carbon/human/H)
	return SPECIES_KROOT

/mob/living/carbon/human/proc/kroot_eat()
	set category = "Abilities"
	set name = "Consume Being"

	var/obj/item/grab/G = get_active_hand()
	var/mob/living/carbon/human/T
	if(istype(G))
		T = G.affecting
	if(!istype(T) || T.stat != DEAD)
		to_chat(src, SPAN_WARNING("You must be holding the remains of a dead creature."))
		return

	var/obj/item/organ/external/limb = T.get_organ(zone_sel.selecting)
	if(!kroot_can_consume(G, T, limb))
		to_chat(src, SPAN_WARNING("You cannot consume this flesh."))
		return

	visible_message(SPAN_WARNING("[src] begins feeding on [T]."))
	if(!do_after(src, 5 SECONDS, T, DO_PUBLIC_UNIQUE))
		return
	if(!kroot_can_consume(G, T, limb))
		return

	var/tag = limb.organ_tag
	limb.droplimb(0, DROPLIMB_BLUNT)
	if(T.get_organ(tag) == limb)
		return
	adjustBruteLoss(-20)
	adjust_nutrition(30)
	return TRUE

/mob/living/carbon/human/proc/kroot_can_consume(obj/item/grab/G, mob/living/carbon/human/T, obj/item/organ/external/limb)
	if(!istype(species, /datum/species/kroot) || incapacitated() || QDELETED(G) || get_active_hand() != G)
		return FALSE
	if(QDELETED(T) || T == src || G.affecting != T || T.stat != DEAD || !Adjacent(T) || (MUTATION_HUSK in T.mutations))
		return FALSE
	if(QDELETED(limb) || limb.owner != T || limb.is_stump() || limb.vital || !(limb.limb_flags & ORGAN_FLAG_CAN_AMPUTATE) || BP_IS_ROBOTIC(limb) || BP_IS_CRYSTAL(limb))
		return FALSE
	var/obj/item/organ/internal/stomach/S = internal_organs_by_name[BP_STOMACH]
	return S && S.is_usable() && can_eat(T)
