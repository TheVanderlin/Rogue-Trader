/mob/living/carbon/human
	var/list/daemon_boons
	var/daemon_health_bonus = 0
	var/weakref/daemon_fortified_brain
	var/weakref/daemon_strength_buff
	var/daemon_contest_unconscious = FALSE
	var/daemon_breath_until
	var/daemon_breath_ready
	var/daemon_regen_ready
	var/daemon_regen_until
	var/daemon_regen_processed
	var/daemon_regen_total
	var/daemon_fireball_ready
	var/daemon_lightning_ready
	var/datum/extension/armor/steel_skin/daemon_skin

/datum/extension/armor/steel_skin

/mob/living/carbon/human/proc/learn_daemon_boon(boon, armor_multiplier = 1)
	if(boon in daemon_boons)
		return FALSE
	LAZYADD(daemon_boons, boon)
	warp_sensitivity += 2
	switch(boon)
		if("Heal")
			heal_daemon_damage(maxhealth * 0.3)
		if("Void Breath")
			verbs += /mob/living/carbon/human/proc/daemon_void_breath
		if("Regeneration")
			verbs += /mob/living/carbon/human/proc/daemon_regeneration
		if("Greater Health")
			daemon_health_bonus = round(maxhealth * 0.25)
			maxhealth += daemon_health_bonus
			var/obj/item/organ/internal/brain/brain = internal_organs_by_name[BP_BRAIN]
			if(brain)
				daemon_fortified_brain = weakref(brain)
				brain.set_max_damage(brain.max_damage + daemon_health_bonus)
			updatehealth()
		if("Fireball")
			verbs += /mob/living/carbon/human/proc/daemon_fireball
		if("Red Lightning")
			verbs += /mob/living/carbon/human/proc/daemon_lightning
		if("Strength")
			daemon_strength_buff = weakref(buff_skill(list(SKILL_COMBAT = 1, SKILL_VIGOR = 1)))
		if("Steel Skin")
			daemon_skin = new(src, list(melee = ARMOR_MELEE_PRIMAL, bullet = ARMOR_BALLISTIC_BASIC, laser = ARMOR_LASER_PRIMAL, energy = ARMOR_ENERGY_SMALL))
			scale_daemon_skin(armor_multiplier)
	return TRUE

/mob/living/carbon/human/proc/revoke_daemon_boons()
	if(!length(daemon_boons))
		return

	// Keep the record of the one-time heal. Its healing and the Warp sensitivity already gained persist.
	daemon_boons = ("Heal" in daemon_boons) ? list("Heal") : null
	verbs -= list(
		/mob/living/carbon/human/proc/daemon_void_breath,
		/mob/living/carbon/human/proc/daemon_regeneration,
		/mob/living/carbon/human/proc/daemon_fireball,
		/mob/living/carbon/human/proc/daemon_lightning)
	daemon_breath_until = 0
	daemon_breath_ready = 0
	daemon_regen_until = 0
	daemon_regen_ready = 0
	daemon_regen_processed = 0
	daemon_regen_total = 0
	daemon_fireball_ready = 0
	daemon_lightning_ready = 0

	var/datum/skill_buff/strength = daemon_strength_buff?.resolve()
	daemon_strength_buff = null
	if(!QDELETED(strength))
		strength.remove()
	QDEL_NULL(daemon_skin)

	if(daemon_health_bonus)
		var/bonus = daemon_health_bonus
		daemon_health_bonus = 0
		maxhealth = max(1, maxhealth - bonus)
		var/obj/item/organ/internal/brain/brain = daemon_fortified_brain?.resolve()
		daemon_fortified_brain = null
		if(!QDELETED(brain))
			brain.set_max_damage(max(1, brain.max_damage - bonus))
		updatehealth()
		SET_BIT(hud_updateflag, HEALTH_HUD)

/mob/living/carbon/human/proc/scale_daemon_skin(multiplier)
	daemon_skin.armor_values = list(
		melee = round(ARMOR_MELEE_PRIMAL * multiplier),
		bullet = round(ARMOR_BALLISTIC_BASIC * multiplier),
		laser = round(ARMOR_LASER_PRIMAL * multiplier),
		energy = round(ARMOR_ENERGY_SMALL * multiplier))

