extends Control
const UI=preload("res://scripts/ui_materials.gd")
var game
var font: SystemFont
var style: StyleBoxFlat
var hover: Control
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE;set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font=UI.font();style=UI.surface(Color(UI.INK,.68),Color(UI.LINE,.45),5,0)
	hover=Control.new();hover.mouse_filter=Control.MOUSE_FILTER_PASS;add_child(hover)
func panel_rect() -> Rect2:
	var view=get_viewport_rect().size;var x=22.;var y=138.
	if game.tutorial_active:y=260.
	if game.panel_visible("panel_attributes","combat") or game.panel_visible("panel_status","combat"):x=(view.x-276.)*.5;y=200. if not game.tutorial_active else 270.
	return Rect2(x,y,276.,66. if game.mission.planet=="mercury" or game.expedition.enabled else 48.)
func _process(_dt: float) -> void:
	visible=game.state=="combat" and game.mission.enabled
	if visible:
		var rect=panel_rect();hover.position=rect.position;hover.size=rect.size
		hover.tooltip_text=str(game.mission.spec().title)+"\n"+game.mission.caption(game)+"\n"+str(game.mission.spec().hint)
		queue_redraw()
func _fit(value: String,text_size: int,width: float) -> String:
	while value.length()>2 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size).x>width:value=value.left(value.length()-2)+"…"
	return value
