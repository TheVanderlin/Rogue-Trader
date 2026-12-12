GLOBAL_LIST_INIT(daemon_host_boons, list("Void Breath", "Heal", "Regeneration", "Greater Health", "Fireball", "Red Lightning", "Strength", "Steel Skin"))

/mob/living/carbon/human
	var/obj/aura/daemon_hellfire/daemon_hellfire

/mob/living/carbon/human/daemon_host
	name = "Daemon Host"
	real_name = "Daemon Host"

/mob/living/carbon/human/daemon_host/Initialize(mapload)
	. = ..()
	fully_replace_character_name("Daemon Host")
	// Five accepted boons are enough to reach the Steel Skin multiplier cap.
	manifest_daemon_host(5)

/mob/living/carbon/human/daemon_host/roll_blank_trait()
	return

/mob/living/carbon/human/daemon_host/Login()
	. = ..()
	if(stat != DEAD && client && mind)
		GLOB.borers.add_antagonist(mind, do_not_equip = TRUE, do_not_announce = TRUE)

/singleton/trait/daemon_host
	name = "Daemon Host"
	description = "A daemon inhabits this body, shielding it from most incoming damage."

/mob/living/proc/daemon_host_damage_multiplier()
	return HasTrait(/singleton/trait/daemon_host) && !in_blank_field(src) ? 0.30 : 1

/mob/living/carbon/human/proc/manifest_daemon_host(accepted_boons = 0)
	if(HasTrait(/singleton/trait/daemon_host) || !GrantTrait(/singleton/trait/daemon_host, TRAIT_LEVEL_EXISTS, /datum/antagonist/borer))
		return

	visible_message(SPAN_DANGER("Hellfire engulfs [src] as the daemon manifests!"))
	burn_daemon_inventory()
	equip_to_slot_or_del(new /obj/item/clothing/under/color/red/daemon_skin(src), slot_w_uniform)
	equip_to_slot_or_del(new /obj/item/storage/belt/daemon_host(src), slot_belt)
	mob_size = min(MOB_HUGE, mob_size * 2)

	for(var/boon in GLOB.daemon_host_boons)
		learn_daemon_boon(boon)
	scale_daemon_skin(1 + min(accepted_boons, 5) * 0.2)
	buff_skill(list(
		SKILL_COMBAT = SKILL_LEGEND - get_skill_value(SKILL_COMBAT),
		SKILL_VIGOR = SKILL_MAX - get_skill_value(SKILL_VIGOR),
		SKILL_EVASION = SKILL_MAX - get_skill_value(SKILL_EVASION)))

	set_light(2, 0.7, "#ff2020")
	daemon_hellfire = new(src)

/obj/aura/daemon_hellfire
	name = "hellfire"
	icon = 'icons/effects/fire.dmi'
	icon_state = "3"
	color = "#ff3535"
	alpha = 185
	layer = FIRE_LAYER
	mouse_opacity = 0

/obj/aura/daemon_hellfire/aura_check_life()
	if(QDELETED(user) || user.stat == DEAD || !user.HasTrait(/singleton/trait/daemon_host) || !isturf(user.loc))
		return EMPTY_BITFIELD

	for(var/mob/living/nearby in view(1, user))
		if(nearby == user || nearby.stat == DEAD || !isturf(nearby.loc))
			continue
		nearby.apply_damage(5, DAMAGE_BURN, BP_CHEST, used_weapon = src, silent = TRUE)
	return EMPTY_BITFIELD

/mob/living/carbon/human/proc/burn_daemon_inventory()
	burn_daemon_items(src)
	if(length(worn_underwear))
		worn_underwear.Cut()
		update_underwear()

/// Delete the contents first so that storage and equipment cleanup cannot spill them onto the floor.
/proc/burn_daemon_items(atom/container)
	for(var/obj/item/item in container.contents.Copy())
		if(QDELETED(item) || isorgan(item))
			continue
		burn_daemon_items(item)
		qdel(item)

