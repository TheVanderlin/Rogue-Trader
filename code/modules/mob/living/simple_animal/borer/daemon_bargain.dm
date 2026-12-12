/mob/living/simple_animal/borer
	var/accepted_boons = 0
	var/control = 0
	var/takeover_ready
	var/borrow_ready
	var/borrow_ends
	var/offer_pending = FALSE
	var/sanity_armed = TRUE
	var/next_sanity_gain
	var/contest_active = FALSE
	var/contest_voting = FALSE
	var/list/witnesses
	var/list/votes
	var/contest_speech_ready
	var/host_speech_ready

/datum/client_color/daemon_contest
	client_color = list(1, 0, 0, 0, 0.27, 0, 0, 0, 0.27)
	order = 100

/mob/living/simple_animal/borer/verb/offer_boon()
	set name = "Offer Boon"
	set category = "Psyker"
	if(!host?.client || controlling || contest_active || offer_pending || host.stat == DEAD)
		return

	var/list/available = GLOB.daemon_host_boons - host.daemon_boons
	var/boon = input(src, "Choose a boon to offer.", "Dark Pact") as null|anything in available
	if(!boon || QDELETED(src) || !host?.client || controlling || contest_active || offer_pending || host.stat == DEAD)
		return

	var/mob/living/carbon/human/recipient = host
	var/client/recipient_client = recipient.client
	offer_pending = TRUE
	var/answer = alert(recipient, "The presence offers you [boon]. Accepting strengthens the bond.", "Dark Pact", "Accept", "Refuse")
	if(QDELETED(src))
		return
	offer_pending = FALSE
	if(answer != "Accept" || host != recipient || recipient.client != recipient_client || recipient.stat == DEAD || controlling || contest_active)
		return
	if(blank_blocks_power(recipient) || !recipient.learn_daemon_boon(boon))
		return
	accepted_boons++
	control = min(100, control + 12)
	to_chat(recipient, SPAN_DANGER("You gain [boon]."))
	to_chat(src, SPAN_DANGER("Your host accepts [boon]."))

/mob/living/simple_animal/borer/proc/update_daemon_control()
	if(host.sanity >= 60)
		sanity_armed = TRUE
	if(!controlling && !contest_active && sanity_armed && host.sanity < 50 && world.time >= next_sanity_gain)
		sanity_armed = FALSE
		next_sanity_gain = world.time + 5 MINUTES
		control = min(100, control + 8)
		to_chat(src, SPAN_DANGER("Your host's grip weakens."))
	if(controlling && world.time >= borrow_ends)
		release_host_control()

/mob/living/simple_animal/borer/verb/borrow_body()
	set name = "Borrow Body"
	set category = "Psyker"
	if(!host?.client || controlling || contest_active || offer_pending || host.stat != CONSCIOUS || control <= 0 || world.time < borrow_ready)
		return
	var/mob/living/carbon/human/recipient = host
	var/client/recipient_client = recipient.client
	var/answer = alert(recipient, "Let the presence use your body briefly?", "Borrow Body", "Accept", "Refuse")
	if(answer != "Accept" || QDELETED(src) || recipient != host || recipient.client != recipient_client || !client || controlling || contest_active || host.stat != CONSCIOUS || world.time < borrow_ready)
		return
	if(blank_blocks_power(recipient))
		return
	borrow_ready = world.time + 5 MINUTES
	borrow_ends = world.time + (20 + control) SECONDS
	host_brain = new(src)
	host_brain.SetName(host.name)
	host_brain.real_name = host.real_name
	host_brain.computer_id = host.computer_id
	host_brain.lastKnownIP = host.lastKnownIP
	host_brain.ckey = host.ckey
	host.computer_id = computer_id
	host.lastKnownIP = lastKnownIP
	host.ckey = ckey
	controlling = TRUE
	host.verbs += /mob/living/carbon/proc/release_control
	to_chat(host, SPAN_DANGER("Your host yields."))

/mob/living/simple_animal/borer/proc/unlock_takeover()
	verbs += /mob/living/simple_animal/borer/proc/take_body
	to_chat(src, SPAN_DANGER("You can now attempt to take this body permanently."))

/mob/living/simple_animal/borer/proc/take_body()
	set name = "TAKE CONTROL"
	set category = "Psyker"
	if(!host?.client || host.stat == DEAD || controlling || contest_active || offer_pending || world.time < takeover_ready)
		return
	var/warning = control >= 100 ? "Your host cannot resist. Take the body permanently?" : "Your control is [control]/100. Your host can fight back, and you will be banished if you lose. Attempt takeover?"
	if(alert(src, warning, "Take Control", "Proceed", "Cancel") != "Proceed")
		return
	if(QDELETED(src) || !client || !host?.client || host.stat == DEAD || controlling || contest_active || offer_pending)
		return
	if(blank_blocks_power(host))
		return
	if(control >= 100)
		claim_body()
		return

	contest_active = TRUE
	witnesses = list()
	votes = list()
	host.daemon_contest_unconscious = TRUE
	host.set_stat(UNCONSCIOUS)
	host.add_client_color(/datum/client_color/daemon_contest)
	contest_message("You feel another will pressing against yours.")
	for(var/mob/observer/ghost/G in GLOB.player_list)
		to_chat(G, SPAN_DANGER(FONT_LARGE("A daemon is trying to take its host. <a href='byond://?src=\ref[src];witness=1'>Watch the struggle</a>.")))
	addtimer(new Callback(src, PROC_REF(open_contest_voting)), 60 SECONDS)

