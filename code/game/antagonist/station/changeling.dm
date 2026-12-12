GLOBAL_DATUM_INIT(genestealers, /datum/antagonist/genestealer, new)

/datum/antagonist/genestealer
	id = MODE_GENESTEALER
	role_text = "Genestealer"
	role_text_plural = "Genestealers"
	feedback_tag = "genestealer_objective"
	blacklisted_jobs = list(/datum/job/ai, /datum/job/cyborg)
	restricted_jobs = list(/datum/job/enforcer, /datum/job/enforcer_sergeant, /datum/job/guardsman, /datum/job/rogue_trader, /datum/job/guard_captain)
	welcome_text = "Use Communicate in the Genestealer tab to speak to the brood."
	flags = ANTAG_SUSPICIOUS | ANTAG_RANDSPAWN | ANTAG_VOTABLE
	antaghud_indicator = "hudchangeling"

	faction = "tyranids"
	var/list/converting_hosts = list()
	var/patriarch_created = FALSE
	var/patriarch_dead = FALSE

/datum/antagonist/genestealer/get_welcome_text(mob/recipient)
	var/intro = recipient?.is_purestrain() ? "You are a Purestrain. Establish and defend the brood." : "You serve the Broodmind. Keep your cover."
	return "[intro] [welcome_text]"

/datum/antagonist/genestealer/get_special_objective_text(datum/mind/player)
	var/datum/genestealer/G = player.genestealer
	if(!G)
		return
	if(player.current?.is_purestrain())
		return "<br><b>[player.current.is_patriarch() ? "Patriarch" : "Purestrain"]:</b> [html_encode(player.current?.real_name || player.name)]<br><b>Hosts converted:</b> [length(G.infected_hosts)]"
	return "<br><b>Hybrid / Brood Brother:</b> [html_encode(player.current?.real_name || player.name)]<br><b>Purestrain potential:</b> [G.purestrain_eligible ? "Eligible" : "Ineligible"]"

/datum/antagonist/genestealer/update_antag_mob(datum/mind/player)
	..()
	player.current.make_genestealer()

/datum/antagonist/genestealer/remove_antagonist(datum/mind/player, show_message, implanted)
	. = ..()
	if(. && player && player.current)
		player.current.remove_genestealer_powers()
		player.current.verbs -= /datum/genestealer/proc/EvolutionMenu
		QDEL_NULL(player.genestealer)

/datum/antagonist/genestealer/create_objectives(datum/mind/genestealer)
	if(!..())
		return
	var/datum/objective/survive/O = new
	O.owner = genestealer
	genestealer.objectives += O

/datum/antagonist/genestealer/can_become_antag(datum/mind/player, ignore_role, converting = FALSE)
	if(!player || (istype(player.assigned_job, /datum/job/submap) && !converting && !(player in converting_hosts)) || !..())
		return FALSE
	if(ishuman(player.current))
		var/mob/living/carbon/human/H = player.current
		if(H.is_purestrain())
			return TRUE
		if(!istype(H.species, /datum/species/human) || H.isSynthetic() || H.isFBP() || (H.species.species_flags & SPECIES_FLAG_NO_SCAN))
			return FALSE
		return TRUE
	if(isnewplayer(player.current) && player.current.client?.prefs)
		var/datum/species/S = all_species[player.current.client.prefs.species]
		return istype(S, /datum/species/human) && !(S.species_flags & SPECIES_FLAG_NO_SCAN) && player.current.client.prefs.organ_data[BP_CHEST] != "cyborg"
	return FALSE

/datum/antagonist/genestealer/proc/convert_host(datum/mind/player)
	if(!can_become_antag(player, TRUE, TRUE))
		return FALSE
	converting_hosts |= player
	. = add_antagonist(player, ignore_role = TRUE, do_not_equip = TRUE, do_not_announce = TRUE, preserve_appearance = TRUE)
	converting_hosts -= player
