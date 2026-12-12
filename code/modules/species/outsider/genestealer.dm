/datum/species/genestealer
	name = SPECIES_PURESTRAIN
	grapple_rank = 1
	projectile_evasion = 2
	name_plural = "Purestrain Genestealers"
	description = "A Tyranid bioform with a hard carapace and rending claws."
	hidden_from_codex = FALSE
	icobase = 'icons/mob/human_races/species/genestealer/r_tyranid.dmi'
	deform = 'icons/mob/human_races/species/genestealer/r_def_tyranid.dmi'
	preview_icon = null
	base_color = "#ffffff"
	limb_blend = ICON_MULTIPLY
	appearance_flags = 0
	spawn_flags = SPECIES_IS_RESTRICTED | SPECIES_NO_FBP_CONSTRUCTION | SPECIES_NO_FBP_CHARGEN
	species_flags = SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_EMBED
	hud_type = /datum/hud_data/genestealer
	has_fine_manipulation = FALSE
	mob_size = MOB_LARGE
	strength = STR_HIGH
	total_health = 220
	brute_mod = 0.75
	burn_mod = 0.85
	stun_mod = 0.8
	weaken_mod = 0.8
	slowdown = -0.15
	darksight_range = 8
	darksight_tint = DARKTINT_MODERATE
	vision_flags = SEE_SELF | SEE_MOBS
	skin_material = MATERIAL_SKIN_CHITIN
	unarmed_types = list(/datum/unarmed_attack/claws/strong, /datum/unarmed_attack/bite/sharp)
	natural_armour_values = list(
		melee = ARMOR_MELEE_FLAK,
		bullet = ARMOR_BALLISTIC_BASIC,
		laser = ARMOR_LASER_BASIC,
		energy = ARMOR_ENERGY_TEN,
		bio = ARMOR_BIO_THIRTY,
		rad = ARMOR_RAD_THIRTY
	)
	blood_color = "#513060"
	death_message = "lets out a screech and collapses."

/datum/species/genestealer/patriarch
	name = SPECIES_PATRIARCH
	grapple_rank = 3
	projectile_evasion = 1.1
	mob_size = MOB_HUGE
	name_plural = "Genestealer Patriarchs"
	description = "A Purestrain that has matured into the leader of its brood."
	total_health = 300
	strength = STR_VHIGH
	brute_mod = 0.65
	burn_mod = 0.75
	stun_mod = 0.7
	weaken_mod = 0.7
	slowdown = -0.05
	natural_armour_values = list(
		melee = ARMOR_MELEE_CARAPACE,
		bullet = ARMOR_BALLISTIC_FLAK,
		laser = ARMOR_LASER_FLAK,
		energy = ARMOR_ENERGY_SMALL,
		bio = ARMOR_BIO_SMALL,
		rad = ARMOR_RAD_SMALL
	)

/datum/species/genestealer/patriarch/handle_post_spawn(mob/living/carbon/human/H)
	..()
	H.SetTransform(1.4)

/datum/species/genestealer/patriarch/handle_death(mob/living/carbon/human/H)
	..()
	GLOB.genestealers.patriarch_dead = TRUE
	H.verbs -= /mob/proc/genestealer_evolve_hybrid

/mob/proc/is_patriarch()
	var/mob/living/carbon/human/H = src
	return istype(H) && istype(H.species, /datum/species/genestealer/patriarch)

/mob/proc/can_evolve_patriarch()
	return GLOB.genestealers && !GLOB.genestealers.patriarch_created && is_purestrain() && !is_patriarch() && stat != DEAD && mind?.current == src && mind.genestealer && length(mind.genestealer.infected_hosts) >= 3

/datum/hud_data/genestealer
	gear = list()
	has_internals = FALSE

/mob/proc/is_purestrain()
	var/mob/living/carbon/human/H = src
	return istype(H) && istype(H.species, /datum/species/genestealer)

/mob/living/carbon/human
	var/next_genestealer_regen = 0

/mob/living/carbon/human/proc/handle_purestrain_regeneration()
	if(world.time < next_genestealer_regen)
		return
	next_genestealer_regen = world.time + 10 SECONDS
	var/brute = min(getBruteLoss(), 0.5)
	if(brute || getFireLoss())
		heal_overall_damage(brute, 0.5 - brute)

/mob/living/carbon/human/genestealer
	name = "Purestrain Genestealer"
	real_name = "Purestrain Genestealer"
	faction = "tyranids"

/mob/living/carbon/human/genestealer/Initialize(mapload)
	. = ..(mapload, SPECIES_PURESTRAIN)
	fully_replace_character_name("Purestrain Genestealer")

/mob/living/carbon/human/genestealer/mind_initialize()
	..()
	if(!mind || !GLOB.genestealers)
		return
	mind.assigned_job = null
	mind.assigned_role = is_patriarch() ? SPECIES_PATRIARCH : SPECIES_PURESTRAIN
	mind.role_alt_title = null
	if(GLOB.genestealers.is_antagonist(mind))
		make_genestealer()
	else
		GLOB.genestealers.add_antagonist(mind, ignore_role = TRUE, do_not_equip = TRUE, do_not_announce = TRUE, preserve_appearance = TRUE)

