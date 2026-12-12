/mob/living/simple_animal/borer/say(message)
	if(contest_active)
		return contest_say(src, message)

	message = sanitize(message)
	message = capitalize(message)

	if(!message)
		return

	if (stat == 2)
		return say_dead(message)

	if (stat)
		return

	if (src.client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, SPAN_WARNING("You cannot speak in IC (muted)."))
			return

	if(!host)
		to_chat(src, "You have no host to speak to.")
		return //No host, no audible speech.

	to_chat(src, "You whisper to [host]: \"[message]\"")
	to_chat(host, "A voice whispers in your head: \"[message]\"")

