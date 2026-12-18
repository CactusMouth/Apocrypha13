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
