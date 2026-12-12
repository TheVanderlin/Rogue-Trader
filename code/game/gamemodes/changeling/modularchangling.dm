var/global/list/powers = typesof(/datum/power/genestealer) - /datum/power/genestealer
var/global/list/datum/power/genestealer/powerinstances = list()

/datum/power
	var/name = "Power"
	var/desc = "Placeholder"
	var/helptext = ""
	var/isVerb = TRUE
	var/verbpath

/datum/power/genestealer
	var/allowduringlesserform = FALSE
	var/genomecost = 10
	var/purestrain_base = FALSE
	var/purestrain_upgrade = FALSE
	var/hybrid_power = FALSE

/datum/power/genestealer/convert_host
	name = "Convert Host"
	desc = "Bind a restrained host to the Broodmind."
	genomecost = 0
	purestrain_base = TRUE
	verbpath = /mob/proc/genestealer_convert_host

/datum/power/genestealer/communicate
	name = "Communicate"
	desc = "Speak to the brood."
	genomecost = 0
	purestrain_base = TRUE
	hybrid_power = TRUE
	verbpath = /mob/proc/genestealer_communicate

/datum/power/genestealer/hypnotic_gaze
	name = "Hypnotic Gaze"
	desc = "Briefly disorient a nearby human."
	genomecost = 1
	purestrain_upgrade = TRUE
	verbpath = /mob/proc/genestealer_hypnotic_gaze

/datum/power/genestealer/Epinephrine
	name = "Epinephrine Sacs"
	desc = "Recover from stuns."
	genomecost = 2
	purestrain_upgrade = TRUE
	hybrid_power = TRUE
	verbpath = /mob/proc/genestealer_unstun

/datum/power/genestealer/ChemicalSynth
	name = "Rapid Chemical Synthesis"
	desc = "Increase chemical regeneration."
	genomecost = 2
	purestrain_upgrade = TRUE
	isVerb = FALSE
	verbpath = /mob/proc/genestealer_fastchemical

/datum/power/genestealer/EngorgedGlands
	name = "Chemical Glands"
	desc = "Increase chemical reserves."
	genomecost = 1
	purestrain_upgrade = TRUE
	isVerb = FALSE
	verbpath = /mob/proc/genestealer_engorgedglands

/datum/power/genestealer/regeneration
	name = "Regeneration"
	desc = "Slowly heal injuries over five minutes."
	genomecost = 2
	purestrain_upgrade = TRUE
	hybrid_power = TRUE
	verbpath = /mob/proc/genestealer_regeneration

/datum/power/genestealer/reinforced_carapace
	name = "Reinforced Carapace"
	desc = "Thickens the carapace."
	genomecost = 2
	purestrain_upgrade = TRUE
	isVerb = FALSE
	verbpath = /mob/proc/genestealer_reinforce_carapace

/datum/genestealer/proc/EvolutionMenu()
	set category = "Genestealer"
	set name = "Evolution"
	set desc = "Evolve Purestrain abilities."
	if(!usr?.mind?.genestealer || !usr.is_purestrain())
		return
	src = usr.mind.genestealer
	var/dat = "<div class='character-lobby'><div class='character-section'>Hosts converted: [length(infected_hosts)]<br>Evolution points: [geneticpoints]<hr>"
	for(var/datum/power/genestealer/P in powerinstances)
		if(!P.purestrain_upgrade)
			continue
		if(P in purchasedpowers)
			dat += "<b>[P.name]</b> (Evolved)<br>"
		else
			dat += "<a href='byond://?src=\ref[src];P=[url_encode(P.name)]'>[P.name]</a> ([P.genomecost])<br>"
		dat += "[P.desc]<br><br>"
	dat += "</div></div>"
	var/datum/browser/popup = new(usr, "powers", "Purestrain Evolution", 500, 550)
	popup.use_character_window()
	popup.set_content(dat)
	popup.open(FALSE)

/datum/genestealer/Topic(href, href_list)
	..()
	if(!usr?.mind || usr.mind.genestealer != src || !usr.is_purestrain())
		return
	if(href_list["P"])
		purchasePower(usr.mind, href_list["P"])
		EvolutionMenu()

/datum/genestealer/proc/purchasePower(datum/mind/M, Pname, remake_verbs = TRUE)
	if(!M || M.genestealer != src || !M.current?.is_purestrain())
		return
	var/datum/power/genestealer/Thepower
	for(var/datum/power/genestealer/P in powerinstances)
		if(P.purestrain_upgrade && P.name == Pname)
			Thepower = P
			break
	if(!Thepower || Thepower in purchasedpowers || geneticpoints < Thepower.genomecost)
		return
	geneticpoints -= Thepower.genomecost
	purchasedpowers += Thepower
	if(!Thepower.isVerb && Thepower.verbpath)
		call(M.current, Thepower.verbpath)()
	else if(remake_verbs)
		M.current.make_genestealer()
	return TRUE
