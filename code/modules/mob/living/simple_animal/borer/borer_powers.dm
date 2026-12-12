/mob/living/simple_animal/borer/proc/can_use_borer_ability()
	if(!host || host.stat == DEAD || controlling || stat)
		return FALSE
	if(docile)
		to_chat(src, SPAN_NOTICE("You are too docile to perform this action."))
		return FALSE
	return TRUE
