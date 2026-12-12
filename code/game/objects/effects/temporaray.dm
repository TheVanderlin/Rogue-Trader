//temporary visual effects
/obj/temp_visual
	icon_state = "nothing"
	anchored = TRUE
	layer = ABOVE_HUMAN_LAYER
	mouse_opacity = 0
	simulated = FALSE
	var/duration = 10 //in deciseconds

/obj/temp_visual/Initialize(mapload, set_dir)
	if(set_dir)
		set_dir(set_dir)
	. = ..()
	QDEL_IN(src, duration)

/obj/temp_visual/rejuvenation
	name = "aura of golden flame"
	icon = 'icons/effects/effects.dmi'
	icon_state = "fire_goon"
	plane = EFFECTS_ABOVE_LIGHTING_PLANE
	layer = ABOVE_LIGHTING_LAYER
	blend_mode = BLEND_ADD
	// Use the flame's red channel for brightness and map it to gold.
	color = list(1, 0.78, 0.28, 0, 0, 0, 0, 0, 0)
	duration = 5 SECONDS

/obj/temp_visual/rejuvenation/Initialize(mapload)
	. = ..()
	if(!ismob(loc))
		return INITIALIZE_HINT_QDEL
	var/mob/target = loc
	target.vis_contents += src
	var/matrix/aura_scale = matrix()
	aura_scale.Scale(1.35)
	transform = aura_scale
	animate(src, alpha = 255, time = duration - 2 SECONDS)
	animate(alpha = 0, time = 2 SECONDS)

/obj/temp_visual/rejuvenation/Destroy()
	if(ismob(loc))
		var/mob/target = loc
		target.vis_contents -= src
	return ..()

/obj/temp_visual/bloodsplatter
	icon = 'icons/effects/bloodspatter.dmi'
	duration = 5
	layer = LYING_HUMAN_LAYER
	var/splatter_type = "splatter"

/obj/temp_visual/bloodsplatter/Initialize(mapload, set_dir, _color)
	if(set_dir in GLOB.cornerdirs)
		icon_state = "[splatter_type][pick(1, 2, 6)]"
	else
		icon_state = "[splatter_type][pick(3, 4, 5)]"
	. = ..()
	if (_color)
		color = _color

	var/target_pixel_x = 0
	var/target_pixel_y = 0
	if(set_dir & NORTH)
		target_pixel_y = 16
	if(set_dir & SOUTH)
		target_pixel_y = -16
		layer = ABOVE_HUMAN_LAYER
	if(set_dir & EAST)
		target_pixel_x = 16
	if(set_dir & WEST)
		target_pixel_x = -16
	animate(src, pixel_x = target_pixel_x, pixel_y = target_pixel_y, alpha = 0, time = duration)
