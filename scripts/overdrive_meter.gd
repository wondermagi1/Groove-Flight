extends Control
## A clickable companion to the piano. Keep the playfield above the keys clear.
const TILES=preload("res://scripts/rhythm_tiles.gd")
const SKIN=preload("res://scripts/rhythm_skin.gd")
const UI=preload("res://scripts/ui_materials.gd")
var game
var key_name: String

func _ready() -> void:
	var view=get_viewport_rect().size
	var dock=TILES.dock_rect(view)
	var panels: Dictionary=game.ui.arsenal.panel_rects
	var right_edge=panels.buffs.position.x if game.settings.combat_panel_buffs else view.x
	var side_room=right_edge-dock.end.x-24.
	size=Vector2(clampf(side_room,184.,226.),72.)
	position=Vector2(dock.end.x+12.,dock.end.y-size.y)
	if game.settings.combat_panel_sequencer and get_rect().intersects(panels.sequencer):
		position.y=panels.sequencer.position.y-size.y-10.
	if side_room<184.:
		position=Vector2(dock.position.x,dock.position.y-size.y-4.)
		size.x=dock.size.x
	focus_mode=Control.FOCUS_NONE
	key_name=game.binding_name("overdrive")
	var drive=game.overdrive
	tooltip_text="Perfect 蓄能 1 格，每连续 %d 次再加 1 格。\n蓄满后按 %s 或点击此处，%d 秒内齐射伤害 +%d%%。"%[drive.CHAIN_STEP,key_name,drive.DURATION,game.overdrive_bonus_percent()]

func _process(_delta: float) -> void:
	mouse_default_cursor_shape=CURSOR_POINTING_HAND if game.overdrive.ready() else CURSOR_ARROW
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		game.activate_overdrive()
		accept_event()

func _text(value: String,y: float,points: int,ink: Color,right: bool=false,role: String="body") -> void:
	var face=UI.role_font(role)
	var limit=size.x*.5-11.
	var width=face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
	while width>limit and points>10:
		points-=1
		width=face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
	var x=size.x-10.-minf(width,limit) if right else 10.
	draw_string(face,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,limit,points,ink)

func _draw() -> void:
	var drive=game.overdrive
	var now=game.standard_music.input_time()
	var active=drive.active(now)
	var full=drive.ready()
	var remaining=drive.started_at+drive.DURATION-now if active else 0.
	var ink=SKIN.BURST if active else (SKIN.HOLD if full else SKIN.TAP)
	var light=game.overdrive_pulse if active else 0.
	var frame=Rect2(Vector2.ZERO,size)
	draw_colored_polygon(SKIN.cut(frame,6.),Color(SKIN.INK,.80))
	SKIN.outline(self,frame,Color(ink,.90 if active or full else .35),6.)
	if active or full:
		SKIN.gradient(self,frame.grow(-2.),Color(ink,.21+light*.12),Color(ink,.02))
	var points=roundi(16.*clampf(game.settings.text_scale,.9,1.2))
	_text("音乐爆发",22.,points,ink,false,"title")
	_text("%.1f s"%(ceilf(remaining*10.)*.1) if active else key_name,22.,points,SKIN.WHITE,true,"number")
	var unit=(size.x-18.)/drive.CAPACITY
	var fill=remaining/drive.DURATION*drive.CAPACITY if active else float(drive.energy)
	for i in drive.CAPACITY:
		var bar=Rect2(10.+unit*i,31.,unit-2.,8.)
		draw_rect(bar,Color(ink,.20))
		bar.size.x*=clampf(fill-i,0.,1.)
		if bar.has_area():draw_rect(bar,ink.lerp(SKIN.WHITE,light*.45))
	if active or full:
		_text("齐射伤害" if active else "按键或点击",61.,points-2,SKIN.WHITE)
		_text("+%d%%"%game.overdrive_bonus_percent() if active else "立即爆发",61.,points-2,ink,true)
	else:
		_text("Perfect 蓄能",61.,points-2,UI.MUTED)
		_text("%d / %d"%[drive.energy,drive.CAPACITY],61.,points-2,ink,true,"number")
