extends "res://tests/v95_endless_events.gd"
const ARSENAL=preload("res://scripts/arsenal_loadout.gd")

func verify_board() -> void:
	var board=ARSENAL.new()
	board.configure_live_rules()
	var original=board.slots.duplicate()
	check(board.track_count()==3 and original.size()==24 and not board.can_move_module(original[2],24),"Unpurchased D slots reject drops")
	check(board.unlock_extra_track() and not board.unlock_extra_track(),"One expansion per run")
	check(board.slots.slice(0,24)==original and board.slots.slice(24).count(-1)==8,"Keep the first 24 cells and append eight empty cells")
	var rail=board.add_module("rail",24)
	check(rail>0 and not board.can_move_module(rail,31) and not board.can_move_module(rail,23),"No multicolumn spill between tracks or past D8")
	check(board.move_module(rail,11) and board.equipped_head(original[11])==24 and board.valid(),"Two-cell swap between B and D")
	check(board.unequip(25) and board.equipped_head(original[11])==-1 and board.valid(),"Uninstall through a tail cell")
	for at in range(24,32):
		var uid=board.add_module("pulse",at)
		var events=board.schedule(at-24).filter(func(row):return row.track==3)
		check(uid>0 and events.size()==1 and events[0].uid==uid and events[0].source_slot==at and events[0].eligible,"Each D head fires in its own column "+str(at))
	var copy=board.clone()
	check(copy.track_count()==4 and copy.slots==board.slots and copy.valid(),"Clone preserves full 32-cell layout")
	copy.unequip(31)
	check(board.slots[31]>0,"Preview copy cannot change D8")
	var before=board.slots.duplicate()
	board.slots.pop_back()
	check(not board.valid() and not board.unlock_extra_track(),"Corrupt 31-cell board is rejected")
	board.slots.assign(before)
	board.reset()
	check(board.track_count()==3 and board.valid() and board.slots==original,"Reset returns to live starters")

func fly(expanded: bool) -> Dictionary:
	launch()
	if expanded:
		check(game.loadout.unlock_extra_track(),"Enable D in live sequencer")
		for at in [24,26,31]:game.loadout.add_module("pulse",at)
	game.refresh_loadout_stats()
	game.rhythm.reset(0.,true)
	game.rhythm.stage=2
	var signature={}
	var lanes_ok=true
	for i in range(201):
		game.music.timeline=i*.05
		game.rhythm_tick()
		for cue in game.rhythm.notes:
			signature[cue.id]=[cue.required,cue.kind,cue.end]
			if cue.required.max()>2:lanes_ok=false
	check(lanes_ok and not signature.is_empty(),"Only J/K/L gestures in active song")
	var ordinary=[]
	var extra=[]
	var reduced=false
	for record in game.fire_log:
		if record.track<3:
			ordinary.append([record.uid,record.deadline,record.count])
		else:
			extra.append(record)
			if record.deadline>=6. and record.count>0 and record.count<record.full_count:reduced=true
	if expanded:
		check(reduced,"D uses the same six-second ammo settlement after missed notes")
		check(game.rhythm.salvos.any(func(s):return s.track==3),"Automatic D salvos retain the actual track index")
	return {"notes":signature,"ordinary":ordinary,"extra":extra}

func verify_firing() -> void:
	var old=fly(false)
	var new=fly(true)
	check(old.notes==new.notes and old.ordinary==new.ordinary,"Adding D preserves notes and original scheduled shots")
	check(old.extra.is_empty() and not new.extra.is_empty() and not old.ordinary.is_empty(),"Additional weapons fire without new inputs")
	facts.simulated_seconds=10.
	facts.original=old.ordinary.size()
	facts.additional=new.extra.size()
	facts.notes=new.notes.size()
	launch()
	check(game.loadout.slots.size()==24,"Restarting endless does not grant D")
	game.loadout.unlock_extra_track()
	start("mercury")
	check(game.loadout.slots.size()==24 and game.loadout.track_count()==3,"No carryover to campaign")

