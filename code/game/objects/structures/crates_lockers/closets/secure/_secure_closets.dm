/obj/structure/closet/secure_closet
	name = "secure locker"
	open_sound = 'sound/effects/Custom_closetopen.ogg'
	close_sound = 'sound/effects/Custom_closetclose.ogg'
	desc = "It's a card-locked storage unit."

	closet_appearance = /singleton/closet_appearance/secure_closet
	setup = CLOSET_HAS_LOCK | CLOSET_CAN_BE_WELDED
	locked = TRUE
	health_max = 900
	health_min_damage = 5

/obj/structure/closet/secure_closet/slice_into_parts(obj/item/weldingtool/WT, mob/user)
	to_chat(user, SPAN_NOTICE("\The [src] is too strong to be taken apart."))
