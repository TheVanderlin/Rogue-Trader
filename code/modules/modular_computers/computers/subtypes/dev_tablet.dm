/obj/item/modular_computer/tablet
	name = "data-slate"
	// https://wh40k.lexicanum.com/wiki/Data-slate (Dark Heresy Core Rulebook, p. 150)
	desc = "A portable data-slate for reading and transmitting data."
	icon = 'icons/obj/modular_tablet.dmi'
	icon_state = "tablet"
	icon_state_unpowered = "tablet"

	hardware_flag = PROGRAM_TABLET
	max_hardware_size = 1
	w_class = ITEM_SIZE_SMALL
	light_strength = 5 // same as PDAs

	interact_sounds = list("keyboard")
	interact_sound_volume = 20

/obj/item/modular_computer/tablet/lease
	desc = "A data-slate. This one has a gold and blue stripe, and a serial number stamped into the case."
	icon_state = "tabletsol"
	icon_state_unpowered = "tabletsol"