/mob/living/simple_animal/borer/proc/contest_message(message)
	var/formatted = SPAN_DANGER(FONT_LARGE(message))
	to_chat(src, formatted)
	to_chat(host, formatted)
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(G.ckey in witnesses)
			to_chat(G, formatted)

/mob/living/simple_animal/borer/proc/contest_say(mob/speaker, message)
	if(!speaker.client || (speaker.client.prefs.muted & MUTE_IC))
		return
	var/next_speech = speaker == src ? contest_speech_ready : host_speech_ready
	if(world.time < next_speech)
		return
	message = sanitize(message)
	if(!message)
		return
	if(speaker == src)
		contest_speech_ready = world.time + 1 SECOND
	else
		host_speech_ready = world.time + 1 SECOND
	var/label = speaker == src ? "Daemon" : host.real_name
	log_say("[key_name(speaker)] (possession contest): [message]")
	contest_message("[label]: [message]")

/mob/living/simple_animal/borer/Topic(href, list/href_list)
	if(!contest_active || !isghost(usr) || !usr.client)
		return ..()
	var/mob/observer/ghost/witness = usr
	if(href_list["witness"])
		witnesses |= witness.ckey
		witness.start_following(host)
		to_chat(witness, SPAN_DANGER("The host and daemon cannot hear you."))
		if(contest_voting)
			send_contest_vote(witness)
		return TRUE
	if(contest_voting && (witness.ckey in witnesses) && !votes[witness.ckey])
		switch(href_list["favor"])
			if("host")
				votes[witness.ckey] = -1
			if("daemon")
				votes[witness.ckey] = 1
			else
				return ..()
		to_chat(witness, SPAN_NOTICE("Vote recorded."))
		return TRUE
	return ..()

/mob/living/simple_animal/borer/proc/open_contest_voting()
	if(!contest_active || !host || host.stat == DEAD)
		return
	contest_voting = TRUE
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(G.ckey in witnesses)
			send_contest_vote(G)
	addtimer(new Callback(src, PROC_REF(resolve_contest)), 30 SECONDS)

/mob/living/simple_animal/borer/proc/send_contest_vote(mob/observer/ghost/G)
	to_chat(G, SPAN_DANGER(FONT_LARGE("Vote for <a href='byond://?src=\ref[src];favor=host'>the host</a> or <a href='byond://?src=\ref[src];favor=daemon'>the daemon</a>.")))

/mob/living/simple_animal/borer/proc/resolve_contest()
	if(!contest_active || !host || host.stat == DEAD)
		return
	var/favor = 0
	for(var/voter in votes)
		favor += votes[voter]
	control = clamp(control + favor * 5, 0, 100)
	stop_contest()
	if(control > 50 && client)
		claim_body()
		return

	host.exorcise_daemon()

/// Banish an inhabiting daemon. A rite can call this once its own conditions are satisfied.
/mob/living/carbon/human/proc/exorcise_daemon(announcement)
	var/mob/living/simple_animal/borer/daemon = has_brain_worms()
	if(stat == DEAD || QDELETED(daemon) || daemon.host != src)
		return FALSE

	var/turf/location = get_turf(src)
	if(!announcement)
		announcement = "A daemon is torn from [real_name]!"
	daemon.end_possession("You are banished from your host.")
	to_world(SPAN_DANGER(FONT_HUGE(announcement)))
	if(location)
		new /obj/effect/daemon_banishment(location)
	return TRUE

/mob/living/simple_animal/borer/proc/stop_contest()
	if(!contest_active)
		return
	contest_active = FALSE
	contest_voting = FALSE
	if(host)
		host.daemon_contest_unconscious = FALSE
		host.remove_client_color(/datum/client_color/daemon_contest)
	witnesses = null
	votes = null

/mob/living/simple_animal/borer/proc/claim_body()
	var/mob/living/carbon/human/body = host
	if(!body || body.stat == DEAD || !body.mind || !client || !mind)
		return
	stop_contest()
	var/mob/living/captive_brain/displaced/captive = new(body)
	captive.SetName(body.real_name)
	captive.real_name = body.real_name
	body.displaced_mind = captive
	SSnano.close_user_uis(body)
	body.mind.transfer_to(captive)
	body.status_flags &= ~PASSEMOTES
	host = null
	skillset.skills_transferable = FALSE
	mind.transfer_to(body)
	body.manifest_daemon_host(accepted_boons)
	body.verbs |= /mob/living/carbon/human/proc/speak_to_displaced_mind
	to_chat(body, SPAN_DANGER(FONT_HUGE("The body is yours.")))
	to_chat(body, SPAN_NOTICE("Use Speak to Host in the Psyker tab to answer them."))
	to_chat(captive, SPAN_DANGER("The daemon has your body. Use Say to speak to it."))
	qdel(src)

/obj/effect/daemon_banishment
	name = "banishment flames"
	icon = 'icons/effects/fire.dmi'
	icon_state = "3"
	color = "#ff2020"
	layer = FIRE_LAYER
	mouse_opacity = 0

/obj/effect/daemon_banishment/Initialize()
	. = ..()
	QDEL_IN(src, 3 SECONDS)
