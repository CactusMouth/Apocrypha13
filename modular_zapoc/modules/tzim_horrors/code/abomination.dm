#define ABOMINATION_TENTACLES 1
#define ABOMINATION_CHARGE 2
#define BONE_CIRCLE 3
#define SPAWN_BRETHEREN 4

// Tzim Abomination
/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination
	name = "the Imperfect"
	desc = "A horrid being that can barely be registered as once human, or at least, many humen. Skin sloughts off itself, and it's heads weep out in pain... and yet, it still stands. Bloodthirsty, enraged blindly against all who treads before it's path."
	health = 1800
	maxHealth = 1800

	icon_state = "abomination"
	icon_living = "abomination"
	icon_dead = "abomination_dead"
	icon = 'modular_zapoc/modules/tzim_horrors/icons/abomination.dmi'
	faction = list(FACTION_HOSTILE, FACTION_BOSS)

	attack_verb_continuous = "claws"
	attack_verb_simple = "claw"
	attack_sound = 'sound/effects/magic/demon_attack1.ogg'
	attack_vis_effect = ATTACK_EFFECT_CLAW
	speak_emote = list("roars")
	armour_penetration = 10
	melee_damage_lower = 40
	melee_damage_upper = 40
	vision_range = 9
	aggro_vision_range = 18
	speed = 3
	move_to_delay = 2
	loot = list()
	butcher_results = list()
	guaranteed_butcher_results = list(/obj/item/food/meat/slab/human = 8)
	wander = FALSE
	del_on_death = FALSE
	default_blood_volume = BLOOD_VOLUME_NORMAL
	death_message = "falls to the ground in a bloody heap, it's flesh sloughing off into a pile of meat and bone."
	death_sound = 'sound/effects/gravhit.ogg'
	footstep_type = FOOTSTEP_MOB_HEAVY

	var/charging = FALSE

	attack_action_types = list(/datum/action/innate/elite_attack/tentacle_patch,
								//datum/action/innate/elite_attack/abomination_charge,
								/datum/action/innate/elite_attack/bone_directional,
								/datum/action/innate/elite_attack/bone_circle,
								/datum/action/innate/elite_attack/spawn_bretheren)

	COOLDOWN_DECLARE(random_tentacle)
	var/list/mob/living/basic/szlachta/hostile/bretheren_list = list()

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_TENTACLE_IMMUNE, INNATE_TRAIT)

/datum/action/innate/elite_attack/tentacle_patch
	name = "Tentacle Patch"
	button_icon_state = "tentacle_patch"
	chosen_message = span_boldwarning("You are now attacking with a patch of tentacles.")
	chosen_attack_num = ABOMINATION_TENTACLES

/datum/action/innate/elite_attack/bone_directional
	name = "Triple Shot"
	button_icon_state = "herald_trishot"
	chosen_message = span_boldwarning("You are now firing three shots in your chosen direction.")
	chosen_attack_num = BONE_DIRECTIONAL

//datum/action/innate/elite_attack/abomination_charge
	//name = "Abomination Charge"
	//button_icon_state = "legionnaire_charge"
	//chosen_message = span_boldwarning("You will attempt to grab your opponent and throw them.")
	//chosen_attack_num = ABOMINATION_CHARGE

/datum/action/innate/elite_attack/bone_circle
	name = "Bone Circle"
	button_icon_state = "herald_directionalshot"
	chosen_message = span_boldwarning("You are firing projectiles in all directions.")
	chosen_attack_num = BONE_CIRCLE

