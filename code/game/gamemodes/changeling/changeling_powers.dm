var/global/list/possible_genestealer_IDs = list("Alpha","Beta","Gamma","Delta","Epsilon","Zeta","Eta","Theta","Iota","Kappa","Lambda","Mu","Nu","Xi","Omicron","Pi","Rho","Sigma","Tau","Upsilon","Phi","Chi","Psi","Omega")

/datum/genestealer // Stores genestealer powers and chemical reserves.
	var/list/datum/absorbed_dna/absorbed_dna = list()
	var/list/absorbed_languages = list()
	var/absorbedcount = 0
	var/physical_absorptions = 0
	var/chem_charges = 20
	var/chem_recharge_rate = 0.5
	var/chem_storage = 45
	var/sting_range = 1
	var/has_named_self = FALSE
	var/geneticdamage = 0
	var/isabsorbing = 0
	var/geneticpoints = 0
	var/purestrain_initialized = FALSE
	var/purestrain_eligible = FALSE
	var/list/infected_hosts = list()
	var/next_conversion = 0
	var/next_announcement = 0
	var/purchasedpowers = list()
	var/mimicing = ""
	var/mob/camouflaged_body
	var/next_camouflage_drain = 0
	var/next_mimicry_drain = 0
	var/next_hypnotic_gaze = 0
	var/regenerating = FALSE

/datum/genestealer/New()
	..()
	purestrain_eligible = prob(50)

/datum/genestealer/Destroy()
	stop_camouflage()
	purchasedpowers = null
	absorbed_languages.Cut()
	absorbed_dna.Cut()
	infected_hosts.Cut()
	. = ..()

/datum/genestealer/proc/regenerate(purestrain)
	if (camouflaged_body && world.time >= next_camouflage_drain)
		chem_charges = max(0, chem_charges - 1)
		next_camouflage_drain = world.time + 4 SECONDS
	if (camouflaged_body && chem_charges <= 0)
		to_chat(camouflaged_body, SPAN_NOTICE("Our camouflage fades as our chemicals run out."))
		stop_camouflage()
	if (mimicing)
		if (world.time >= next_mimicry_drain)
			chem_charges = max(0, chem_charges - 1)
			next_mimicry_drain = world.time + 4 SECONDS
	else
		chem_charges = min(max(0, chem_charges + (purestrain ? chem_recharge_rate : 0.25)), chem_storage)
	geneticdamage = max(0, geneticdamage - 1)

/datum/genestealer/proc/stop_camouflage()
	if (!camouflaged_body)
		return
	camouflaged_body.digitalcamo = max(0, camouflaged_body.digitalcamo - 1)
	camouflaged_body = null

/datum/genestealer/proc/absorption_modifier(base_modifier, reduction_per_absorption)
	if (base_modifier <= 0)
		return base_modifier
	return max(base_modifier * 0.5, base_modifier - physical_absorptions * reduction_per_absorption)

/datum/genestealer/proc/GetDNA(dna_owner)
	for(var/datum/absorbed_dna/DNA in absorbed_dna)
		if(dna_owner == DNA.name)
			return DNA

/mob/proc/absorbDNA(datum/absorbed_dna/newDNA)
	var/datum/genestealer/genestealer = null
	if(src.mind && src.mind.genestealer)
		genestealer = src.mind.genestealer
	if(!genestealer)
		return

	for(var/language in newDNA.languages)
		genestealer.absorbed_languages |= language

	genestealer_update_languages(genestealer.absorbed_languages)

	if(!genestealer.GetDNA(newDNA.name)) // Don't duplicate - I wonder if it's possible for it to still be a different DNA? DNA code could use a rewrite
		genestealer.absorbed_dna += newDNA

//Restores our verbs. It will only restore verbs allowed during lesser (monkey) form if we are not human
/mob/proc/make_genestealer()
	if(!mind || !ishuman(src))
		return FALSE
	if(!mind.genestealer)
		mind.genestealer = new /datum/genestealer
	var/datum/genestealer/G = mind.genestealer
	remove_genestealer_powers()
	if(!length(powerinstances))
		for(var/P in powers)
			powerinstances += new P()
	if(is_purestrain())
		if(!G.purestrain_initialized)
			G.purestrain_initialized = TRUE
			G.geneticpoints += 2
			G.chem_charges = G.chem_storage
		verbs += /datum/genestealer/proc/EvolutionMenu
		if(can_evolve_patriarch())
			verbs |= /mob/proc/genestealer_evolve_patriarch
		if(is_patriarch() && !GLOB.genestealers.patriarch_dead)
			verbs |= /mob/proc/genestealer_evolve_hybrid
			verbs |= /mob/proc/genestealer_announce
		if(!G.has_named_self)
			verbs += /mob/proc/genestealer_name_self
		languages = list()
		species_language = LANGUAGE_GENESTEALER
		add_language(LANGUAGE_GENESTEALER)
		var/mob/living/carbon/human/H = src
		H.set_default_language(all_languages[LANGUAGE_GENESTEALER])
	for(var/datum/power/genestealer/P in powerinstances)
		if(!P.isVerb)
			continue
		if(is_purestrain())
			if(P.purestrain_base || (P.purestrain_upgrade && P in G.purchasedpowers))
				verbs |= P.verbpath
		else if(P.hybrid_power)
			verbs |= P.verbpath
	return TRUE

