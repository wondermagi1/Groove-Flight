extends Control
## World art uses the camera's transform. The objective and bearing stay in HUD space.
const UI=preload("res://scripts/ui_materials.gd")
const SKIN=preload("res://scripts/rhythm_skin.gd")
var game
var font: Font
var face: Font
var numbers: Font

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font=UI.role_font("body")
	face=UI.role_font("title")
	numbers=UI.role_font("number")

func _process(_dt: float) -> void:
	if is_queued_for_deletion():return
	var event=game.endless_events
	visible=game.state=="combat" and not event.id.is_empty() and (not event.resolved or game.music.timeline<event.show_until)
	if visible:queue_redraw()

func _hint(event) -> String:
	if event.resolved:return event.summary
	var bonus="    +%d 星屑"%event.REWARD[event.id]
	match event.id:
		"meteor":return "避开橙色落线，穿越陨石群"+bonus
		"gravity":return "冲刺脱离引力场，存活至结束"+bonus
		"treasure":return "沿金线拾取    %d / %d    每颗 +%d 星屑"%[event.collected,event.TREASURE_COUNT,event.TREASURE_VALUE]
		"performance":return "精准率 %s    目标 %d%%"%[event.accuracy(),event.GOAL]+bonus
		"bounty":return "追击并击破标记敌机"+bonus
	return ""

func _draw() -> void:
	var event=game.endless_events
	if event.id.is_empty() or game.state!="combat" or not is_instance_valid(game.ui.arsenal):return
	var now=float(game.music.timeline)
	var ink: Color=event.COLORS[event.id]
	var offset=Vector2(22.,game.ui.arsenal.panel_rects.attributes.position.y+8.)
	if game.settings.combat_panel_attributes or game.settings.combat_panel_status:
		offset.x=game.ui.arsenal.panel_rects.attributes.end.x+14.
	var scale_value=clampf(float(game.settings.text_scale),.85,1.2)
	var box=Rect2(offset,Vector2(354.*maxf(1.,scale_value),76.))
	draw_colored_polygon(SKIN.cut(box,6.),Color(UI.INK,.79))
	draw_rect(Rect2(box.position+Vector2(0,9),Vector2(3,58)),ink)
	var pos=box.position+Vector2(18.,28.)
	var clock="已结束" if event.resolved else ("即将开始" if now<event.starts else "%.1f s"%(ceilf((event.ends-now)*10.)*.1))
	draw_string(face,pos,event.NAMES[event.id],HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(19.*scale_value),ink)
	draw_string(numbers,pos,clock,HORIZONTAL_ALIGNMENT_RIGHT,box.size.x-36.,16,UI.TEXT)
	draw_string(font,pos+Vector2(0.,26.),_hint(event),HORIZONTAL_ALIGNMENT_LEFT,box.size.x-32.,roundi(15.*scale_value),UI.TEXT)
	var remaining=clampf((event.ends-now)/event.DURATION,0.,1.) if not event.resolved else 0.
	var line=box.position+Vector2(18.,65.)
	draw_line(line,line+Vector2(box.size.x-36.,0.),UI.LINE,2.)
	draw_line(line,line+Vector2((box.size.x-36.)*remaining,0.),ink,2.)
	var site=event.guide(game)
	if site==Vector2.INF or event.resolved:return
	var transform_2d: Transform2D=game.get_global_transform_with_canvas()
	var player_at: Vector2=transform_2d*game.player
	var delta=transform_2d*site-player_at
	if delta.length()<145.:return
	var direction=delta.normalized()
	var side=direction.orthogonal()
	var pin=player_at+direction*100.
	draw_colored_polygon(PackedVector2Array([pin+direction*12.,pin-direction*8.+side*8.,pin-direction*4.,pin-direction*8.-side*8.]),ink)

static func draw_world(game) -> void:
	var event=game.endless_events
	var now=float(game.music.timeline)
	if not event.active(now):return
	var reduced=bool(game.settings.reduced_fx)
	var ink: Color=event.COLORS[event.id]
	match event.id:
		"meteor":
			for rock in event.rocks:_draw_rock(game,rock,now,ink,reduced)
		"gravity":
			for at in event.wells:_draw_well(game,at,event.WELL_RADIUS,now,ink,reduced)
		"treasure":
			var last=Vector2.INF
			for gem in event.gems:
				if last!=Vector2.INF and last.distance_to(gem)<250.:
					game.draw_dashed_line(last,gem,Color(ink,.52),2.,14.)
				last=gem
				game.draw_circle(gem,27.,Color(ink,.11))
				SKIN.diamond(game,gem,16.,ink)
				SKIN.diamond(game,gem,12.,Color("975327"))
				SKIN.diamond(game,gem,7.,Color("fff4c2"))
				if not reduced:game.draw_arc(gem,21.,now*2.,now*2.+PI*.9,18,ink,1.6,true)
		"bounty":
			var target: Dictionary=game.by_id.get(event.target_uid,{})
			if target.is_empty():return
			var at: Vector2=target.at
			var radius=float(target.radius)+21.
			for i in 4:
				var a=i*PI*.5+.12
				game.draw_arc(at,radius,a,a+1.3,14,ink,3.3,true)
			var start=at-Vector2(40.,radius+15.)
			game.draw_line(start,start+Vector2(80.,0.),UI.INK,8.)
			game.draw_line(start,start+Vector2(80.*target.hp/target.max_hp,0.),ink,4.)
			SKIN.diamond(game,at-Vector2(0.,radius+34.),10.,ink)