func _draw() -> void:
	if not visible:return
	var m=game.mission;var view=get_viewport_rect().size;var scale_value=clampf(float(game.settings.text_scale),.85,1.2)
	var rect=panel_rect();var width=rect.size.x;draw_style_box(style,rect)
	var color: Color=game.planet_rules.accent
	var caption=m.caption(game);var line_y=36.
	var objective: Vector2=m.objective_position(game) if not m.complete() and m.available(game) else Vector2.INF
	if game.expedition.enabled:
		line_y=56.
		var hint=str(m.spec().hint)
		if m.role()=="patrol" and not m.complete():hint=m.patrols.hint(float(game.music.timeline))
		if not m.complete():
			match m.role():
				"escort":
					if m.planet=="venus" and m.convoy_turning():
						hint="内圈已跟上 · 全速过弯" if game.player.distance_to(m.beacon)<=game.BALANCE.VENUS_TURN_ESCORT_RADIUS else "贴近内圈恢复艇速"
					elif m.planet=="neptune":hint="跟住艇体光圈，拦截来袭敌机" if m.escort_moving else "进入护送圈，勘测艇才会前进"
				"defend":
					if m.relay_counterattack():hint="反扑正在靠近阵列 · 留在圈内拦截"
				"storm_chase":
					hint=m.storm.hint(game.music.timeline,game.player)
					color=m.STORM.ART.RED if m.storm.urgent else m.STORM.ART.JET
				"gates":
					if m.capture<m.gate_seconds():hint="在入口圈校准 · 拦截可提速"
					else:hint="沿绿色方向穿过两座航门柱之间"
				"resonance":
					var inside=game.player.distance_to(objective)<=m.PLATE_RADIUS
					hint="命中琴键给当前区域充能" if inside else "进入发亮的共振圈"
				"collect":
					if m.planet=="neptune":
						hint="扫描进行中" if game.player.distance_to(m.beacon)<=m.sample_radius() else "进入扫描圈继续回收记录"
		if m.planet=="mercury" and not m.complete():
			var gap=game.player.distance_to(m.beacon)
			match m.guard_phase:
				0:hint="圈内接通 %d%%"%clampi(roundi(m.capture/.8*100.),0,100) if gap<=m.sample_radius() else "沿箭头接近信标 · %dm"%roundi(gap)
				1:
					if gap>game.BALANCE.BEACON_GUARD_RADIUS:hint="计时暂停 · 距防区 %dm"%ceili(gap-game.BALANCE.BEACON_GUARD_RADIUS)
					elif m.done==0:hint=game.expedition.beacon_phase_hint(game)
					else:hint="在防区内拦截敌机"
				2:hint="进入金色内环领取星屑"
		if m.timed_objective() and m.objective_secured:
			caption="核心已击破" if m.role()=="destroy" else "航段目标已达成"
			hint="保护勘测艇，等待补给开放" if m.role()=="escort" else "保持机动，掩护至补给开放"
			objective=Vector2.INF
		elif m.timed_objective() and not m.complete() and is_inf(m.active_deadline()):
			hint="抵达后开始 60 秒任务"
		if m.complete():
			caption="旗舰交战" if game.wave==game.wave_count() else "目标完成 · 前往旗舰坐标"
			hint="击破旗舰后撤离"
			if game.wave<game.wave_count():
				objective=game.expedition.boss_site
				if m.planet=="jupiter" and m.storm.passed<m.storm.pads.size():
					hint="穿过青色加速带 · 追上风暴王冠"
		var depot: Dictionary=game.expedition.nearest_open_dock(game.player)
		if not depot.is_empty():
			var distance: float=game.player.distance_to(depot.at)
			if distance<=game.expedition.DOCK_RADIUS:
				hint=game.binding_name("interact")+" · 补给站 · 购买与强化"
			elif not game.visible_world().grow(-55.).has_point(depot.at):
				_draw_supply_bearing(depot.at,distance)
		draw_string(font,rect.position+Vector2(10,44),_fit(hint,roundi(12.*scale_value),width-20.),HORIZONTAL_ALIGNMENT_LEFT,width-20.,roundi(12.*scale_value),UI.MUTED)
	elif m.planet=="mercury":
		color=Color("abedff");line_y=56.
		caption="航标采样 · %d/3"%m.done
		var hint="击破旗舰后撤离" if m.complete() else ("第%d波开放下一航标"%m.unlock_wave() if not m.available(game) else ("圈内移动采样 · %d%%"%roundi(m.capture/.8*100.) if game.player.distance_to(m.beacon)<=m.sample_radius() else "沿箭头接近航标 · %dm"%roundi(game.player.distance_to(m.beacon))))
		draw_string(font,rect.position+Vector2(10,44),_fit(hint,roundi(12.*scale_value),width-20.),HORIZONTAL_ALIGNMENT_LEFT,width-20.,roundi(12.*scale_value),UI.MUTED)
		for i in range(3):draw_circle(rect.position+Vector2(width-42.+i*12.,19),3.,color if i<m.done else (UI.GOLD if i==m.done and m.available(game) else UI.LINE))
	draw_string(font,rect.position+Vector2(10,23),_fit(caption,roundi(14.*scale_value),width-65. if m.planet=="mercury" and not game.expedition.enabled else width-20.),HORIZONTAL_ALIGNMENT_LEFT,width-20.,roundi(14.*scale_value),UI.TEXT)
	draw_line(rect.position+Vector2(10,line_y),rect.position+Vector2(width-10.,line_y),Color(UI.LINE,.6),2.)
	draw_line(rect.position+Vector2(10,line_y),rect.position+Vector2(10.+(width-20.)*m.progress(),line_y),color,2.)
	if objective!=Vector2.INF and not game.visible_world().grow(-60.).has_point(objective):
		var screen: Vector2=game.get_global_transform_with_canvas()*objective
		var edge=screen.clamp(Vector2(55,260),view-Vector2(55,190));var axis=(screen-view*.5).normalized();var side=axis.orthogonal()
		if game.rhythm_required():
			var dock: Rect2=preload("res://scripts/rhythm_tiles.gd").dock_rect(view).grow(28.)
			if dock.has_point(edge):edge.y=dock.position.y-16.
		draw_circle(edge,22.,Color(UI.INK,.65));draw_arc(edge,22.,0,TAU,24,Color(color,.7),1.5,true)
		draw_colored_polygon(PackedVector2Array([edge+axis*13.,edge-axis*9.+side*8.,edge-axis*9.-side*8.]),color)
		if m.planet=="mercury" or game.expedition.enabled:
			var distance="%dm"%roundi(game.player.distance_to(objective));var w=font.get_string_size(distance,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
			draw_string(font,edge+Vector2(-w*.5,38),distance,HORIZONTAL_ALIGNMENT_LEFT,-1,12,UI.TEXT)

func _draw_supply_bearing(site: Vector2,distance: float) -> void:
	var transform: Transform2D=game.get_global_transform_with_canvas()
	var origin: Vector2=transform*game.player
	var direction=origin.direction_to(transform*site)
	var pin=origin+direction*78.
	draw_circle(pin,10.,Color(UI.INK,.82))
	draw_arc(pin,10.,0.,TAU,24,UI.GOLD,1.5,true)
	draw_line(pin-Vector2(5,0),pin+Vector2(5,0),UI.GOLD,2.)
	draw_line(pin-Vector2(0,5),pin+Vector2(0,5),UI.GOLD,2.)
	var label="补给 %dm"%roundi(distance)
	var start=pin+Vector2(-font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x*.5,24.)
	draw_string_outline(font,start,label,HORIZONTAL_ALIGNMENT_LEFT,-1,12,3,UI.INK)
	draw_string(font,start,label,HORIZONTAL_ALIGNMENT_LEFT,-1,12,UI.GOLD)
