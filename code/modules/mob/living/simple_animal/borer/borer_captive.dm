/mob/living/captive_brain
	name = "host brain"
	real_name = "host brain"
	universal_understand = TRUE

	meat_type = null
	meat_amount = 0
	skin_material = null
	skin_amount = 0
	bone_material = null
	bone_amount = 0

/mob/living/captive_brain/say(message)

	if (src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, SPAN_WARNING("You cannot speak in IC (muted)."))
			return

	if(istype(src.loc,/mob/living/simple_animal/borer))

		message = sanitize(message)
		if (!message)
			return
		log_say("[key_name(src)] : [message]")
		if (stat == 2)
			return say_dead(message)

		var/mob/living/simple_animal/borer/B = src.loc
		to_chat(src, "You whisper silently, \"[message]\"")
		to_chat(B.host, "The captive mind of [src] whispers, \"[message]\"")



/mob/living/captive_brain/displaced
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	density = FALSE
	status_flags = GODMODE

/mob/living/captive_brain/displaced/Login()
	. = ..()
	verbs.Cut()
	verbs += list(/mob/verb/say_verb, /mob/verb/say_wrapper, /mob/living/verb/ghost)

/mob/living/captive_brain/displaced/Move()
	return FALSE

/mob/living/captive_brain/displaced/ClickOn(atom/target, params)
	return

/mob/living/captive_brain/displaced/say(message)
	var/mob/living/carbon/human/body = loc
	if(!client || stat == DEAD || !istype(body) || body.stat == DEAD || body.displaced_mind != src)
		return
	if(client.prefs.muted & MUTE_IC)
		to_chat(src, SPAN_WARNING("You cannot speak in IC (muted)."))
		return
	message = sanitize(message)
	if(!message)
		return

	log_say("[key_name(src)] (displaced host): [message]")
	to_chat(src, "You whisper to the daemon: \"[message]\"")
	to_chat(body, "You hear [real_name] in your head: \"[message]\"")

/mob/living/captive_brain/displaced/Destroy()
	if(key)
		ghostize(FALSE)
	return ..()

/mob/living/carbon/human/var/mob/living/captive_brain/displaced/displaced_mind

/mob/living/carbon/human/proc/speak_to_displaced_mind(message as text)
	set name = "Speak to Host"
	set category = "Psyker"

	if(stat != CONSCIOUS || !client || !HasTrait(/singleton/trait/daemon_host) || QDELETED(displaced_mind) || displaced_mind.loc != src)
		return
	if(client.prefs.muted & MUTE_IC)
		to_chat(src, SPAN_WARNING("You cannot speak in IC (muted)."))
		return
	message = sanitize(message)
	if(!message)
		return

	log_say("[key_name(src)] (daemon to host): [message]")
	to_chat(src, "You whisper to [displaced_mind.real_name]: \"[message]\"")
	to_chat(displaced_mind, "The daemon whispers: \"[message]\"")

/mob/living/carbon/human/proc/end_displaced_possession()
	var/mob/living/captive_brain/displaced/captive = displaced_mind
	if(!captive)
		return
	displaced_mind = null
	verbs -= /mob/living/carbon/human/proc/speak_to_displaced_mind
	if(!QDELETED(captive))
		captive.death(FALSE, "no message", "Your body is dead.")
		qdel(captive)