/mob/proc/remove_genestealer_powers()
	if(!mind?.genestealer)
		return
	mind.genestealer.stop_camouflage()
	mind.genestealer.mimicing = ""
	verbs -= /datum/genestealer/proc/EvolutionMenu
	verbs -= /mob/proc/genestealer_name_self
	verbs -= /mob/proc/genestealer_evolve_patriarch
	verbs -= /mob/proc/genestealer_evolve_hybrid
	verbs -= /mob/proc/genestealer_announce
	for(var/datum/power/genestealer/P in powerinstances)
		if(P.isVerb)
			verbs -= P.verbpath

//Helper proc. Does all the checks and stuff for us to avoid copypasta
/mob/proc/genestealer_power(required_chems=0, required_dna=0, max_genetic_damage=100, max_stat=0)

	if(!src.mind)		return
	if(!iscarbon(src))	return

	var/datum/genestealer/genestealer = src.mind.genestealer
	if(!genestealer)
		to_world_log("[src] attempted to use a genestealer power without a genestealer datum.")
		return

	if(src.stat > max_stat)
		to_chat(src, SPAN_WARNING("We are incapacitated."))
		return

	if(length(genestealer.absorbed_dna) < required_dna)
		to_chat(src, SPAN_WARNING("We require at least [required_dna] samples of compatible DNA."))
		return

	if(genestealer.chem_charges < required_chems)
		to_chat(src, SPAN_WARNING("We require at least [required_chems] units of chemicals to do that!"))
		return

	if(genestealer.geneticdamage > max_genetic_damage)
		to_chat(src, SPAN_WARNING("Our genomes are still reassembling. We need time to recover first."))
		return

	return genestealer


//Used to dump the languages from the genestealer datum into the actual mob.
/mob/proc/genestealer_update_languages(updated_languages)

	languages = list()
	for(var/language in updated_languages)
		languages += language


	return

//Absorbs the victim's DNA making them uncloneable. Requires a strong grip on the victim.
//Doesn't cost anything as it's the most basic ability.
/mob/proc/genestealer_absorb_dna()
	set category = "Genestealer"
	set name = "Absorb DNA"

	var/datum/genestealer/genestealer = genestealer_power(0,0,100)
	if(!genestealer)	return

	var/obj/item/grab/G = src.get_active_hand()
	if(!istype(G))
		to_chat(src, SPAN_WARNING("We must be grabbing a creature in our active hand to absorb them."))
		return

	var/mob/living/carbon/human/T = G.affecting
	if(!istype(T))
		to_chat(src, SPAN_WARNING("[T] is not compatible with our biology."))
		return

	if((T.species.species_flags & SPECIES_FLAG_NO_SCAN) || T.isSynthetic())
		to_chat(src, SPAN_WARNING("We cannot extract DNA from this creature!"))
		return

	if(MUTATION_HUSK in T.mutations)
		to_chat(src, SPAN_WARNING("This creature's DNA is ruined beyond useability!"))
		return

	if(!G.can_absorb())
		to_chat(src, SPAN_WARNING("We must have a tighter grip to absorb this creature."))
		return

	if(genestealer.isabsorbing)
		to_chat(src, SPAN_WARNING("We are already absorbing!"))
		return

	var/target_zone = zone_sel.selecting
	var/obj/item/organ/external/affecting = T.get_organ(target_zone)
	if (QDELETED(affecting))
		to_chat(src, SPAN_WARNING("They are missing that body part!"))
		return

	genestealer.isabsorbing = 1
	for(var/stage = 1, stage<=3, stage++)
		switch(stage)
			if(1)
				to_chat(src, SPAN_NOTICE("This creature is compatible. We must hold still..."))
			if(2)
				to_chat(src, SPAN_NOTICE("We extend a proboscis."))
				src.visible_message(SPAN_WARNING("[src] extends a proboscis!"))
			if(3)
				if (QDELETED(affecting) || T.get_organ(target_zone) != affecting)
					genestealer.isabsorbing = FALSE
					to_chat(src, SPAN_WARNING("That body part is no longer available."))
					return
				to_chat(src, SPAN_NOTICE("We stab [T] with the proboscis."))
				src.visible_message(SPAN_DANGER("[src] stabs [T] with the proboscis!"))
				to_chat(T, SPAN_DANGER("You feel a sharp stabbing pain!"))
				affecting.take_external_damage(39, 0, DAMAGE_FLAG_SHARP, "large organic needle")
		if (!do_after(src, 10 SECONDS, T, DO_PUBLIC_UNIQUE) || QDELETED(T) || mind?.genestealer != genestealer)
			to_chat(src, SPAN_WARNING("Our absorption of [T] has been interrupted!"))
			if (!QDELETED(genestealer))
				genestealer.isabsorbing = FALSE
			return

	to_chat(src, SPAN_NOTICE("We have absorbed [T]!"))
	src.visible_message(SPAN_DANGER("[src] sucks the fluids from [T]!"))
	to_chat(T, SPAN_DANGER("You have been absorbed by the genestealer!"))
	genestealer.chem_charges = min(genestealer.chem_storage, genestealer.chem_charges + 10)
	genestealer.geneticpoints += 2
	genestealer.physical_absorptions++
	to_chat(src, SPAN_WARNING("We feel slightly stronger..."))

	//Steal all of their languages!
	for(var/language in T.languages)
		if(!(language in genestealer.absorbed_languages))
			genestealer.absorbed_languages += language

	genestealer_update_languages(genestealer.absorbed_languages)

	var/datum/absorbed_dna/newDNA = new(T.real_name, T.dna, T.species.name, T.languages, T.pronouns)
	absorbDNA(newDNA)

	if(mind && T.mind)
		T.mind.CopyMemories(mind)

	if(T.mind && T.mind.genestealer)
		if(T.mind.genestealer.absorbed_dna)
			for(var/datum/absorbed_dna/dna_data in T.mind.genestealer.absorbed_dna)	//steal all their loot
				if(genestealer.GetDNA(dna_data.name))
					continue
				absorbDNA(dna_data)
				genestealer.absorbedcount++
			T.mind.genestealer.absorbed_dna.Cut(2)

		if(T.mind.genestealer.purchasedpowers)
			for(var/datum/power/genestealer/Tp in T.mind.genestealer.purchasedpowers)
				if(Tp in genestealer.purchasedpowers)
					continue
				else
					genestealer.purchasedpowers += Tp

					if(!Tp.isVerb)
						call(Tp.verbpath)()
					else
						src.make_genestealer()

		genestealer.chem_charges = min(genestealer.chem_storage, genestealer.chem_charges + T.mind.genestealer.chem_charges)
		genestealer.geneticpoints += T.mind.genestealer.geneticpoints
		T.mind.genestealer.chem_charges = 0
		T.mind.genestealer.geneticpoints = 0
		T.mind.genestealer.absorbedcount = 0

	genestealer.absorbedcount++
	genestealer.isabsorbing = 0

	T.death(0)
	T.ChangeToHusk()
	return 1