/datum/action/innate/elite_attack/spawn_bretheren
	name = "Spawn Brethern"
	button_icon_state = "spawn_children"
	chosen_message = span_boldwarning("You will spawn two bretheren at your location to assist you in combat. You can have up to 8.")
	chosen_attack_num = SPAWN_BRETHEREN

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/OpenFire()
	if(client)
		switch(chosen_attack)
			if(ABOMINATION_TENTACLES)
				abomination_tentacles(target)
			//if(ABOMINATION_CHARGE)
				//abomination_charge()
			if(BONE_DIRECTIONAL)
				bone_directional()
			if(BONE_CIRCLE)
				bone_circle()
			if(SPAWN_BRETHEREN)
				spawn_bretheren()
		return
	var/aiattack = rand(1,4)
	switch(aiattack)
		if(ABOMINATION_TENTACLES)
			abomination_tentacles(target)
		//if(ABOMINATION_CHARGE)
			//abomination_charge()
		if(BONE_DIRECTIONAL)
			bone_directional()
		if(BONE_CIRCLE)
			bone_circle()
		if(SPAWN_BRETHEREN)
			spawn_bretheren()

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/Move()
	if(charging)
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/shoot_projectile(turf/marker, set_angle)
	var/turf/startloc = get_turf(src)
	var/obj/projectile/herald/H = null
	H = new /obj/projectile/herald(startloc)
	H.aim_projectile(marker, startloc)
	H.firer = src
	if(target)
		H.original = target
	H.fire(set_angle)

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/Life(seconds_per_tick = SSMOBS_DT)
	. = ..()
	if(!.) //Checks if they are dead as a rock.
		return
	if(health >= maxHealth * 0.5 || !COOLDOWN_FINISHED(src, random_tentacle))
		return
	COOLDOWN_START(src, random_tentacle, 3 SECONDS)
	var/tentacle_amount = 5
	if(health < maxHealth * 0.25)
		tentacle_amount = 10
	var/list/possible_turfs = RANGE_TURFS(5, get_turf(src))
	for(var/i in 1 to tentacle_amount)
		var/turf/innsmouth = pick_n_take(possible_turfs)
		new /obj/effect/goliath_tentacle/abomination(innsmouth, src)

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/abomination_tentacles(target)
	ranged_cooldown = world.time + 15
	var/tturf = get_turf(target)
	if(!isturf(tturf))
		return
	visible_message(span_warning("[src] digs its tentacles under [target]!"))
	new /obj/effect/goliath_tentacle/abomination/patch(tturf, src)

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/spawn_bretheren(target)
	ranged_cooldown = world.time + 40
	visible_message(span_boldwarning("The ground churns behind [src]!"))
	for(var/i in 1 to 2)
		if(bretheren_list.len >= 8)
			return
		var/mob/living/basic/szlachta/hostile/new_bretheren = new /mob/living/basic/szlachta/hostile(loc)
		SET_FACTION_AND_ALLIES_FROM(new_bretheren, src)
		visible_message(span_boldwarning("[new_bretheren] appears below [src]!"))
		register_bretheren(new_bretheren)

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/register_bretheren(atom/bretheren)
	bretheren_list += bretheren
	RegisterSignals(bretheren, list(COMSIG_QDELETING, COMSIG_LIVING_DEATH), PROC_REF(remove_bretheren))

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/remove_bretheren(atom/source)
	SIGNAL_HANDLER

	bretheren_list -= source
	UnregisterSignal(source, list(
		COMSIG_QDELETING,
		COMSIG_LIVING_DEATH,
	))


