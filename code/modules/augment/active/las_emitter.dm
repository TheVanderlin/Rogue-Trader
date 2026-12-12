/obj/item/organ/internal/augment/active/las_emitter
	name = "las emitter"
	desc = "An implanted optical las emitter."
	icon_state = "eye"
	parent_organ = BP_HEAD
	organ_tag = "head_aug"
	augment_slots = AUGMENT_HEAD
	action_button_name = null
	default_action_type = /datum/action/item_action/organ/augment/las_emitter
	var/energy_cost = 24
	var/shot_delay = 8 SECONDS
	var/beam_damage = 132
	var/next_shot = 0

/obj/item/organ/internal/augment/active/las_emitter/datasmith
	name = "light las emitter"
	energy_cost = 20
	shot_delay = 6 SECONDS
	beam_damage = 116

/obj/item/organ/internal/augment/active/las_emitter/onInstall()
	..()
	action_button_name = "Discharge Las Beam"
	var/obj/aura/techpriest/A = locate() in owner.auras
	if(!A)
		A = new(owner)
		A.techpriest_energy = 0
	owner.handle_actions()
	owner.update_action_buttons()

/obj/item/organ/internal/augment/active/las_emitter/onRemove()
	if(owner)
		owner.RemoveClickHandler(/datum/click_handler/las_emitter)
		if(!istype(owner.species, /datum/species/human/techpriest))
			var/obj/aura/techpriest/A = locate() in owner.auras
			qdel(A)
	action_button_name = null
	QDEL_NULL(action)
	..()

/obj/item/organ/internal/augment/active/las_emitter/Destroy()
	if(owner && !QDELETED(owner))
		onRemove()
	return ..()

/obj/item/organ/internal/augment/active/las_emitter/activate()
	if(!owner || !can_activate())
		return
	if(istype(owner.GetClickHandler(), /datum/click_handler/las_emitter))
		owner.RemoveClickHandler(/datum/click_handler/las_emitter)
	else
		owner.PushClickHandler(/datum/click_handler/las_emitter)

/obj/item/organ/internal/augment/active/las_emitter/proc/fire(atom/target)
	if(!owner || !can_activate() || !target || QDELETED(target) || target == owner || !(target in view(7, owner)))
		return
	var/obj/aura/techpriest/A = locate() in owner.auras
	if(!A || world.time < next_shot || A.techpriest_energy < energy_cost)
		return
	A.techpriest_energy -= energy_cost
	next_shot = world.time + shot_delay
	var/obj/item/projectile/beam/heavylaser/P = new(get_turf(owner))
	P.damage = beam_damage
	P.shot_from = name
	owner.face_atom(target)
	playsound(owner, P.fire_sound, 50, TRUE)
	P.launch_from_mob(target, owner, owner.zone_sel.selecting)

/datum/action/item_action/organ/augment/las_emitter
	action_type = AB_ITEM
	button_icon = 'icons/obj/action_buttons/actions.dmi'

/datum/action/item_action/organ/augment/las_emitter/CheckRemoval(mob/living/user)
	var/obj/item/organ/internal/augment/active/las_emitter/E = target
	var/mob/living/carbon/human/H = user
	return !istype(H) || !istype(E) || E.owner != H || !(E in H.internal_organs)

/datum/click_handler/las_emitter
	flags = CLICK_HANDLER_REMOVE_ON_MOB_LOGOUT | CLICK_HANDLER_REMOVE_IF_NOT_TOP
	var/obj/item/organ/internal/augment/active/las_emitter/emitter

/datum/click_handler/las_emitter/Enter()
	var/mob/living/carbon/human/H = user
	if(istype(H))
		emitter = locate() in H.internal_organs
	if(emitter?.action)
		emitter.action.background_icon_state = "bg_spell"
		emitter.action.button?.UpdateIcon()

/datum/click_handler/las_emitter/Exit()
	if(emitter?.action)
		emitter.action.background_icon_state = "bg_default"
		emitter.action.button?.UpdateIcon()
	emitter = null

/datum/click_handler/las_emitter/OnClick(atom/A, params)
	var/list/modifiers = params2list(params)
	if(A == user || modifiers["right"] || modifiers["middle"] || modifiers["shift"] || modifiers["ctrl"] || modifiers["alt"])
		user.ClickOn(A, params)
		return
	if(!emitter || QDELETED(emitter) || emitter.owner != user)
		user.RemoveClickHandler(src)
		return
	emitter.fire(A)