/mob/living/carbon/human/proc/heal_daemon_damage(amount)
	var/brain_damage = min(getBrainLoss(), amount)
	if(brain_damage > 0)
		adjustBrainLoss(-brain_damage)
	var/brute = getBruteLoss()
	var/burn = getFireLoss()
	var/physical = min(brute + burn, amount - brain_damage)
	if(physical > 0)
		heal_overall_damage(physical * brute / (brute + burn), physical * burn / (brute + burn))

/mob/living/carbon/human/proc/daemon_void_breath()
	set name = "Void Breath"
	set category = "Psyker"
	if(!("Void Breath" in daemon_boons))
		return
	if(world.time < daemon_breath_until)
		daemon_breath_until = 0
		to_chat(src, SPAN_NOTICE("You release your hold on the Warp."))
		return
	if(stat != CONSCIOUS || world.time < daemon_breath_ready)
		to_chat(src, SPAN_WARNING("You cannot invoke Void Breath yet."))
		return
	if(blank_blocks_power())
		return
	daemon_breath_until = world.time + 2 MINUTES
	daemon_breath_ready = world.time + 5 MINUTES
	to_chat(src, SPAN_NOTICE("The Warp sustains your breath."))

/mob/living/carbon/human/proc/daemon_regeneration()
	set name = "Regeneration"
	set category = "Psyker"
	if(!("Regeneration" in daemon_boons))
		return
	if(stat != CONSCIOUS || world.time < daemon_regen_ready)
		to_chat(src, SPAN_WARNING("You cannot invoke Regeneration yet."))
		return
	if(blank_blocks_power())
		return
	daemon_regen_processed = world.time
	daemon_regen_until = world.time + 5 MINUTES
	daemon_regen_ready = world.time + 10 MINUTES
	daemon_regen_total = maxhealth * 0.4
	to_chat(src, SPAN_NOTICE("Your wounds begin knitting together."))

/mob/living/carbon/human/proc/process_daemon_regeneration()
	if(!daemon_regen_until)
		return
	var/end_time = min(daemon_regen_until, world.time)
	heal_daemon_damage(daemon_regen_total * (end_time - daemon_regen_processed) / (5 MINUTES))
	daemon_regen_processed = end_time
	if(end_time == daemon_regen_until)
		daemon_regen_until = 0

/mob/living/carbon/human/proc/daemon_fireball(atom/target as mob|obj|turf in view(12))
	set name = "Fireball"
	set category = "Psyker"
	if(!("Fireball" in daemon_boons))
		return
	if(stat != CONSCIOUS || world.time < daemon_fireball_ready || get_turf(target) == get_turf(src))
		return
	if(blank_blocks_power(target))
		return
	daemon_fireball_ready = world.time + 45 SECONDS
	var/obj/item/projectile/daemon_fireball/shot = new(get_turf(src))
	shot.firer = src
	shot.launch(target, BP_CHEST)

/mob/living/carbon/human/proc/daemon_lightning(atom/target as mob|obj|turf in view(12))
	set name = "Red Lightning"
	set category = "Psyker"
	if(!("Red Lightning" in daemon_boons))
		return
	if(stat != CONSCIOUS || world.time < daemon_lightning_ready || get_turf(target) == get_turf(src))
		return
	if(blank_blocks_power(target))
		return
	daemon_lightning_ready = world.time + 60 SECONDS
	var/obj/item/projectile/daemon_fireball/lightning/shot = new(get_turf(src))
	shot.firer = src
	shot.launch(target, BP_CHEST)

/obj/item/projectile/daemon_fireball
	name = "warp fireball"
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "fireball"
	color = "#ff2929"
	damage = 0
	damage_type = DAMAGE_BURN
	damage_flags = DAMAGE_FLAG_LASER
	armor_penetration = 25
	hitchance_mod = 35
	distance_falloff = 0
	life_span = 13
	nodamage = TRUE
	var/lightning = FALSE

