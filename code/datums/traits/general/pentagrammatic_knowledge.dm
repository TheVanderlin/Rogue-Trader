/singleton/trait/general/pentagrammatic_knowledge
	name = "Pentagrammatic Knowledge"
	description = "You can engrave bullets with human blood to make them more effective against daemons."

/mob/living/proc/update_pentagrammatic_knowledge_verb()
	if(HasTrait(/singleton/trait/general/pentagrammatic_knowledge))
		verbs |= /mob/living/proc/teach_pentagrammatic_knowledge
	else
		verbs -= /mob/living/proc/teach_pentagrammatic_knowledge

/mob/living/proc/teach_pentagrammatic_knowledge(mob/living/student as mob in oview(1))
	set name = "Teach Pentagrammatic Knowledge"
	set category = "IC"
	set src = usr

	if(!HasTrait(/singleton/trait/general/pentagrammatic_knowledge) || incapacitated())
		return
	if(!istype(student) || student == src || !student.client || student.incapacitated() || !Adjacent(student))
		return
	if(student.HasTrait(/singleton/trait/general/pentagrammatic_knowledge))
		to_chat(src, SPAN_NOTICE("\The [student] already knows how to engrave pentagrammatic runes."))
		return

	to_chat(src, SPAN_NOTICE("You begin teaching \the [student] how to engrave the rune."))
	to_chat(student, SPAN_NOTICE("\The [src] begins teaching you how to engrave the rune."))
	if(!do_after(src, 30 SECONDS, student, DO_PUBLIC_UNIQUE))
		to_chat(student, SPAN_NOTICE("The lesson was interrupted."))
		return
	if(!HasTrait(/singleton/trait/general/pentagrammatic_knowledge) || !student.client || student.incapacitated() || !Adjacent(student))
		return
	if(student.GrantTrait(/singleton/trait/general/pentagrammatic_knowledge, TRAIT_LEVEL_EXISTS, "pentagrammatic lesson"))
		to_chat(src, SPAN_NOTICE("You teach \the [student] how to engrave pentagrammatic runes."))
		to_chat(student, SPAN_NOTICE("You learn how to engrave pentagrammatic runes."))

