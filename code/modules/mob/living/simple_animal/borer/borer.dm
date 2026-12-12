/mob/living/simple_animal/borer
	name = "daemon"
	real_name = "daemon"
	desc = "A presence bound to a living host."
	icon = null
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	status_flags = GODMODE
	density = FALSE
	universal_understand = TRUE

	var/observer_name
	var/controlling
	var/mob/living/carbon/human/host
	var/mob/living/captive_brain/host_brain

/mob/living/simple_animal/borer/Login()
	. = ..()
	if(host && mind)
		GLOB.borers.add_antagonist(mind, do_not_equip = TRUE, do_not_announce = TRUE)

/mob/living/simple_animal/borer/Initialize(mapload)
	host = loc
	if(!istype(host))
		return INITIALIZE_HINT_QDEL

	takeover_ready = world.time + 38 MINUTES
	addtimer(new Callback(src, PROC_REF(unlock_takeover)), 38 MINUTES)
	host.status_flags |= PASSEMOTES
	. = ..()

/mob/living/simple_animal/borer/Move()
	return FALSE

/mob/living/simple_animal/borer/Destroy()
	stop_contest()
	release_host_control()
	QDEL_NULL(host_brain)
	detach_from_host()
	. = ..()

/mob/living/simple_animal/borer/Life()
	if(!host || host.stat == DEAD || loc != host)
		end_possession()
		return FALSE

	blinded = host.blinded
	eye_blind = host.eye_blind
	eye_blurry = host.eye_blurry
	sdisabilities = host.sdisabilities & (BLINDED | DEAFENED)

	. = ..()
	if(. && !stat)
		update_daemon_control()

/mob/living/simple_animal/borer/Stat()
	. = ..()
	statpanel("Status")

	if(evacuation_controller)
		var/eta_status = evacuation_controller.get_status_panel_eta()
		if(eta_status)
			stat(null, eta_status)

	if (client.statpanel == "Status")
		stat("Control", "[control]/100")

/mob/living/simple_animal/borer/proc/release_host_control()
	if(!host || !controlling)
		return

	controlling = FALSE
	host.verbs -= /mob/living/carbon/proc/release_control

	if(host_brain)

		// these are here so bans and multikey warnings are not triggered on the wrong people when ckey is changed.
		// computer_id and IP are not updated magically on their own in offline mobs -walter0o

		// host -> self
		var/h2s_id = host.computer_id
		var/h2s_ip= host.lastKnownIP
		host.computer_id = null
		host.lastKnownIP = null

		src.ckey = host.ckey

		if(!src.computer_id)
			src.computer_id = h2s_id

		if(!src.lastKnownIP)
			src.lastKnownIP = h2s_ip

		// brain -> host
		var/b2h_id = host_brain.computer_id
		var/b2h_ip= host_brain.lastKnownIP
		host_brain.computer_id = null
		host_brain.lastKnownIP = null

		host.ckey = host_brain.ckey

		if(!host.computer_id)
			host.computer_id = b2h_id

		if(!host.lastKnownIP)
			host.lastKnownIP = b2h_ip

	QDEL_NULL(host_brain)

/mob/living/simple_animal/borer/proc/end_possession(message = "You lose your host and are dragged back into the Warp.")
	stop_contest()
	release_host_control()
	detach_from_host()
	death(FALSE, "no message", message)
	var/mob/observer/ghost/ghost = ghostize(FALSE)
	if(ghost)
		ghost.set_appearance(null)
		if(observer_name)
			ghost.SetName(observer_name)
			ghost.real_name = observer_name
	qdel(src)

/mob/living/simple_animal/borer/proc/detach_from_host()
	if(!host)
		return
	var/mob/living/carbon/human/former_host = host
	host = null
	former_host.status_flags &= ~PASSEMOTES
	if(!QDELETED(former_host))
		former_host.revoke_daemon_boons()

/mob/living/simple_animal/borer/flash_eyes(intensity, override_blindness_check, affect_silicon, visual, type)
	intensity *= 1.5
	. = ..()
