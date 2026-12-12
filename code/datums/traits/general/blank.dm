/singleton/trait/general/blank
	name = "Blank"
	description = "Your presence interferes with psionics and weakens daemons."

/mob/living/carbon/human
	var/next_blank_melancholy

/mob/living/carbon/human/proc/roll_blank_trait()
	if(istype(src, /mob/living/carbon/human/dummy) || !istype(species, /datum/species/human) || isSynthetic() || stat == DEAD)
		return
	if(rand(1, 1000) == 1)
		GrantTrait(/singleton/trait/general/blank, TRAIT_LEVEL_EXISTS, "birth")

/mob/living/carbon/human/proc/handle_blank_melancholy()
	if(!client || stat != CONSCIOUS || world.time < next_blank_melancholy || !HasTrait(/singleton/trait/general/blank))
		return
	if(next_blank_melancholy)
		to_chat(src, SPAN_NOTICE(pick(
			"A quiet melancholy settles over you.",
			"You feel alone, even with other people nearby.",
			"You wish it were easier to feel close to someone.")))
	next_blank_melancholy = world.time + rand(2 MINUTES, 5 MINUTES)

/// Check both ends of a power against the same set of living blanks.
/proc/in_blank_field(atom/source, atom/target)
	var/turf/source_turf = get_turf(source)
	var/turf/target_turf = get_turf(target)
	if(!source_turf && !target_turf)
		return FALSE

	for(var/mob/living/carbon/human/blank as anything in GLOB.human_mobs)
		if(blank.stat == DEAD || !blank.HasTrait(/singleton/trait/general/blank))
			continue
		var/turf/blank_turf = get_turf(blank)
		if(!blank_turf)
			continue
		if(source_turf && source_turf.z == blank_turf.z && get_dist(source_turf, blank_turf) <= 5)
			return TRUE
		if(target_turf && target_turf.z == blank_turf.z && get_dist(target_turf, blank_turf) <= 5)
			return TRUE
	return FALSE

/mob
	var/next_blank_power_warning

/mob/proc/blank_blocks_power(atom/target)
	if(!in_blank_field(src, target) || !prob(75))
		return FALSE
	if(world.time >= next_blank_power_warning)
		next_blank_power_warning = world.time + 3 SECONDS
		to_chat(src, SPAN_WARNING("A nearby presence smothers your power."))
	return TRUE

/mob/proc/show_blank_shimmer()
	overlay_fullscreen("blank_shimmer", /obj/screen/fullscreen/blank_shimmer)
	addtimer(new Callback(src, PROC_REF(clear_fullscreen), "blank_shimmer"), 2 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