/obj/item/projectile/daemon_fireball/on_hit(atom/target, blocked, def_zone)
	if(ishuman(target))
		var/mob/living/carbon/human/victim = target
		var/powered = victim.wears_daemon_protective_armor()
		victim.take_overall_damage(0, powered ? 40 : 90, used_weapon = name)
		if(!powered)
			if(!lightning)
				victim.adjustHalLoss(max(0, victim.species.total_health + victim.daemon_health_bonus - victim.get_shock()))
				victim.Paralyse(25)
			else
				var/vigor = clamp(victim.get_skill_value(SKILL_VIGOR), SKILL_MIN, SKILL_MAX)
				var/resist_chance = 10 + 50 * (vigor - SKILL_MIN) / (SKILL_MAX - SKILL_MIN)
				resist_chance += victim.mob_size >= MOB_HUGE ? 20 : victim.mob_size >= MOB_LARGE ? 10 : 0
				if(!prob(resist_chance))
					victim.adjustHalLoss(max(0, victim.species.total_health + victim.daemon_health_bonus - victim.get_shock()))
					victim.Paralyse(50)
	else if(isliving(target))
		var/mob/living/victim = target
		victim.apply_damage(50, DAMAGE_BURN, def_zone)
	return TRUE

/obj/item/projectile/daemon_fireball/on_impact(atom/target)
	var/turf/impact = get_turf(target)
	if(istype(target, /turf/simulated/wall))
		var/turf/simulated/wall/wall = target
		wall.damage_health(95, DAMAGE_BURN, DAMAGE_FLAG_LASER)
	if(!impact)
		return
	var/turf/origin = get_turf(src)
	if(!origin || origin.density)
		origin = impact
	launch_hellfire_burst(origin, firer, target, impact)

/proc/launch_hellfire_burst(turf/origin, mob/firer, atom/direct_hit, turf/impact)
	if(!origin)
		return
	ignite_hellfire_impact(impact || origin, QDELETED(direct_hit) ? null : direct_hit)
	var/turf/aim = get_step(origin, EAST)
	if(!aim)
		aim = get_step(origin, WEST)
	if(!aim)
		return
	var/list/hit = list()
	if(isliving(direct_hit))
		hit += direct_hit
	for(var/angle = 0, angle < 360, angle += 15)
		var/obj/item/projectile/daemon_fragment/fragment = new(origin)
		fragment.firer = firer
		fragment.hit = hit
		fragment.launch(aim, BP_CHEST, 0, 0, angle)

/obj/item/projectile/daemon_fireball/lightning
	name = "red lightning"
	icon_state = "stun"
	hitscan = TRUE
	tracer_type = /obj/projectile/laser/tracer
	lightning = TRUE

/obj/item/projectile/daemon_fragment
	name = "hellfire fragment"
	icon_state = "laser"
	color = "#ff452c"
	damage = 0
	damage_type = DAMAGE_BURN
	damage_flags = DAMAGE_FLAG_LASER
	life_span = 4
	nodamage = TRUE
	var/list/hit

/obj/item/projectile/daemon_fragment/on_hit(atom/target, blocked, def_zone)
	if(!isliving(target) || target in hit)
		return FALSE
	hit += target
	var/mob/living/victim = target
	if(ishuman(victim))
		var/mob/living/carbon/human/human = victim
		human.take_overall_damage(0, human.wears_daemon_protective_armor() ? 15 : 30, used_weapon = name)
	else
		victim.apply_damage(25, DAMAGE_BURN, def_zone)
	return TRUE

/obj/item/projectile/daemon_fragment/on_impact(atom/target)
	if(istype(target, /turf/simulated/wall))
		var/turf/simulated/wall/wall = target
		wall.damage_health(45, DAMAGE_BURN, DAMAGE_FLAG_LASER)
	ignite_hellfire_impact(get_turf(target), target)

/mob/living/carbon/human/proc/wears_daemon_protective_armor()
	if(istype(wear_suit, /obj/item/clothing/suit/armor/astartes) && !istype(wear_suit, /obj/item/clothing/suit/armor/astartes/scout))
		return TRUE
	var/datum/extension/armor/armor = wear_suit ? get_extension(wear_suit, /datum/extension/armor) : null
	return armor?.armor_values["laser"] >= ARMOR_LASER_POWER_ARMOUR