//Transform into a monkey.
/mob/proc/genestealer_lesser_form()
	set category = "Genestealer"
	set name = "Lesser Form (60)"

	var/datum/genestealer/genestealer = genestealer_power(60,0,0)
	if(!genestealer)	return

	if(src.has_brain_worms())
		to_chat(src, SPAN_WARNING("We cannot perform this ability at the present time!"))
		return

	var/mob/living/carbon/human/H = src

	if(!istype(H) || !H.species.primitive_form)
		to_chat(src, SPAN_WARNING("We cannot perform this ability in this form!"))
		return

	genestealer.chem_charges--
	H.visible_message(SPAN_WARNING("[H] transforms!"))
	genestealer.geneticdamage = 30
	to_chat(H, SPAN_WARNING("Our genes cry out!"))
	H = H.monkeyize()
	return 1

//Transform into a human
/mob/proc/genestealer_lesser_transform()
	set category = "Genestealer"
	set name = "Transform (60)"

	var/datum/genestealer/genestealer = genestealer_power(60,1,0)
	if(!genestealer)	return

	if(HAS_TRANSFORMATION_MOVEMENT_HANDLER(src))
		return

	var/list/names = list()
	for(var/datum/dna/DNA in genestealer.absorbed_dna)
		names += "[DNA.real_name]"

	var/S = input("Select the target DNA: ", "Target DNA", null) as null|anything in names
	if(!S)	return

	var/datum/dna/chosen_dna = genestealer.GetDNA(S)
	if(!chosen_dna)
		return

	var/mob/living/carbon/human/C = src

	genestealer.chem_charges--
	C.remove_genestealer_powers()
	C.visible_message(SPAN_WARNING("[C] transforms!"))
	C.dna = chosen_dna.Clone()

	var/list/implants = list()
	for (var/obj/item/implant/I in C) //Still preserving implants
		implants += I

	ADD_TRANSFORMATION_MOVEMENT_HANDLER(C)
	C.icon = null
	C.ClearOverlays()
	C.set_invisibility(INVISIBILITY_ABSTRACT)
	var/atom/movable/fake_overlay/animation = new /atom/movable/fake_overlay(src)
	animation.icon_state = "blank"
	animation.icon = 'icons/mob/mob.dmi'
	flick("monkey2h", animation)
	sleep(48)
	qdel(animation)

	for(var/obj/item/W in src)
		C.drop_from_inventory(W)

	var/mob/living/carbon/human/O = new /mob/living/carbon/human( src )
	if (C.dna.GetUIState(DNA_UI_GENDER))
		O.gender = FEMALE
	else
		O.gender = MALE
	O.dna = C.dna.Clone()
	C.dna = null
	O.real_name = chosen_dna.real_name

	for(var/obj/T in C)
		qdel(T)

	O.dropInto(C.loc)

	O.UpdateAppearance()
	domutcheck(O, null)
	O.setToxLoss(C.getToxLoss())
	O.adjustBruteLoss(C.getBruteLoss())
	O.setOxyLoss(C.getOxyLoss())
	O.adjustFireLoss(C.getFireLoss())
	O.set_stat(C.stat)
	for (var/obj/item/implant/I in implants)
		I.forceMove(O)
		I.implanted = O

	C.mind.transfer_to(O)
	O.make_genestealer()
	O.genestealer_update_languages(genestealer.absorbed_languages)
	qdel(C)
	return 1