/* /mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/abomination_charge(target) Couldn't figure out the issue for this
	ranged_cooldown = world.time + 4.0 SECONDS
	charging = TRUE
	var/dir_to_target = get_dir(get_turf(src), get_turf(target))
	var/turf/T = get_step(get_turf(src), dir_to_target)
	for(var/i in 1 to 6)
		new /obj/effect/temp_visual/dragon_swoop/abomination(T)
		T = get_step(T, dir_to_target)
	playsound(src,'sound/effects/magic/demon_attack1.ogg', 200, 1)
	visible_message(span_boldwarning("[src] prepares to charge!"))
	addtimer(CALLBACK(src, PROC_REF(abomination_charge_2), dir_to_target, 0), 1 SECONDS)

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/abomination_charge_2(move_dir, times_ran)
	if(times_ran >= 6)
		charging = FALSE
		return
	var/turf/T = get_step(get_turf(src), move_dir)
	if(T.density)
		charging = FALSE
		return
	for(var/obj/structure/window/W in T.contents)
		charging = FALSE
		return
	for(var/obj/machinery/door/D in T.contents)
		if(D.density)
			charging = FALSE
			return
	forceMove(T)
	playsound(src,'sound/effects/bang.ogg', 200, 1)
	var/list/hit_things = list()
	var/throwtarget = get_edge_target_turf(src, move_dir)
	for(var/mob/living/trample_target in T.contents - hit_things - src)
		hit_things += trample_target
		if(faction_check_atom(trample_target))
			continue
		visible_message(span_boldwarning("[src] tramples and kicks [trample_target]!"))
		to_chat(trample_target, span_userdanger("[src] tramples you and kicks you away!"))
		trample_target.safe_throw_at(throwtarget, 10, 1, src)
		trample_target.Paralyze(20)
		trample_target.adjust_brute_loss(melee_damage_upper)
	addtimer(CALLBACK(src, PROC_REF(abomination_charge_2), move_dir, (times_ran + 1)), 0.7) */

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/bone_circle(offset)
	var/static/list/directional_shot_angles = list(0, 45, 90, 135, 180, 225, 270, 315)
	for(var/i in directional_shot_angles)
		shoot_projectile(get_turf(src), i + offset, FALSE, FALSE)

/obj/effect/goliath_tentacle/abomination
	grapple_time = 1 SECONDS
	min_damage = 20
	max_damage = 25

/obj/effect/goliath_tentacle/abomination/patch/Initialize(mapload, mob/living/goliath)
	. = ..()
	INVOKE_ASYNC(src, PROC_REF(createpatch))

/obj/effect/goliath_tentacle/abomination/patch/proc/createpatch()
	var/tentacle_locs = spiral_range_turfs(1, get_turf(src))
	for(var/T in tentacle_locs)
		new /obj/effect/goliath_tentacle/abomination(T, owner)
	var/list/directions = GLOB.cardinals.Copy()
	for(var/i in directions)
		var/turf/T = get_step(get_turf(src), i)
		T = get_step(T, i)
		new /obj/effect/goliath_tentacle/abomination(T, owner)

/mob/living/simple_animal/hostile/asteroid/elite/tzim_abomination/proc/bone_directional(target)
	ranged_cooldown = world.time + 30
	playsound(get_turf(src), 'sound/effects/magic/clockwork/invoke_general.ogg', 20, TRUE)
	var/target_turf = get_turf(target)
	var/angle_to_target = get_angle(src, target_turf)
	shoot_projectile(target_turf, angle_to_target, FALSE, TRUE)
	addtimer(CALLBACK(src, PROC_REF(shoot_projectile), target_turf, angle_to_target, FALSE, TRUE), 0.2 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(shoot_projectile), target_turf, angle_to_target, FALSE, TRUE), 0.4 SECONDS)
	if(health < maxHealth * 0.5 && !is_mirror)
		playsound(get_turf(src), 'sound/effects/magic/clockwork/invoke_general.ogg', 20, TRUE)
		addtimer(CALLBACK(src, PROC_REF(shoot_projectile), target_turf, angle_to_target, FALSE, TRUE), 1 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(shoot_projectile), target_turf, angle_to_target, FALSE, TRUE), 1.2 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(shoot_projectile), target_turf, angle_to_target, FALSE, TRUE), 1.4 SECONDS)

/* /obj/effect/temp_visual/dragon_swoop/abomination
	duration = 10
	color = rgb(0,0,0)

/obj/effect/temp_visual/dragon_swoop/abomination/Initialize(mapload)
	. = ..()
	transform *= 0.33 */

#undef ABOMINATION_TENTACLES
#undef ABOMINATION_CHARGE
#undef BONE_CIRCLE
#undef SPAWN_BRETHEREN
