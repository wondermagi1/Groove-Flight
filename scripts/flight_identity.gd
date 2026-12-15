extends Control
## Vector artwork shared between the menu, results, and instrument readout.
const UI=preload("res://scripts/ui_materials.gd")
var icon=""
var game
var ink=UI.CYAN

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	match icon:
		"brand":_brand()
		"instruments":_instruments()
		"emblem":_wings(Vector2.ZERO,minf(size.x,size.y))
		_:_symbol()

func _wings(origin: Vector2,span: float) -> void:
	draw_set_transform(origin,0.,Vector2.ONE*span/100.)
	for side in [-1.,1.]:
		var x=Vector2.RIGHT*side
		var mid=Vector2(50,0)
		var plane=PackedVector2Array([mid+Vector2(0,2),mid+x*49+Vector2(0,77),mid+x*23+Vector2(0,65),mid+Vector2(0,21)])
		draw_polygon(plane,PackedColorArray([UI.TEXT,UI.CYAN,Color("327896"),UI.TEXT]))
		var fin=PackedVector2Array([mid+x*18+Vector2(0,51),mid+x*30+Vector2(0,90),mid+x*13+Vector2(0,74)])
		draw_colored_polygon(fin,UI.CYAN)
	for i in 3:
		var point=Vector2(44.+i*6.,49.-(i%2)*12.)
		draw_line(point,point+Vector2(0.,29.+(i%2)*27.),UI.GOLD,3.4,true)
	draw_set_transform(Vector2.ZERO)

func _brand() -> void:
	var span=size.y*.76
	_wings(Vector2(0.,size.y*.09),span)
	var left=span+17.
	var width=size.x-left
	var font=UI.role_font("title")
	var pt=roundi(width/font.get_string_size("GROOVE FLIGHT",HORIZONTAL_ALIGNMENT_LEFT,-1,100).x*99.)
	var height=minf(size.y*.68,pt)
	draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(-.105,1.),Vector2(left,size.y*.5+height*.10)))
	draw_string(font,Vector2.ZERO,"GROOVE",HORIZONTAL_ALIGNMENT_LEFT,-1,pt,UI.TEXT)
	var split=font.get_string_size("GROOVE ",HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	draw_string(font,Vector2(split,0),"FLIGHT",HORIZONTAL_ALIGNMENT_LEFT,-1,pt,UI.CYAN)
	draw_set_transform(Vector2.ZERO)
	var line_y=size.y*.82
	var mark_size=roundi(size.y*.195)
	draw_string(UI.role_font("body"),Vector2(left,line_y+mark_size*.38),"节 拍 飞 行",HORIZONTAL_ALIGNMENT_LEFT,-1,mark_size,UI.MUTED)
	var head=left+mark_size*6.2
	draw_line(Vector2(head,line_y),Vector2(size.x-58,line_y),Color(UI.CYAN,.36),1.,true)
	for i in 9:
		var stem=[2.,4.,8.,5.,3.,6.,9.,4.,2.][i]
		var mid=Vector2(size.x-47.+i*5.5,line_y)
		draw_line(mid-Vector2(0,stem),mid+Vector2(0,stem),UI.GOLD if i==6 else UI.CYAN,2.,true)

func _instruments() -> void:
	var ratio=clampf(game.health/maxf(1.,game.loadout.max_health),0.,1.)
	var light=UI.CYAN if ratio>.5 else (UI.GOLD if ratio>.26 else UI.ERROR)
	var count=clampi(int(game.loadout.max_health),5,24)
	var stride=184./count
	for i in count:
		var at=Vector2(i*stride,0.)
		draw_rect(Rect2(at,Vector2(stride-2,4.)),Color(UI.LINE,.82))
		var fill=clampf(ratio*count-i,0.,1.)
		if fill>0.:draw_rect(Rect2(at,Vector2((stride-2.)*fill,4.)),light)
	if game.music.timeline<game.player_guard_until or game.shield_points>0.:
		draw_line(Vector2(0,8),Vector2(182,8),Color(UI.CYAN,.85),1.5)
	if game.endless_run:
		var remaining=1.-clampf((game.music.timeline-game.wave_start)/game.wave_profile().seconds,0.,1.)
		var x=-346.
		for i in 20:
			var color=UI.GOLD if (i+1)%5==0 else UI.CYAN
			draw_rect(Rect2(x+i*7.,0.,5.,4.),Color(color,1. if game.wave>i else .27))
		draw_line(Vector2(-178,0),Vector2(-178,4),Color(UI.LINE,.7),1.)
		draw_line(Vector2(-178,2),Vector2(-50,2),Color(UI.LINE,.65),3.)
		draw_line(Vector2(-178,2),Vector2(-178+128.*remaining,2),UI.ERROR if remaining<.2 and game.BALANCE.endless_gate(game.wave) else UI.MUTED,3.)

func _stroke(points: Array,width: float=1.65) -> void:
	var shape=PackedVector2Array()
	for p in points:shape.append(Vector2(p[0],p[1]))
	draw_polyline(shape,ink,width,true)

func _symbol() -> void:
	var center=Vector2(12.,12.)
	match icon:
		"solar":
			draw_arc(center,7.,0.,TAU,32,ink,1.6,true)
			draw_set_transform(center,-.48,Vector2(1.,.27))
			draw_arc(Vector2.ZERO,12.,0.,TAU,40,ink,2.8,true)
		"endless":
			var path=PackedVector2Array()
			for i in 49:
				var a=TAU*i/48.
				path.append(center+Vector2(10.*cos(a),5.4*sin(2.*a)))
			draw_polyline(path,ink,2.,true)
		"hangar":
			_stroke([[2,19],[12,3],[22,19],[12,15],[2,19]])
			_stroke([[12,9],[12,20]])
		"talents":
			for at in [Vector2(12,5),Vector2(4,19),Vector2(20,19)]:
				draw_arc(at,2.6,0.,TAU,14,ink,1.6,true)
				draw_line(center+Vector2(0,1),at.move_toward(center,3.),ink,1.5,true)
		"codex":
			_stroke([[4,4],[20,4],[20,21],[4,21],[4,4]])
			_stroke([[8,4],[8,21]])
			_stroke([[11,9],[17,9]])
			_stroke([[11,13],[15,13]])
		"music_codex":
			for i in 5:
				var v=Vector2(0.,[4,7,10,5,3][i])
				var p=Vector2(4.+i*4.,12)
				draw_line(p-v,p+v,ink,2.,true)
		"settings":
			for i in 3:
				var p=Vector2(4.+i*8.,[9,16,7][i])
				draw_line(Vector2(p.x,3.),Vector2(p.x,21.),ink,1.4,true)
				draw_rect(Rect2(p-Vector2(2.,2.),Vector2(4.,4.)),ink)
		"quit":
			draw_arc(center,9.,-PI*.30,PI*1.30,32,ink,1.7,true)
			_stroke([[12,2],[12,12]],2.)