//Fake our own death and fully heal. You will appear to be dead but regenerate fully after a short delay.
/mob/proc/genestealer_fakedeath()
	set category = "Genestealer"
	set name = "Regenerative Stasis (40)"

	var/datum/genestealer/genestealer = genestealer_power(40,1,100,DEAD)
	if(!genestealer)	return

	var/mob/living/carbon/C = src
	if(!C.stat && alert("Are we sure we wish to enter regenerative stasis? There is a small chance we may not revive...",,"Compliance","No") == "No")//Confirmation for living genestealers if they want to fake their death
		return
	to_chat(C, SPAN_NOTICE("We will attempt to regenerate our form."))
	C.status_flags |= FAKEDEATH		//play dead
	C.UpdateLyingBuckledAndVerbStatus()
	C.remove_genestealer_powers()

	C.emote("gasp")

	spawn(rand(800,1000))
		if(genestealer_power(40,1,100,DEAD) && prob(75))
			// charge the genestealer chemical cost for stasis
			genestealer.chem_charges -= 40

			to_chat(C, SPAN_NOTICE(FONT_GIANT("We are ready to rise.  Use the <b>Revive</b> verb when you are ready.")))
			C.verbs += /mob/proc/genestealer_revive
		else
			to_chat(C, SPAN_NOTICE(FONT_GIANT("Something is wrong! Our DNA mutants and convulses!")))
			spawn(100)
			C.gib()
	return 1

/mob/proc/genestealer_revive()
	set category = "Genestealer"
	set name = "Revive"

	var/mob/living/carbon/C = src
	// restore us to health
	C.revive()
	// remove our fake death flag
	C.status_flags &= ~(FAKEDEATH)
	// let us move again
	C.UpdateLyingBuckledAndVerbStatus()
	// re-add out genestealer powers
	C.make_genestealer()
	// sending display messages
	to_chat(C, SPAN_NOTICE("We have regenerated."))
	C.verbs -= /mob/proc/genestealer_revive


//Boosts the range of your next sting attack by 1
/mob/proc/genestealer_boost_range()
	set category = "Genestealer"
	set name = "Ranged Sting (20)"
	set desc="Your next sting ability can be used against targets 2 squares away."

	var/datum/genestealer/genestealer = genestealer_power(20,0,100)
	if(!genestealer)	return 0
	genestealer.chem_charges -= 20
	to_chat(src, SPAN_NOTICE("Your throat adjusts to launch the sting."))
	genestealer.sting_range = 2
	src.verbs -= /mob/proc/genestealer_boost_range
	spawn(5)	src.verbs += /mob/proc/genestealer_boost_range
	return 1


//Recover from stuns.
/mob/proc/genestealer_unstun()
	set category = "Genestealer"
	set name = "Epinephrine Sacs (40)"
	set desc = "Removes all stuns"

	var/datum/genestealer/genestealer = genestealer_power(40,0,100,UNCONSCIOUS)
	if(!genestealer)	return 0
	genestealer.chem_charges -= 40

	var/mob/living/carbon/human/C = src
	C.set_stat(CONSCIOUS)
	C.SetParalysis(0)
	C.SetStunned(0)
	C.SetWeakened(0)
	C.lying = 0
	C.UpdateLyingBuckledAndVerbStatus()

	return 1


//Speeds up chemical regeneration
/mob/proc/genestealer_fastchemical()
	src.mind.genestealer.chem_recharge_rate *= 2
	return 1

//Increases macimum chemical storage
/mob/proc/genestealer_engorgedglands()
	src.mind.genestealer.chem_storage += 5
	return 1


//Prevents AIs tracking you but makes you easily detectable to the human-eye.
/mob/proc/genestealer_digitalcamo()
	set category = "Genestealer"
	set name = "Toggle Digital Camouflage"
	set desc = "Avoid camera tracking while chemicals last."

	var/datum/genestealer/genestealer = genestealer_power()
	if (!genestealer)
		return
	if (genestealer.camouflaged_body == src)
		genestealer.stop_camouflage()
		to_chat(src, SPAN_NOTICE("We return to normal."))
		return TRUE
	if (!genestealer_power(1))
		return

	genestealer.stop_camouflage()
	genestealer.camouflaged_body = src
	genestealer.next_camouflage_drain = world.time + 4 SECONDS
	genestealer.chem_charges--
	digitalcamo++
	to_chat(src, SPAN_NOTICE("We distort our form to prevent camera tracking."))
	return TRUE


// Regenerate 75% of maximum health for Purestrains and 25% for hybrids over five minutes.
/mob/proc/genestealer_regeneration()
	set category = "Genestealer"
	set name = "Regeneration (40)"
	set desc = "Slowly heal injuries over five minutes."

	var/datum/genestealer/genestealer = genestealer_power(40,0,100,UNCONSCIOUS)
	if(!genestealer || !ishuman(src))
		return
	if(genestealer.regenerating)
		to_chat(src, SPAN_NOTICE("We are already regenerating."))
		return

	genestealer.chem_charges -= 40
	genestealer.regenerating = TRUE
	to_chat(src, SPAN_NOTICE("Our wounds begin to close."))

	var/mob/living/carbon/human/H = src
	var/healing_fraction = is_purestrain() ? 0.75 : 0.25
	var/healing_per_tick = H.maxhealth * healing_fraction / 30
	spawn(0)
		for(var/i = 1, i <= 30, i++)
			sleep(10 SECONDS)
			if(QDELETED(H) || H.stat == DEAD || QDELETED(genestealer) || H.mind?.genestealer != genestealer)
				break

			var/healing = healing_per_tick
			var/obj/item/organ/internal/lungs/L = H.internal_organs_by_name[H.species.breathing_organ]
			if(L && !(L.status & ORGAN_DEAD) && !BP_IS_ROBOTIC(L))
				healing = max(0, healing - L.remove_oxygen_deprivation(healing))

			for(var/obj/item/organ/internal/I in H.internal_organs)
				if(healing <= 0)
					break
				if((I.status & (ORGAN_DEAD|ORGAN_CUT_AWAY)) || BP_IS_ROBOTIC(I) || I.damage <= 0)
					continue
				var/old_damage = I.damage
				I.heal_damage(min(healing, I.damage))
				healing = max(0, healing - (old_damage - I.damage))

			for(var/obj/item/organ/external/E in H.organs)
				if((E.status & (ORGAN_DEAD|ORGAN_CUT_AWAY)) || BP_IS_ROBOTIC(E))
					continue
				if(healing > 0 && E.brute_dam > 0)
					var/old_brute = E.brute_dam
					E.heal_damage(healing, 0)
					healing = max(0, healing - (old_brute - E.brute_dam))
				if(healing > 0 && E.burn_dam > 0)
					var/old_burn = E.burn_dam
					E.heal_damage(0, healing)
					healing = max(0, healing - (old_burn - E.burn_dam))
				if(healing > 0 && E.get_genetic_damage() > 0)
					healing = max(0, healing - E.remove_genetic_damage(healing))
				if(i == 30 && (E.status & ORGAN_BROKEN))
					E.mend_fracture()

			H.radiation = max(0, H.radiation - 500 * healing_fraction / 30)
			if(H.vessel && H.should_have_organ(BP_HEART))
				H.regenerate_blood(SPECIES_BLOOD_DEFAULT * healing_fraction / 30)
			H.updatehealth()
			SET_BIT(H.hud_updateflag, HEALTH_HUD)
			if(i == 30)
				to_chat(H, SPAN_NOTICE("Our regeneration has ended."))

		if(!QDELETED(genestealer))
			genestealer.regenerating = FALSE

	return 1

