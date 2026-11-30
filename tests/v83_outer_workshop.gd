extends "res://tests/v65_expedition_review.gd"

func readouts(tree) -> Array:
	var values=[]
	for row in tree.comparison.get_children():
		values.append(row.get_child(1).text)
	return values

func verify_workshop() -> void:
	game.simulation_only=false
	game.ui.root_control.show()
	game.return_title()
	game.open_talents()
	await frames(4)
	var tree=game.ui.talent_screen
	var icons: Dictionary={}
	var renders: Dictionary={}
	for branch in range(4):
		tree.select_branch(branch)
		await frames(3)
		for id in tree.buttons:
			var card=tree.buttons[id]
			check(card.icon_view.talent_id==id and not card.stat_view.text.is_empty(),"Visible node has its own icon and numeric benefit / "+id)
			icons[id]=true
			for other in tree.buttons:
				if id<other:
					check(not card.get_rect().intersects(tree.buttons[other].get_rect()),"Node cards do not overlap / "+id+" / "+other)
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			var frame=root.get_texture().get_image()
			for id in tree.buttons:
				var region=Rect2i(tree.buttons[id].icon_view.get_global_rect())
				renders[frame.get_region(region).get_data().hex_encode().sha256_text()]=true
			save_frame(frame,"talents-%d"%branch)
	check(icons.size()==game.TALENTS.ROWS.size(),"All current talents are represented")
	if DisplayServer.get_name()!="headless":check(renders.size()==game.TALENTS.ROWS.size(),"All icons render with a distinct shape")
	tree.select_branch(0);tree.select_node("drive")
	check(tree.preview_heading.text.contains("需 3 点") and tree.preview_heading.text.contains("缺 1 点"),"Locked deep node quotes its entire path cost")
	check(readouts(tree)==["470 → 500","1.60 秒 → 1.50 秒","10 → 12","0 → 0.75"],"Path preview uses the real ship values and all prerequisites")
	check(tree.learn.disabled and game.talent_selection.is_empty(),"Inspection never spends points")
	if DisplayServer.get_name()!="headless":
		await frames(3)
		await RenderingServer.frame_post_draw
		save_frame(root.get_texture().get_image(),"talent-path")
	game.planet_records.mercury={"clears":1}
	tree.select_node("hull");tree.learn.pressed.emit()
	tree.select_node("armor");tree.learn.pressed.emit()
	tree.select_node("drive");tree.learn.pressed.emit()
	check(readouts(tree)==["500   +30","1.50 秒   −0.10秒"],"Learned node shows the live totals and its own contribution")
	check(is_equal_approx(game.flight_craft().dash_cooldown,1.50) and game.flight_craft().speed==500.,"Visible values match actual deployment stats")
	tree.select_node("hull")
	check(tree.refund.disabled,"Prerequisite remains protected when in use")
	tree.reset.pressed.emit()
	tree.back.pressed.emit()
	game.simulation_only=true

