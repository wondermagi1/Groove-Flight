extends SceneTree
## Render the actual fleet shader and elite drawing at camera scale and enlarged.
const BATCH=preload("res://scripts/fleet_batch.gd")
const ART=preload("res://scripts/fleet_art.gd")
const ARRIVAL=preload("res://scripts/enemy_arrival.gd")
const UI=preload("res://scripts/ui_materials.gd")
const SIZE=Vector2i(1470,900)
const ZOOM=.65
const ANGLE=-PI*.22
var checks=0
var failures=[]

class Sheet extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO,SIZE),Color("0b101f"))
		draw_string(UI.role_font("title"),Vector2(45,54),"GROOVE FLIGHT     /     敌机细节",HORIZONTAL_ALIGNMENT_LEFT,-1,30,UI.TEXT)
		draw_string(UI.role_font(),Vector2(725,52),"普通机放大 6 倍　精英机放大 3 倍　　右侧按战斗视角绘制",HORIZONTAL_ALIGNMENT_RIGHT,700,18,UI.MUTED)
		for i in range(9):
			var origin=Vector2(34+i%3*472,82+i/3*264)
			var kind="elite" if i==8 else BATCH.TYPES[i]
			draw_rect(Rect2(origin,Vector2(457,247)),Color("182135"))
			draw_string(UI.role_font("title"),origin+Vector2(253,50),kind.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,24,UI.CYAN)
			for j in range(3):
				var label=["1080p","720p","任务目标"][j]
				if i==8 and j==2:label="受击"
				draw_string(UI.role_font(),origin+Vector2(253,101+j*57),label,HORIZONTAL_ALIGNMENT_LEFT,-1,16,UI.MUTED)
			if i==8:
				ART.draw_enemy(self,origin+Vector2(122,136),42.*ZOOM*3.,ANGLE,kind)
				for j in range(3):
					var scale_factor=ZOOM*(2./3. if j==1 else 1.)
					ART.draw_enemy(self,origin+Vector2(392,95+j*57),42.*scale_factor,ANGLE,kind,.09 if j==2 else 0.)

func check(ok: bool,description: String) -> void:
	checks+=1
	if not ok:failures.append(description)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var gpu=DisplayServer.get_name()!="headless"
	if gpu:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	# Decouple the measurement from window frame borders and desktop DPI.
	var target=SubViewport.new()
	target.size=SIZE
	target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(target)
	var sheet=Sheet.new()
	target.add_child(sheet)
	var batch=BATCH.new()
	sheet.add_child(batch)
	var samples=[]
	var counts={}
	for i in BATCH.TYPES.size():
		var kind=BATCH.TYPES[i]
		var mesh: ArrayMesh=batch.fleets[kind].mesh
		var arrays=mesh.surface_get_arrays(0)
		var vertices=arrays[Mesh.ARRAY_VERTEX]
		counts[kind]=vertices.size()
		check(mesh.get_surface_count()==1 and vertices.size()<1200,"Single bounded mesh "+kind)
		check(vertices.size()==arrays[Mesh.ARRAY_COLOR].size() and vertices.size()==arrays[Mesh.ARRAY_TEX_UV].size(),"Complete material channels "+kind)
		var extent=0.
		for p in vertices:extent=maxf(extent,p.length())
		check(extent<1.9,"Hull envelope "+kind)
		var origin=Vector2(34+i%3*472,82+i/3*264)
		for j in range(4):
			var scale_factor=ZOOM*[6.,1.,2./3.,1.][j]
			var point=origin+(Vector2(122,136) if j==0 else Vector2(392,38+j*57))
			var enemy={"at":point,"angle":ANGLE,"hp":1.,"flash":0.,"kind":kind,"radius":ARRIVAL.hull_radius(kind)*scale_factor}
			if j==3:enemy.mission_target=Vector2.ZERO
			samples.append(enemy)
	var full=[]
	for i in range(1024):full.append(samples[0])
	var bounds=Rect2(Vector2.ZERO,SIZE)
	batch.update_fleet(full,bounds)
	check(batch.active_count==1024 and batch.fleets.mote.visible_instance_count==1024,"Full fleet in one batch")
	check(batch.get_child_count()==0 and batch.fleets.size()==8,"No per-hull nodes")
	var original=samples.duplicate(true)
	batch.update_fleet(samples,bounds)
	check(samples==original and batch.active_count==32,"Rendering preserves combat data")
	if gpu:
		for frame in range(5):await process_frame
		await RenderingServer.frame_post_draw
		var picture=target.get_texture().get_image()
		check(picture.get_size()==SIZE,"Render target resolution")
		var path="res://work/v95-enemy-art.png"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://work"))
		check(picture.save_png(path)==OK,"Save fleet comparison")
		for kind in BATCH.TYPES:
			var mesh: MultiMesh=batch.fleets[kind]
			check(mesh.get_instance_custom_data(1).g==0. and mesh.get_instance_custom_data(3).g==1.,"Task colours "+kind)
	target.queue_free()
	await process_frame
	print("V95_ENEMY_ART ",JSON.stringify({"checks":checks,"failures":failures,"vertices":counts,"gpu":gpu}))
	quit(0 if failures.is_empty() else 1)