// HIVE MIND UPLOAD/DOWNLOAD DNA

var/global/list/datum/absorbed_dna/hivemind_bank = list()

/mob/proc/genestealer_hiveupload()
	set category = "Genestealer"
	set name = "Hive Channel (40)"
	set desc = "Allows you to channel DNA in the airwaves to allow other genestealers to absorb it."

	var/datum/genestealer/genestealer = genestealer_power(40,1)
	if(!genestealer)	return

	var/list/names = list()
	for(var/datum/absorbed_dna/DNA in genestealer.absorbed_dna)
		var/valid = 1
		for(var/datum/absorbed_dna/DNB in hivemind_bank)
			if(DNA.name == DNB.name)
				valid = 0
				break
		if(valid)
			names += DNA.name

	if(length(names) <= 0)
		to_chat(src, SPAN_NOTICE("The airwaves already have all of our DNA."))
		return

	var/S = input("Select a DNA to channel: ", "Channel DNA", null) as null|anything in names
	if(!S)	return

	var/datum/absorbed_dna/chosen_dna = genestealer.GetDNA(S)
	if(!chosen_dna)
		return

	var/datum/species/spec = all_species[chosen_dna.speciesName]

	if(spec && spec.species_flags & SPECIES_FLAG_NEED_DIRECT_ABSORB)
		to_chat(src, SPAN_NOTICE("That species must be absorbed directly."))
		return

	genestealer.chem_charges -= 40
	hivemind_bank += chosen_dna
	to_chat(src, SPAN_NOTICE("We channel the DNA of [S] to the air."))
	return 1

/mob/proc/genestealer_hivedownload()
	set category = "Genestealer"
	set name = "Hive Absorb (40)"
	set desc = "Allows you to absorb DNA that is being channeled in the airwaves."

	var/datum/genestealer/genestealer = genestealer_power(40,1)
	if(!genestealer)	return

	var/list/names = list()
	for(var/datum/absorbed_dna/DNA in hivemind_bank)
		if(!(genestealer.GetDNA(DNA.name)))
			names[DNA.name] = DNA

	if(length(names) <= 0)
		to_chat(src, SPAN_NOTICE("There's no new DNA to absorb from the air."))
		return

	var/S = input("Select a DNA absorb from the air: ", "Absorb DNA", null) as null|anything in names
	if(!S)	return
	var/datum/absorbed_dna/chosen_dna = names[S]
	if (!chosen_dna || genestealer_power(40, 1) != genestealer || genestealer.GetDNA(chosen_dna.name))
		return

	genestealer.chem_charges -= 40
	absorbDNA(chosen_dna)
	to_chat(src, SPAN_NOTICE("We absorb the DNA of [S] from the air."))
	return 1

// Fake Voice

/mob/proc/genestealer_mimicvoice()
	set category = "Genestealer"
	set name = "Mimic Voice"
	set desc = "Mimic a voice. Prevents chemical regeneration."

	var/datum/genestealer/genestealer = genestealer_power()
	if (!genestealer)
		return
	if (genestealer.mimicing)
		genestealer.mimicing = ""
		to_chat(src, SPAN_NOTICE("We return our vocal glands to their original shape."))
		return

	var/mimic_voice = sanitize(input(src, "Enter a name to mimic.", "Mimic Voice", null), MAX_NAME_LEN)
	if (!mimic_voice || genestealer_power() != genestealer || genestealer.mimicing)
		return
	genestealer.mimicing = mimic_voice
	genestealer.chem_charges = max(0, genestealer.chem_charges - 1)
	genestealer.next_mimicry_drain = world.time + 4 SECONDS
	visible_message(SPAN_WARNING("[src]'s throat quivers before returning to normal."))
	to_chat(src, SPAN_NOTICE("We mimic [mimic_voice]. Use this power again to restore our voice and resume chemical regeneration."))


	//////////
	//STINGS//	//They get a pretty header because there's just so fucking many of them ;_;
	//////////