func verify_outer() -> void:
	start("jupiter")
	var m=game.mission
	game.player=m.beacon+Vector2(0.,420.)
	ticks(.10)
	if not m.pending.is_empty():
		var landing: Vector2=m.pending.at
		check(m.reserves_target_birth(Rect2(landing-Vector2.ONE*60.,Vector2.ONE*120.)),"Warned quarry preserves its entrance space")
	ticks(1.25)
	var quarry=target()
	check(not quarry.is_empty(),"Windstorm quarry arrives")
	if not quarry.is_empty():
		quarry.hp=float(quarry.max_hp)*.4
		ticks(.5)
		check(quarry.speed==285.,"Wounded quarry starts a readable engine burn")
		ticks(2.3)
		check(quarry.pursuit_coast and quarry.speed==148.,"The burn leads to a slower interception window")
		ticks(1.6)
		check(not quarry.pursuit_coast and quarry.speed==285.,"Pursuit engine cycle continues without healing")
	start("saturn")
	var axis=m.gate_axis(game)
	game.player=m.gate_entrance(game)
	ticks(m.gate_seconds()+.1)
	check(m.capture>=m.gate_seconds(),"The Saturn gate opens after calibration")
	m.last_player=m.beacon-axis*50.+axis.orthogonal()*155.
	game.player=m.beacon+axis*50.+axis.orthogonal()*155.
	ticks(.05)
	check(m.done==0,"Passing outside the modeled pylons does not finish the gate")
	m.last_player=m.beacon-axis*50.
	game.player=m.beacon+axis*50.
	ticks(.05)
	check(m.done==1,"The marked gap advances the route")
	start("uranus")
	game.player=m.resonance_position(game,0)
	game.rhythm.hits+=1;ticks(.05)
	check(m.resonance==1 and m.resonance_hit_at==game.music.timeline,"Valid note lights a segment in the active crystal")
	game.rhythm.hits+=2;ticks(.05)
	check(m.resonance_plate==1 and m.resonance==0 and m.resonance_hit_at==-INF,"The second crystal starts empty")
	start("neptune")
	game.player=m.beacon
	ticks(4.1)
	check(m.scan_checkpoint==1 and m.done==0,"The scanner acknowledges partial progress")
	game.player=m.beacon+Vector2(430.,0.)
	ticks(3.)
	check(is_equal_approx(m.capture,4.1),"Leaving the scan holds collected progress")
	game.player=m.beacon;ticks(8.1)
	check(m.role()=="escort" and m.done==1,"Scan activates the next convoy")
	var first: Vector2=m.beacon
	var goal: Vector2=m.escort_goal(game)
	check(m.escort_point(game,goal,.5).distance_to(first.lerp(goal,.5))>150.,"Neptune's escort bends along its approach")
	game.player=m.beacon+Vector2(330.,0.)
	ticks(.30)
	check(not m.escort_moving and m.beacon==first,"The convoy waits for the player beyond its circle")
	game.player=m.beacon;ticks(.30)
	check(m.escort_moving and m.beacon.distance_to(first)>20.,"The convoy resumes after rejoining")
	game.pickups.append({"at":goal,"amount":5,"heal":false,"life":36.})
	var picked=int(game.picked)
	for step in range(720):
		if m.done>1:break
		game.player=m.beacon;ticks(.05)
	check(m.done==2 and game.expedition.docks.size()==2 and game.picked==picked+5,"The convoy recovers nearby earned drops and opens the next supply")

func save_frame(frame: Image,id: String) -> void:
	check(frame.save_png("res://work/v83-"+id+".png")==OK,"Rendered "+id)

func capture_outer(id: String) -> void:
	start(id)
	var m=game.mission
	if id=="jupiter":
		game.player=m.beacon+Vector2(0.,470.)
		ticks(1.4)
		var quarry=target()
		if not quarry.is_empty():
			quarry.hp=float(quarry.max_hp)*.4
			ticks(2.9)
	elif id=="saturn":
		game.player=m.gate_entrance(game)
		ticks(m.gate_seconds()+.1)
	elif id=="uranus":
		game.player=m.resonance_position(game,0)+Vector2(-70.,28.)
		game.rhythm.hits+=1;ticks(.05)
	else:
		game.player=m.beacon+Vector2(63.,38.);ticks(6.)
	game.camera.position=Vector2(game.player).lerp(m.beacon,.5)
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	game.simulation_only=false
	game.ui.root_control.show();game.ui.refresh();game.queue_redraw()
	await frames(6)
	await RenderingServer.frame_post_draw
	save_frame(root.get_texture().get_image(),id)
	game.simulation_only=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input()
	game.settings.master=0.;game.apply_audio()
	await verify_workshop()
	verify_outer()
	if DisplayServer.get_name()!="headless":
		for id in ["jupiter","saturn","uranus","neptune"]:await capture_outer(id)
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V83_OUTER_WORKSHOP ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
