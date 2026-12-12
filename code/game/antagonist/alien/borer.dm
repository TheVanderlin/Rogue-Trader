GLOBAL_DATUM_INIT(borers, /datum/antagonist/borer, new)

/datum/antagonist/borer
	id = MODE_DAEMON_HOST
	role_text = "Daemon Host"
	role_text_plural = "Daemon Hosts"
	flags = ANTAG_OVERRIDE_JOB

	mob_path = /mob/living/simple_animal/borer
	welcome_text = "You are bound to your host. Use Say to speak to them in private. Use the Psyker tab to offer boons or ask to borrow their body. Watch your Control in Status. If your host dies, you die."
	antaghud_indicator = null
	skill_setter = null
	hard_cap = 1
	hard_cap_round = 1
	suspicion_chance = 0

	var/possession_spawned = FALSE

/hook/roundstart/proc/schedule_daemon_possession()
	addtimer(new Callback(GLOB.borers, TYPE_PROC_REF(/datum/antagonist/borer, roll_midround_possession)), 30 MINUTES)
	return TRUE

/datum/antagonist/borer/proc/roll_midround_possession()
	if(GAME_STATE != RUNLEVEL_GAME)
		return

	// Both attempts share this roll. At 40 connected clients it passes 30% of the time.
	if(!prob(min(30, length(GLOB.clients) * 0.75)))
		return

	if(!try_midround_possession())
		addtimer(new Callback(src, PROC_REF(try_midround_possession)), 15 MINUTES)

/datum/antagonist/borer/proc/try_midround_possession()
	if(possession_spawned || GAME_STATE != RUNLEVEL_GAME)
		return FALSE

	var/list/hosts = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(!H.client || !H.mind || H.stat == DEAD || !H.allow_daemon_possession || (H.status_flags & NO_ANTAG) || H.isSynthetic())
			continue
		if(H.sanity < 90 && H.get_effective_warp_sensitivity() >= 5 && !H.has_brain_worms())
			hosts += H
	if(!length(hosts))
		return FALSE

	var/list/volunteers = list()
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(G.MayRespawn() && !G.admin_ghosted && G.client.wishes_to_be_role(id) && !jobban_isbanned(G, id))
			volunteers += G
	if(!length(volunteers))
		return FALSE

	var/mob/living/carbon/human/host = pick(hosts)
	var/mob/observer/ghost/volunteer = pick(volunteers)
	possession_spawned = TRUE
	var/mob/living/simple_animal/borer/daemon = new(host)
	daemon.observer_name = volunteer.real_name
	daemon.ckey = volunteer.ckey
	to_chat(host, SPAN_WARNING("You feel something in your head."))
	log_admin("[key_name(daemon)] was selected as a Daemon Host inhabiting [key_name(host)].")
	return TRUE

/datum/antagonist/borer/can_become_antag_detailed(datum/mind/player, ignore_role)
	if(!istype(player?.current, /mob/living/simple_animal/borer) && !istype(player?.current, /mob/living/carbon/human/daemon_host))
		return "This character is not a daemon."
	return ..()

/datum/antagonist/borer/get_welcome_text(mob/recipient)
	if(istype(recipient, /mob/living/carbon/human/daemon_host))
		return "You are a Daemon Host. Your powers are in the Psyker tab. Your hellfire burns anyone nearby."
	return ..()