/mob/proc/sting_can_reach(mob/M as mob, sting_range = 1)
	if(M.loc == src.loc)
		return 1 //target and source are in the same thing
	if(!isturf(src.loc) || !isturf(M.loc))
		to_chat(src, SPAN_WARNING("We cannot reach \the [M] with a sting!"))
		return 0 //One is inside, the other is outside something.
	// Maximum queued turfs set to 25; I don't *think* anything raises sting_range above 2, but if it does the 25 may need raising
	if(!AStar(src.loc, M.loc, TYPE_PROC_REF(/turf, AdjacentTurfs), TYPE_PROC_REF(/turf, Distance), max_nodes=25, max_node_depth=sting_range)) //If we can't find a path, fail
		to_chat(src, SPAN_WARNING("We cannot find a path to sting \the [M] by!"))
		return 0
	return 1

//Handles the general sting code to reduce on copypasta (seeming as somebody decided to make SO MANY dumb abilities)
/mob/proc/genestealer_sting(required_chems=0, verb_path, loud, sting_name = "unnamed sting")
	var/datum/genestealer/genestealer = genestealer_power(required_chems)
	if(!genestealer)								return

	var/list/victims = list()
	for(var/mob/living/carbon/human/C in oview(genestealer.sting_range))
		victims += C
	var/mob/living/carbon/human/T = input(src, "Who will we sting?") as null|anything in victims

	if(!T) return
	if(!(T in view(genestealer.sting_range))) return
	if(!sting_can_reach(T, genestealer.sting_range)) return
	if(!genestealer_power(required_chems)) return
	var/obj/item/organ/external/target_limb = T.get_organ(src.zone_sel.selecting)
	if (!target_limb)
		to_chat(src, SPAN_WARNING("[T] is missing that limb."))
		return
	genestealer.chem_charges -= required_chems
	genestealer.sting_range = 1
	src.verbs -= verb_path
	spawn(10)	src.verbs += verb_path
	if(!loud)
		to_chat(src, SPAN_NOTICE("We stealthily sting [T]."))
	else
		visible_message(SPAN_DANGER("[src] fires an organic shard into [T]!"))
	admin_attack_log(src, T, "Stung their victim using [sting_name]", "Was stung using [sting_name]", "stung using [sting_name]")

	for(var/obj/item/clothing/clothes in list(T.head, T.wear_mask, T.wear_suit, T.w_uniform, T.gloves, T.shoes))
		if(istype(clothes) && (clothes.body_parts_covered & target_limb.body_part) && (clothes.item_flags & ITEM_FLAG_THICKMATERIAL))
			to_chat(src, SPAN_WARNING("[T]'s armor has protected them."))
			return //thick clothes will protect from the sting

	if(T.isSynthetic() || BP_IS_ROBOTIC(target_limb)) return
	if(!T.mind || !T.mind.genestealer) return T	//T will be affected by the sting
	to_chat(T, SPAN_WARNING("You feel a tiny prick."))
	return


/mob/proc/genestealer_lsdsting()
	set category = "Genestealer"
	set name = "Hallucination Sting (15)"
	set desc = "Causes terror in the target."

	var/mob/living/carbon/human/T = genestealer_sting(15, /mob/proc/genestealer_lsdsting, sting_name = "Hallucination Sting")
	if(!T)	return 0
	spawn(rand(300,600))
		if(T)	T.hallucination(400, 80)
	return 1

/mob/proc/genestealer_silence_sting()
	set category = "Genestealer"
	set name = "Silence sting (10)"
	set desc="Sting target"

	var/mob/living/carbon/human/T = genestealer_sting(10,/mob/proc/genestealer_silence_sting, sting_name = "Silence Sting")
	if(!T)	return 0
	T.silent += 30
	return 1

/mob/proc/genestealer_blind_sting()
	set category = "Genestealer"
	set name = "Blind Sting (40)"
	set desc="Sting target"

	var/mob/living/carbon/human/T = genestealer_sting(40,/mob/proc/genestealer_blind_sting, sting_name = "Blind Sting")
	if(!T)	return 0
	//to_chat(T, SPAN_DANGER("Your eyes burn horrificly!"))
	T.disabilities |= NEARSIGHTED
	spawn(300)	T.disabilities &= ~NEARSIGHTED
	T.eye_blind = 10
	T.eye_blurry = 20
	return 1

/mob/proc/genestealer_communicate()
	set category = "Genestealer"
	set name = "Communicate"
	set desc = "Speak to the brood."

	var/datum/genestealer/G = genestealer_power()
	if(!G)
		return
	var/message = sanitize(input(src, "What will we tell the brood?", "Communicate") as null|text)
	if(!message || QDELETED(src) || genestealer_power() != G || mind?.current != src)
		return

	var/speaker_name = html_encode(real_name)
	log_say("[key_name(src)] : (Broodmind) [message]")
	for(var/mob/M in GLOB.player_list)
		if(isghost(M) || (M.mind?.genestealer && M.mind.current == M && M.stat != DEAD))
			to_chat(M, "<span class='game say' style='color:#b980df'><b>\[Broodmind\] [speaker_name]</b>: \"[message]\"</span>")

