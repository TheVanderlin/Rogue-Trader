/mob/living/carbon/human/gib()
	end_displaced_possession()
	if(HasTrait(/singleton/trait/daemon_host))
		burn_daemon_inventory()
	var/mob/living/simple_animal/borer/daemon = has_brain_worms()
	if(daemon)
		daemon.end_possession()
	for(var/obj/item/organ/I in internal_organs)
		I.removed()
		if(!QDELETED(I) && isturf(loc))
			I.throw_at(get_edge_target_turf(src,pick(GLOB.alldirs)),rand(1,3),30)

	for(var/obj/item/organ/external/E in src.organs)
		E.droplimb(0,DROPLIMB_EDGE,1)

	sleep(1)

	for(var/obj/item/I in src)
		drop_from_inventory(I)
		if(!QDELETED(I))
			I.throw_at(get_edge_target_turf(src,pick(GLOB.alldirs)), rand(1,3), round(30/I.w_class))

	..(species.gibbed_anim)
	gibs(loc, dna, null, species.get_flesh_colour(src), species.get_blood_colour(src))

/mob/living/carbon/human/dust()
	if(species)
		..(species.dusted_anim, species.remains_type)
	else
		..()

/mob/living/carbon/human/death(gibbed,deathmessage="seizes up and falls limp...", show_dead_message = "You have died.")

	if(stat == DEAD) return
	end_displaced_possession()
	daemon_regen_until = 0
	if(HasTrait(/singleton/trait/daemon_host))
		burn_daemon_inventory()
		var/turf/burst_center = get_turf(src)
		if(burst_center)
			visible_message(SPAN_DANGER("[src] erupts in hellfire!"))
			new /obj/effect/daemon_banishment(burst_center)
			addtimer(new Callback(GLOBAL_PROC, GLOBAL_PROC_REF(launch_hellfire_burst), burst_center, src, src), 0)

	var/mob/living/simple_animal/borer/daemon = has_brain_worms()
	if(daemon)
		daemon.end_possession()

	SET_BIT(hud_updateflag, HEALTH_HUD)
	SET_BIT(hud_updateflag, STATUS_HUD)
	SET_BIT(hud_updateflag, LIFE_HUD)

	//Handle species-specific deaths.
	species.handle_death(src)

	animate_tail_stop()

	callHook("death", list(src, gibbed))

	if(SSticker.mode)
		SSticker.mode.check_win()

	if(wearing_rig)
		wearing_rig.notify_ai(SPAN_DANGER("Warning: user death event. Mobility control passed to integrated intelligence system."))

	. = ..(gibbed,"no message")
	if(!gibbed)
		handle_organs()
		if(species.death_sound)
			playsound(loc, species.death_sound, 80, 1, 1)
	handle_hud_list()

/mob/living/carbon/human/proc/ChangeToHusk()
	if(MUTATION_HUSK in mutations)	return

	if(species.name in HUMAN_SPECIES) //Only change hair, and not say, tentacles
		if(facial_hair_style)
			facial_hair_style = "Shaved"		//we only change the icon_state of the hair datum, so it doesn't mess up their UI/UE
		if(head_hair_style)
			head_hair_style = "Bald"
		update_hair(0)

	mutations.Add(MUTATION_HUSK)
	for(var/obj/item/organ/external/E in organs)
		E.status |= ORGAN_DISFIGURED
	update_body(1)
	return

/mob/living/carbon/human/proc/ChangeToSkeleton()
	if(MUTATION_SKELETON in src.mutations)	return

	if(facial_hair_style)
		facial_hair_style = "Shaved"
	if(head_hair_style)
		head_hair_style = "Bald"
	update_hair(0)

	mutations.Add(MUTATION_SKELETON)
	for(var/obj/item/organ/external/E in organs)
		E.status |= ORGAN_DISFIGURED
	update_body(1)
	playsound(src.loc, 'sound/effects/bonerattle.ogg', 50, 1)
	return
