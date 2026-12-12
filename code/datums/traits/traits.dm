/mob/living/proc/HasTrait(trait_type)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	return (trait_type in GetBaseTraits()) || (trait_type in trait_sources)

/mob/living/proc/GetTraitLevel(trait_type)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	var/traits = GetTraits()
	if(!traits)
		return null
	return traits[trait_type]

/mob/living
	/// Trait type -> source -> level. Base and species traits are independent of these grants.
	var/list/trait_sources

/mob/living/proc/GetBaseTraits()
	return traits

/mob/living/carbon/human/GetBaseTraits()
	return traits || species?.traits

/mob/living/proc/GetTraits()
	SHOULD_NOT_SLEEP(TRUE)
	RETURN_TYPE(/list)
	var/list/base_traits = GetBaseTraits()
	if(!length(trait_sources))
		return base_traits

	. = base_traits ? base_traits.Copy() : list()
	for(var/trait_type in trait_sources)
		var/list/sources = trait_sources[trait_type]
		for(var/source in sources)
			var/level = sources[source]
			if(!(trait_type in .) || level > .[trait_type])
				.[trait_type] = level

/mob/living/proc/GrantTrait(trait_type, trait_level, source)
	if(!istext(source) && !ispath(source) && !istype(source, /datum))
		return FALSE
	var/singleton/trait/trait = GET_SINGLETON(trait_type)
	if(!trait.Validate(trait_level))
		return FALSE
	for(var/existing_type in GetTraits())
		var/singleton/trait/existing = GET_SINGLETON(existing_type)
		if(trait_type in existing.incompatible_traits)
			return FALSE

	var/list/sources = LAZYACCESS(trait_sources, trait_type)
	if(!sources)
		sources = list()
		LAZYSET(trait_sources, trait_type, sources)
	sources[source] = trait_level
	if(trait_type == /singleton/trait/general/pentagrammatic_knowledge)
		update_pentagrammatic_knowledge_verb()
	return TRUE

/mob/living/proc/RevokeTrait(trait_type, source)
	var/list/sources = LAZYACCESS(trait_sources, trait_type)
	if(!sources)
		return
	sources -= source
	if(!length(sources))
		LAZYREMOVE(trait_sources, trait_type)
	if(trait_type == /singleton/trait/general/pentagrammatic_knowledge)
		update_pentagrammatic_knowledge_verb()

/mob/living/proc/SetTrait(trait_type, trait_level)
	SHOULD_NOT_SLEEP(TRUE)
	var/singleton/trait/T = GET_SINGLETON(trait_type)
	if(!T.Validate(trait_level))
		return FALSE

	if (!LAZYISIN(traits, trait_type))
		for (var/existing_trait_types in GetTraits())
			var/singleton/trait/ET = GET_SINGLETON(existing_trait_types)
			if (trait_type in ET.incompatible_traits)
				return FALSE

	LAZYSET(traits, trait_type, trait_level)
	if(trait_type == /singleton/trait/general/pentagrammatic_knowledge)
		update_pentagrammatic_knowledge_verb()
	return TRUE

/mob/living/carbon/human/SetTrait(trait_type, trait_level)
	var/singleton/trait/T = GET_SINGLETON(trait_type)
	if(!T.Validate(trait_level))
		return FALSE

	if(!traits) // If traits haven't been setup before, check if we need to do so now
		var/species_level = species.traits[trait_type]
		if(species_level == trait_level) // Matched the default species trait level, ignore
			return TRUE
		traits = species.traits.Copy() // The setup is to simply copy the species list of traits

	return ..(trait_type, trait_level)

/mob/living/proc/RemoveTrait(trait_type)
	LAZYREMOVE(traits, trait_type)
	if(trait_type == /singleton/trait/general/pentagrammatic_knowledge)
		update_pentagrammatic_knowledge_verb()

/mob/living/carbon/human/RemoveTrait(trait_type)
	// If traits haven't been setup, but we're trying to remove a trait that exists on the species then setup traits
	if(!traits && (trait_type in species.traits))
		traits = species.traits.Copy()

	..(trait_type) // Could go through the trouble of nulling the traits list if it's again equal to the species list but eh
	traits = traits || list() // But we do ensure that humans don't null their traits list, to avoid copying from species again

/singleton/trait
	var/name
	var/description
	/// Should either only contain TRAIT_LEVEL_EXISTS or a set of the other TRAIT_LEVEL_* levels
	var/list/levels = list(TRAIT_LEVEL_EXISTS)
	/// These trait types may not co-exist on the same mob/species
	var/list/incompatible_traits
	abstract_type = /singleton/trait

/singleton/trait/New()
	if(type == abstract_type)
		CRASH("Invalid initialization")

/singleton/trait/proc/Validate(level)
	SHOULD_NOT_OVERRIDE(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	SHOULD_BE_PURE(TRUE)

	return (level in levels)