/mob/proc/genestealer_announce()
	set category = "Genestealer"
	set name = "Announce"
	set desc = "Address the brood."

	var/datum/genestealer/G = genestealer_power()
	if(!G || !is_patriarch() || GLOB.genestealers.patriarch_dead || incapacitated())
		return
	if(world.time < G.next_announcement)
		to_chat(src, SPAN_NOTICE("We must wait before making another announcement."))
		return
	var/message = sanitize(input(src, "What will we tell the brood?", "Announce") as null|text)
	if(!message || QDELETED(src) || genestealer_power() != G || mind?.current != src || !is_patriarch() || GLOB.genestealers.patriarch_dead || incapacitated() || world.time < G.next_announcement)
		return

	G.next_announcement = world.time + 30 SECONDS
	var/speaker_name = html_encode(real_name)
	log_say("[key_name(src)] : (Patriarch Announcement) [message]")
	for(var/mob/M in GLOB.player_list)
		if(isghost(M) || (M.mind?.genestealer && M.mind.current == M && M.stat != DEAD))
			to_chat(M, "<span class='game say' style='color:#b980df; font-size:120%'><b>\[Patriarch\] [speaker_name]: [message]</b></span>")
			if(!isghost(M))
				// CM-SS13 development team, CC BY-SA 3.0: https://github.com/cmss13-devs/cmss13/blob/master/sound/voice/alien_queen_screech.ogg
				M.playsound_local(null, 'sound/voice/alien_queen_screech.ogg', 60, is_global = TRUE)


/mob/proc/genestealer_name_self()
	set category = "Genestealer"
	set name = "Name Yourself"
	set desc = "Choose your name. This can only be done once."

	var/datum/genestealer/G = genestealer_power()
	if(!G || !is_purestrain() || G.has_named_self)
		return
	var/new_name = input(src, "Choose your name (up to [MAX_NAME_LEN] characters).", "Name Yourself") as null|text
	if(isnull(new_name) || QDELETED(src) || genestealer_power() != G || mind?.current != src || !is_purestrain() || G.has_named_self)
		return
	new_name = sanitizeName(new_name)
	if(!new_name)
		to_chat(src, SPAN_WARNING("Invalid name."))
		return

	fully_replace_character_name(new_name, FALSE)
	G.has_named_self = TRUE
	verbs -= /mob/proc/genestealer_name_self

/mob/proc/genestealer_convert_host()
	set category = "Genestealer"
	set name = "Convert Host (40)"
	set desc = "Bind a restrained host to the Broodmind."

	if(!is_purestrain())
		return
	var/datum/genestealer/G = genestealer_power(40)
	if(!G || world.time < G.next_conversion || incapacitated())
		return
	var/obj/item/grab/grab = get_active_hand()
	if(!istype(grab) || !grab.can_absorb())
		to_chat(src, SPAN_WARNING("We need a firm grip on a host."))
		return
	var/mob/living/carbon/human/target = grab.affecting
	var/datum/mind/target_mind = target?.mind
	if(!istype(target) || !istype(target.species, /datum/species/human) || !target_mind || target_mind.current != target || target.stat == DEAD || target_mind.genestealer || target_mind.special_role || (target.status_flags & NO_ANTAG) || !Adjacent(target) || !GLOB.genestealers.can_become_antag(target_mind, TRUE, TRUE))
		to_chat(src, SPAN_WARNING("We cannot bind this host to the Broodmind."))
		return
	visible_message(SPAN_WARNING("\The [src] restrains \the [target] and leans close."))
	if(!do_after(src, 10 SECONDS, target, DO_PUBLIC_UNIQUE))
		return
	if(QDELETED(target) || target.stat == DEAD || target.mind != target_mind || target_mind.current != target || target_mind.genestealer || target_mind.special_role || (target.status_flags & NO_ANTAG) || !istype(target.species, /datum/species/human) || QDELETED(grab) || get_active_hand() != grab || grab.affecting != target || !grab.can_absorb() || !Adjacent(target) || incapacitated())
		return
	if(!is_purestrain() || genestealer_power(40) != G || world.time < G.next_conversion)
		return
	if(!GLOB.genestealers.convert_host(target_mind))
		return
	G.chem_charges -= 40
	G.next_conversion = world.time + 60 SECONDS
	if(!(target_mind in G.infected_hosts))
		G.infected_hosts += target_mind
		G.geneticpoints++
		if(can_evolve_patriarch() && length(G.infected_hosts) == 3)
			verbs |= /mob/proc/genestealer_evolve_patriarch
			to_chat(src, SPAN_NOTICE("We can now evolve into a Patriarch."))
	to_chat(src, SPAN_NOTICE("[target] has joined the Broodmind."))
	to_chat(target, SPAN_NOTICE("You have been bound to the Broodmind."))
	return TRUE

/mob/proc/genestealer_evolve_patriarch()
	set category = "Genestealer"
	set name = "Evolve into Patriarch"

	if(!can_evolve_patriarch() || incapacitated())
		return
	if(alert(src, "Evolve into the Patriarch?", "Evolution", "Yes", "No") != "Yes")
		return
	if(!can_evolve_patriarch() || incapacitated())
		return

	var/mob/living/carbon/human/H = src
	if(!H.set_species(SPECIES_PATRIARCH))
		return
	H.mind.assigned_role = SPECIES_PATRIARCH
	if(!H.mind.genestealer.has_named_self && H.real_name == SPECIES_PURESTRAIN)
		H.fully_replace_character_name(SPECIES_PATRIARCH, FALSE)
	H.make_genestealer()
	for(var/datum/mind/M in GLOB.genestealers.current_antagonists)
		if(M.current)
			M.current.verbs -= /mob/proc/genestealer_evolve_patriarch
	visible_message(SPAN_WARNING("\The [src] mutates into a Patriarch."))
	to_chat(src, SPAN_NOTICE("We are the Patriarch."))

