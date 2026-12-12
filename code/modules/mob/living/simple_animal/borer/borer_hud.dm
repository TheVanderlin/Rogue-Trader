/mob/living/simple_animal/borer
	var/list/hud_elements = list()

/obj/screen/borer
	icon = 'icons/mob/borer_ui.dmi'

/obj/screen/borer/Click(location, control, params)
	if(!istype(usr, /mob/living/simple_animal/borer))
		return FALSE
	if(usr.stat == DEAD)
		return FALSE
	var/mob/living/simple_animal/borer/worm = usr
	if(!worm.host || worm.host.stat == DEAD)
		return FALSE
	return TRUE

/obj/screen/borer/toggle_host_control
	name = "Seize Control"
	icon_state = "seize_control"
	screen_loc = "WEST, NORTH"

/obj/screen/borer/toggle_host_control/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple_animal/borer/worm = usr
	if(!worm.can_use_borer_ability())
		return

	to_chat(worm, SPAN_NOTICE("You begin pressing against your host's mind..."))
	if(!worm.host.client || !do_after(worm, 100+(worm.host.getBrainLoss()*5), do_flags = DO_DEFAULT | DO_USER_UNIQUE_ACT))
		return
	if(QDELETED(worm) || !worm.host?.client || !worm.can_use_borer_ability())
		return

	to_chat(worm, SPAN_DANGER("You force your host's consciousness aside and seize control of their body."))
	to_chat(worm.host, SPAN_DANGER("You feel a strange shifting sensation behind your eyes as an alien consciousness displaces yours."))

	// host -> brain
	var/h2b_id = worm.host.computer_id
	var/h2b_ip=  worm.host.lastKnownIP
	worm.host.computer_id = null
	worm.host.lastKnownIP = null
	qdel(worm.host_brain)
	worm.host_brain = new(worm)
	worm.host_brain.ckey = worm.host.ckey
	worm.host_brain.SetName(worm.host.name)
	if(!worm.host_brain.computer_id)
		worm.host_brain.computer_id = h2b_id
	if(!worm.host_brain.lastKnownIP)
		worm.host_brain.lastKnownIP = h2b_ip

	// self -> host
	var/s2h_id = worm.computer_id
	var/s2h_ip= worm.lastKnownIP
	worm.computer_id = null
	worm.lastKnownIP = null
	worm.host.ckey = worm.ckey
	if(!worm.host.computer_id)
		worm.host.computer_id = s2h_id
	if(!worm.host.lastKnownIP)
		worm.host.lastKnownIP = s2h_ip
	worm.controlling = TRUE
	worm.host.verbs += /mob/living/carbon/proc/release_control
	worm.host.verbs += /mob/living/carbon/proc/punish_host

	return TRUE

/obj/screen/borer/inject_chemicals
	name = "Inject Chemicals"
	icon_state = "inject_chemicals"
	screen_loc = "WEST+1, NORTH"

/obj/screen/borer/inject_chemicals/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple_animal/borer/worm = usr
	if(!worm.can_use_borer_ability())
		return

	if(worm.chemicals < 50)
		to_chat(worm, SPAN_WARNING("You don't have enough chemicals!"))
		return

	var/chem = input("Select a chemical to secrete.", "Chemicals") as null|anything in worm.chemical_types
	if(!chem || QDELETED(worm) || !worm.chemical_types[chem] || worm.chemicals < 50 || !worm.can_use_borer_ability())
		return

	to_chat(worm, SPAN_NOTICE("You squirt a measure of [chem] from your reservoirs into \the [worm.host]'s bloodstream."))
	worm.host.reagents.add_reagent(worm.chemical_types[chem], 10)
	worm.chemicals -= 50
	return TRUE

