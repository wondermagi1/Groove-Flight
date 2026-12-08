extends "res://tests/v85_arsenal_expansion.gd"

const V70=preload("res://scripts/v70_weapon_materials.gd")
const CURRENT_TRAIL=preload("res://shaders/weapon_trail.gdshader")

func verify_projectiles() -> void:
	var render=game.weapon_renderer
	var bounds=Rect2(-3000,-3000,6000,6000)
	var active_ids=game.C.playable_weapons().map(func(row):return row.id)
	check(V70.IDS.size()==24 and V70.IDS.all(func(id):return id in active_ids),"All 24 historical weapons remain active")
	for weapon in game.C.playable_weapons():
		var id=str(weapon.id)
		check(render.definitions[id].has("batch")==V70.IDS.has(id),"Material route for "+id)
	for id in ["stern_fan","missile","crown_orbit","rail_rift","nova_tide","orbit_shear","silk_wave","corona_fault"]:
		var uid=combat_fixture(id)
		var trigger=game.loadout.item_stats(uid,8)
		game.fire_weapon(trigger)
		for frame in range(36):game.update_bullets(.016)
		render.update_projectiles(game.bullets,bounds,false)
		check(render.active_count>0,"Production effect submits geometry for "+id)
		var row: Dictionary=render.definitions[id]
		if id in game.WAVES.IDS:
			check(render.wave_batch.active_count>0 and render.counts.all(func(count):return count==0),"Wave stays in its dedicated renderer")
			continue
		var legacy=id in V70.IDS
		var index=int(row.get("batch",row.style))
		check(render.bodies[index].material.shader==(V70.BODY if legacy else render.BODY),"Body selects the correct shader for "+id)
		check(render.glows[index].material.shader==(V70.GLOW if legacy else render.GLOW),"Glow selects the correct shader for "+id)
		check((render.v70_ribbons.active_count>0) if legacy else (render.ribbons.active_count>0),"Trail geometry enters the correct batch for "+id)
	check(render.v70_ribbons.material.shader==V70.TRAIL and render.ribbons.material.shader==CURRENT_TRAIL,"Legacy and new trail shaders coexist")
	var crown: Dictionary=render.definitions.crown_orbit
	check(crown.style==1 and crown.size==Vector2(46,18) and crown.width==2.4,"V70 crown silhouette and trail dimensions")
	render.update_projectiles(game.bullets,bounds,true)
	check(not render.ribbons.visible and not render.v70_ribbons.visible,"Reduced effects still hides both optional trail passes")

func verify_energy_materials() -> void:
	var uid=combat_fixture("beam")
	game.fire_weapon(game.loadout.item_stats(uid,8))
	game.fx._update_effects()
	check(game.fx.v70_beams.multimesh.visible_instance_count>0 and game.fx.v70_beams.material.shader==V70.EFFECT,"Ordinary prism beam uses V70 with zero energy")
	uid=combat_fixture("laser_fan")
	game.fire_weapon(game.loadout.item_stats(uid,8))
	check(not game.energy_weapons.visuals.is_empty() and game.energy_weapons.visuals[0].v70_material,"Original fan laser tags its visual packets V70")
	if game.energy_weapons.visuals.is_empty():return
	var packet: Dictionary=game.energy_weapons.visuals[0]
	uid=combat_fixture("laser_gate")
	game.fire_weapon(game.loadout.item_stats(uid,8))
	check(not game.energy_weapons.visuals.is_empty() and not game.energy_weapons.visuals[0].v70_material,"New laser keeps its current packets")
	if game.energy_weapons.visuals.is_empty():return
	var current: Dictionary=game.energy_weapons.visuals[0]
	var renderer=game.energy_renderer
	renderer.update_packets([packet,current],game.music.timeline,Rect2(-3000,-3000,6000,6000))
	check(renderer.rendered==2 and renderer.v70_instances.multimesh.visible_instance_count==1 and renderer.instances.multimesh.visible_instance_count==1,"Both energy materials render in the same frame")
	check(renderer.v70_instances.material.shader==V70.EFFECT and renderer.instances.material.shader==renderer.EFFECT,"Energy shader selection is independent")

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.settings.master=0.;game.apply_audio()
	verify_projectiles()
	verify_energy_materials()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await frames(5)
	print("V92_2_MATERIALS ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