/mob/proc/genestealer_evolve_hybrid()
	set category = "Genestealer"
	set name = "Evolve Hybrid (40)"
	set desc = "Evolve a restrained, eligible hybrid into a Purestrain."

	var/datum/genestealer/G = genestealer_power(40)
	if(!G || !is_patriarch() || GLOB.genestealers.patriarch_dead || world.time < G.next_conversion || incapacitated())
		return
	var/obj/item/grab/grab = get_active_hand()
	if(!istype(grab) || !grab.can_absorb())
		to_chat(src, SPAN_WARNING("We need a firm grip on a hybrid."))
		return
	var/mob/living/carbon/human/target = grab.affecting
	var/datum/mind/target_mind = target?.mind
	var/datum/genestealer/T = target_mind?.genestealer
	if(!istype(target) || !istype(target.species, /datum/species/human) || target.stat == DEAD || !T || target_mind.current != target || !Adjacent(target))
		to_chat(src, SPAN_WARNING("We can only evolve a living hybrid."))
		return
	if(!T.purestrain_eligible)
		to_chat(src, SPAN_WARNING("This hybrid cannot evolve into a Purestrain."))
		return

	if(!do_after(src, 10 SECONDS, target, DO_PUBLIC_UNIQUE))
		return
	if(QDELETED(target) || target.stat == DEAD || target.mind != target_mind || target_mind.current != target || target_mind.genestealer != T || !T.purestrain_eligible || !istype(target.species, /datum/species/human) || QDELETED(grab) || get_active_hand() != grab || grab.affecting != target || !grab.can_absorb() || !Adjacent(target))
		return
	if(!is_patriarch() || GLOB.genestealers.patriarch_dead || genestealer_power(40) != G || world.time < G.next_conversion || incapacitated())
		return

	if(!target.set_species(SPECIES_PURESTRAIN))
		return
	target.faction = "tyranids"
	target_mind.assigned_job = null
	target_mind.assigned_role = SPECIES_PURESTRAIN
	target_mind.role_alt_title = null
	target.make_genestealer()
	G.chem_charges -= 40
	G.next_conversion = world.time + 60 SECONDS
	to_chat(target, SPAN_NOTICE("We have evolved into a Purestrain."))
	visible_message(SPAN_WARNING("\The [target] transforms into a Purestrain Genestealer."))

/mob/proc/genestealer_deaf_sting()
	set category = "Genestealer"
	set name = "Deaf sting (5)"
	set desc="Sting target:"

	var/mob/living/carbon/human/T = genestealer_sting(5,/mob/proc/genestealer_deaf_sting, sting_name = "Deaf Sting")
	if(!T)	return 0
	to_chat(T, SPAN_DANGER("Your ears pop and begin ringing loudly!"))
	T.ear_deaf += 15
	return 1

/mob/proc/genestealer_hypnotic_gaze()
	set category = "Genestealer"
	set name = "Hypnotic Gaze (15)"
	set desc = "Hypnotise a nearby human, briefly disorienting them."

	var/datum/genestealer/genestealer = genestealer_power(15)
	if (!genestealer || is_blind() || world.time < genestealer.next_hypnotic_gaze)
		return

	var/list/targets = list()
	for (var/mob/living/carbon/human/victim in oview(1, src))
		if (victim.stat == CONSCIOUS && !victim.is_blind() && !victim.isSynthetic())
			targets += victim
	if (!length(targets))
		return
	var/mob/living/carbon/human/target = input(src, "Whose gaze will we meet?", "Hypnotic Gaze") as null|anything in targets
	if (QDELETED(target) || !(target in oview(1, src)) || target.stat != CONSCIOUS || target.is_blind() || target.isSynthetic())
		return
	if (genestealer_power(15) != genestealer || is_blind() || world.time < genestealer.next_hypnotic_gaze)
		return

	genestealer.chem_charges -= 15
	genestealer.next_hypnotic_gaze = world.time + 15 SECONDS
	visible_message(SPAN_WARNING("\The [src] fixes \the [target] with an unsettling stare."))
	if (!prob(100 * target.get_blocked_ratio(null, DAMAGE_PSIONIC)))
		target.set_confused(max(4, target.confused))
	return TRUE


/mob/proc/genestealer_extract_dna_sting()
	set category = "Genestealer"
	set name = "Extract DNA Sting (40)"
	set desc="Stealthily sting a target to extract their DNA."

	var/datum/genestealer/genestealer = null
	if(src.mind && src.mind.genestealer)
		genestealer = src.mind.genestealer
	if(!genestealer)
		return 0

	var/mob/living/carbon/human/T = genestealer_sting(40, /mob/proc/genestealer_extract_dna_sting, sting_name = "Extract DNA Sting")
	if(!T)	return 0
	if((MUTATION_HUSK in T.mutations) || (T.species.species_flags & SPECIES_FLAG_NO_SCAN))
		to_chat(src, SPAN_WARNING("We cannot extract DNA from this creature!"))
		return 0

	if(T.species.species_flags & SPECIES_FLAG_NEED_DIRECT_ABSORB)
		to_chat(src, SPAN_NOTICE("That species must be absorbed directly."))
		return

	var/datum/absorbed_dna/newDNA = new(T.real_name, T.dna, T.species.name, T.languages)
	absorbDNA(newDNA)
	return 1

/mob/proc/genestealer_reinforce_carapace()
	if(is_purestrain() && mind?.genestealer)
		mind.genestealer.physical_absorptions = 1
