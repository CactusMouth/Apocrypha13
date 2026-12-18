/area/vtm/outside/industrial_outskirts
	name = "Industrial District Outskirts"
	icon_state = "ghetto"
	ambience_index = AMBIENCE_CITY
	ambient_buzz = 'modular_darkpack/modules/ambience/sounds/city_01.ogg'
	music_index = MUSIC_CITY
	domain = TRUE

/area/vtm/interior/shop/industrial_outskirts
	name = "\improper Corner Shop"

/area/vtm/interior/industrial_outskirts/warehouse
	name = "Abandoned Warehouse"
	icon_state = "supply"
	ambience_index = AMBIENCE_OFFICE
	musictracks = list('modular_darkpack/modules/ambience/sounds/music/infected_warehouse.ogg', 'modular_darkpack/modules/ambience/sounds/music/giovanni_moldy_old_world.ogg')
	forced_music = TRUE
	zone_type = ZONE_NO_MASQUERADE

/area/vtm/interior/industrial_outskirts/garage
	name = "Garage"
	icon_state = "shop"
	fire_controled = TRUE

/obj/transfer_point_vamp/industrial_area
	id = "industrial_area"
	var/locked = TRUE

/obj/transfer_point_vamp/industrial_area/Initialize(mapload) // totally not stolen from the pentex poi
	. = ..()
	icon = 'modular_zapoc/modules/mapping/icons/z_travel.dmi'
	icon_state = "matrix_blocked"
	addtimer(CALLBACK(src, PROC_REF(unlock)), 30 MINUTES, TIMER_UNIQUE | TIMER_DELETE_ME)

/obj/transfer_point_vamp/industrial_area/transfer_atom(atom/movable/arrived)
	if(locked)
		return
	else
		. = ..()

/obj/transfer_point_vamp/industrial_area/proc/unlock()
	icon = src::icon
	icon_state = src::icon_state
	locked = FALSE

/obj/transfer_point_vamp/industrial_area/examine(mob/user)
	. = ..()
	if(locked)
		. += span_warning("You can't go that way yet.")