func capture(name: String) -> void:
	await frames(6)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v97-track"+name+".png")==OK,"Save track view "+name)

func verify_display() -> void:
	var screen=game.ui.arsenal
	check(screen.step_cells.size()==32,"Four visible rows in "+screen.mode)
	var last=screen.step_cells.back().get_global_rect()
	var panel=screen.panel_rects.sequencer
	check(panel.encloses(last) and last.size.y>18. and last.end.y<root.size.y,"D8 stays inside sequencer and window")
	if screen.mode=="combat":
		var keyboard=preload("res://scripts/rhythm_tiles.gd").dock_rect(root.size)
		check(not keyboard.intersects(panel) and not screen.can_drop(game.loadout.slots[24],25),"Combat HUD stays clear of keyboard and cannot edit")
	else:
		check(not is_instance_valid(screen.content.find_child("LabStart",true,false)) and not is_instance_valid(screen.content.find_child("Panel_配装试射",true,false)),"Shop has no preview panel")
		var scroll=screen.content.find_child("ShopOffersScroll",true,false)
		for i in 6:
			var card=screen.content.find_child("ShopOffer_%d"%i,true,false)
			var lock=screen.content.find_child("ShopLock_%d"%i,true,false)
			check(scroll.get_global_rect().encloses(card.get_global_rect()) and card.get_global_rect().encloses(lock.get_global_rect()),"Offer and lock visible "+str(i))
		var market=screen.content.find_child("EndlessMarketOpen",true,false)
		var reroll=screen.content.find_child("ArsenalReroll",true,false)
		check(is_instance_valid(market) and market.is_visible_in_tree() and not market.get_global_rect().intersects(reroll.get_global_rect()),"Extreme shop reachable next to reroll")

func verify_ui() -> void:
	launch()
	game.wave=19
	game.state="reward"
	game.reward_taken=true
	game.dust=500
	game.shop_offers=game.loadout.make_shop(game.rng,19,[],3,3,1.,"",-1,true)
	game.simulation_only=false
	game.ui.root_control.show()
	game.ui.refresh()
	await frames(5)
	check(game.ui.arsenal.content.find_child("EndlessMarketOpen",true,false)==null,"No premature market entry")
	game.wave=20
	game.endless_cleared=true
	game.loadout.unlock_extra_track()
	var uid=game.loadout.add_module("pulse",-2)
	game.loadout.add_module("rail",28)
	game.ui.refresh()
	await frames(5)
	var cell=game.ui.arsenal.step_cells[24]
	var drag={"grooveflight_module":uid}
	check(cell._can_drop_data(Vector2.ZERO,drag),"D1 accepts real inventory data")
	cell._drop_data(Vector2.ZERO,drag)
	await capture("-compact")
	check(game.loadout.equipped_head(uid)==24 and game.editing_changed,"D1 drop commits through game transaction")
	verify_display()
	root.size=Vector2i(1600,900);root.content_scale_size=root.size
	game.ui.refresh()
	await capture("")
	verify_display()
	game.open_editor()
	await frames(5)
	check(game.state=="editor" and is_instance_valid(game.ui.arsenal.content.find_child("LabStart",true,false)),"Independent editor retains the lab")
	game.lab.begin_preview()
	check(game.lab.arena.loadout.valid() and game.lab.arena.loadout.slots[24]==uid,"Trial clone contains D1")
	game.lab.toggle_track(3,true)
	check(game.standard_music.track_mutes==[true,true,true,false],"Fourth preview track can be selected")
	game.standard_music.track_mutes.fill(false)
	game.lab.deactivate()
	game.state="combat"
	game.ui.refresh()
	await capture("-hud")
	verify_display()
	finished=true

func run() -> void:
	verify_board()
	if "--track-unit" in OS.get_cmdline_user_args():
		print("V97_TRACK_UNIT ",JSON.stringify({"checks":checks,"failures":failures}))
		quit(0 if failures.is_empty() else 1)
		return
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_firing()
	await verify_ui()
	check(finished and facts.has("additional"),"All scenarios completed")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V97_TRACK ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
