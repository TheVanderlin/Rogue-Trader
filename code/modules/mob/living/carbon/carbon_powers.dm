// Voluntarily return control to the host.
/mob/living/carbon/proc/release_control()

	set category = "Abilities"
	set name = "Release Control"
	set desc = "Release control of your host's body."

	var/mob/living/simple_animal/borer/B = has_brain_worms()

	if(B && B.host_brain)
		to_chat(src, SPAN_DANGER("You release control of [B.host_brain]'s body."))

		B.release_host_control()

/**
 *  Attempt to devour victim
 *
 *  Returns TRUE on success, FALSE on failure
 */
/mob/living/carbon/proc/devour(atom/movable/victim)
	var/can_eat = can_devour(victim)
	if(!can_eat)
		return FALSE

	var/eat_speed = 100
	if(can_eat == DEVOUR_FAST)
		eat_speed = 30
	src.visible_message(SPAN_DANGER("\The [src] is attempting to devour \the [victim] whole!"))
	var/mob/target = victim
	if(isobj(victim))
		target = src
	if(!do_after(src, eat_speed, target, DO_PUBLIC_UNIQUE))
		return FALSE
	src.visible_message(SPAN_DANGER("\The [src] devours \the [victim] whole!"))
	if(ismob(victim))
		admin_attack_log(src, victim, "Devoured.", "Was devoured by.", "devoured")
	else
		src.drop_from_inventory(victim)
	move_to_stomach(victim)

	return TRUE

/mob/living/carbon/proc/move_to_stomach(atom/movable/victim)
	return