static func _draw_rock(game,rock: Dictionary,now: float,ink: Color,reduced: bool) -> void:
	var age=now-rock.launch
	var at: Vector2=rock.at
	var axis=rock.velocity.normalized()
	var r=float(rock.radius)
	if age<0.:
		var end=at+axis*1350.
		game.draw_line(at,end,Color(ink,.06),r*2.)
		game.draw_dashed_line(at,end,Color(ink,.66),2.,26.)
		for i in 4:
			var p=at+axis*(i*310.+(1.+age)*120.)
			game.draw_polyline(PackedVector2Array([p-axis*12.+axis.orthogonal()*8.,p,p-axis*12.-axis.orthogonal()*8.]),ink,2.,true)
		return
	if not reduced:
		var side=axis.orthogonal()*r*.88
		game.draw_polygon(PackedVector2Array([at+side,at-axis*r*5.,at-side]),PackedColorArray([Color(ink,.46),Color(ink,0.),Color(ink,.46)]))
	var rotation=rock.angle+(0. if reduced else age*.9)
	var rim=PackedVector2Array()
	var core=PackedVector2Array()
	var center=at-axis*r*.14
	for i in 10:
		var spoke=Vector2.from_angle(rotation+i*TAU/10.)
		rim.append(at+spoke*r*(.91+.09*sin(i*2.36+rock.angle)))
		core.append(center+spoke*r*(.63+.12*cos(i*3.7+rock.angle)))
	for i in 10:
		var j=(i+1)%10
		var heat=clampf(.36+.62*axis.dot((rim[i]-at).normalized()),0.,1.)
		var tint=Color("563946").lerp(Color("ffae68"),heat)
		game.draw_colored_polygon(PackedVector2Array([rim[i],rim[j],core[j],core[i]]),tint)
	game.draw_colored_polygon(core,Color("573545"))
	game.draw_colored_polygon(PackedVector2Array([core[1],core[2],core[3],center,core[9]]),Color("946055"))
	game.draw_colored_polygon(PackedVector2Array([core[5],core[6],core[7],center]),Color("76484a"))
	var pit=center.lerp(core[4],.43)
	game.draw_circle(pit,r*.23,Color("39283c"))
	game.draw_arc(pit,r*.23,axis.angle()-.95,axis.angle()+.95,8,Color("e48553"),1.8,true)
	game.draw_polyline(PackedVector2Array([rim[8],core[8],center.lerp(core[9],.35),center]),ink,1.6,true)
	rim.append(rim[0])
	game.draw_polyline(rim,ink,3.,true)
	game.draw_arc(at,r+3.,axis.angle()-.9,axis.angle()+.9,15,Color("ffdb9d"),3.,true)

static func _draw_well(game,at: Vector2,radius: float,now: float,ink: Color,reduced: bool) -> void:
	game.draw_circle(at,radius,Color(ink,.055))
	game.draw_arc(at,radius,0.,TAU,80,Color(ink,.5),2.,true)
	for i in 4:
		var line=PackedVector2Array()
		for j in 28:
			var u=j/27.
			line.append(at+Vector2.from_angle(i*PI*.5+u*2.3+(0. if reduced else now*1.3))*radius*(1.-.92*u))
		game.draw_polyline(line,Color(ink,.50),2.,true)
		var index=14 if reduced else 2+int(fmod(now*14.,22.))
		var dir=(line[index+1]-line[index]).normalized()
		var p=line[index]
		game.draw_polyline(PackedVector2Array([p-dir*14.+dir.orthogonal()*9.,p,p-dir*14.-dir.orthogonal()*9.]),ink,3.,true)
	game.draw_circle(at,37.,Color(ink,.21))
	game.draw_circle(at,23.,UI.INK)
	game.draw_arc(at,23.,0.,TAU,30,ink,3.,true)