/mob/living/carbon/human/proc/daemon_can_equip(obj/item/item, slot)
	if(!HasTrait(/singleton/trait/daemon_host))
		return TRUE
	switch(slot)
		if(slot_l_hand, slot_r_hand, slot_handcuffed, slot_legcuffed)
			return TRUE
		if(slot_w_uniform)
			return istype(item, /obj/item/clothing/under/color/red/daemon_skin)
		if(slot_belt)
			return istype(item, /obj/item/storage/belt/daemon_host)
	return FALSE

/obj/item/clothing/under/color/red/daemon_skin
	name = "daemon skin"
	desc = "A layer of red Warp flesh fused to the host."
	color = "#ba3232"
	canremove = FALSE

/obj/item/clothing/under/color/red/daemon_skin/attempt_attach_accessory(obj/item/item, mob/user)
	return FALSE

/obj/item/storage/belt/daemon_host
	name = "belt of holding"
	desc = "A small belt fused to the daemon's skin."
	storage_slots = 3
	canremove = FALSE

/// Let the equip operation finish before its item is consumed by detonation.
/mob/living/carbon/human/proc/ignite_daemon_pickup(obj/item/item)
	if(QDELETED(item) || QDELETED(src))
		return
	item.ignite_daemon_target(src)

/obj
	var/last_daemon_ignition = -1

/obj/proc/ignite_daemon_target(mob/living/handler)
	if(QDELETED(src) || last_daemon_ignition == world.time)
		return
	last_daemon_ignition = world.time
	var/turf/impact = get_turf(src)
	if(!impact)
		return
	if(istype(src, /obj/item/grenade))
		var/obj/item/grenade/grenade = src
		grenade.detonate(handler)
		return
	if(istype(src, /obj/item/plastique))
		var/obj/item/plastique/charge = src
		charge.explode(impact)
		return
	if(istype(src, /obj/item/material/harpoon/bomb))
		var/obj/item/material/harpoon/bomb/harpoon = src
		if(!harpoon.spent)
			harpoon.harpoon_detonate()
		return
	if(istype(src, /obj/item/device/transfer_valve))
		var/obj/item/device/transfer_valve/valve = src
		if(!valve.valve_open && valve.tank_one && valve.tank_two)
			valve.armed = TRUE
			valve.toggle_valve()
		return
	if(istype(src, /obj/structure/mine))
		var/obj/structure/mine/mine = src
		if(!mine.activated)
			mine.activate(handler)
		return
	if(istype(src, /obj/structure/reagent_dispensers/fueltank))
		var/obj/structure/reagent_dispensers/fueltank/tank = src
		tank.explode()
		return
	if(istype(src, /obj/item/tank))
		var/obj/item/tank/tank = src
		if(tank.air_contents?.get_by_flag(XGM_GAS_FUEL))
			tank.air_contents.add_thermal_energy(15000)
			tank.air_contents.react()
			tank.check_status()
		return
	if(!length(reagents?.reagent_list))
		return
	var/fuel = 0
	for(var/datum/reagent/reagent in reagents.reagent_list.Copy())
		if(reagent.accelerant_quality > 0 && reagent.reagent_state == LIQUID)
			fuel += reagent.volume
			reagents.remove_reagent(reagent.type, reagent.volume)
	if(!fuel)
		return
	visible_message(SPAN_DANGER("The contents of [src] erupt in hellfire!"))
	impact.hotspot_expose(1000, 125)
	if(handler)
		handler.adjust_fire_stacks(clamp(fuel / 5, 1, 10))
		handler.IgniteMob()

/proc/ignite_hellfire_impact(turf/impact, atom/target)
	if(!impact)
		return
	for(var/obj/object in impact.contents.Copy())
		if(!istype(object, /obj/item/projectile))
			object.ignite_daemon_target()
	if(isobj(target) && target.loc != impact)
		var/obj/struck = target
		struck.ignite_daemon_target()
	if(isliving(target))
		var/mob/living/victim = target
		for(var/obj/item/item in victim.get_equipped_items(TRUE))
			item.ignite_daemon_target(victim)
