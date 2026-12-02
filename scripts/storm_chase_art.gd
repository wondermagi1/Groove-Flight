extends RefCounted
const JET=Color("74f3e0")
const GOLD=Color("ffc276")
const RED=Color("ff7199")
const IVORY=Color("fff0c9")
const INK=Color("20182e")
const BRONZE=Color("98565e")
const UI=preload("res://scripts/ui_materials.gd")

static func plate(c: CanvasItem,points: PackedVector2Array,body: Color,edge: Color) -> void:
	c.draw_colored_polygon(points,body)
	c.draw_polyline(points+PackedVector2Array([points[0]]),edge,1.4,true)

static func wing(c: CanvasItem,side: float) -> void:
	var root=Vector2(-15.,side*24.)
	for feather in range(3):
		var anchor=root+Vector2(-15.*feather,side*feather*5.)
		var tip=anchor+Vector2(-18.-11.*feather,side*(54.-feather*5.))
		var knuckle=anchor+Vector2(22.,side*(16.-feather))
		var seam=anchor+Vector2(-12.,side*13.)
		var facet=PackedVector2Array([anchor,knuckle,tip,seam])
		c.draw_polygon(facet,PackedColorArray([Color("6a4056"),IVORY,Color("f69d85"),Color("a55c85")]))
		c.draw_polygon(PackedVector2Array([knuckle,tip,seam]),PackedColorArray([Color("cf919d"),Color("864a75"),Color("482d55")]))
		c.draw_polyline(facet+PackedVector2Array([anchor]),GOLD,1.6,true)
		c.draw_line(knuckle.lerp(tip,.13),knuckle.lerp(tip,.72),IVORY,2.2,true)
		c.draw_line(seam.lerp(tip,.19),seam.lerp(tip,.65),Color("f492bb"),1.8,true)
		c.draw_circle(anchor+Vector2(3.,side*4.),3.,RED)
	var pod=Vector2(-43.,side*36.)
	plate(c,PackedVector2Array([pod+Vector2(28,0),pod+Vector2(4,9),pod+Vector2(-23,7),pod+Vector2(-25,-6),pod+Vector2(9,-8)]),Color("56324e"),BRONZE)
	c.draw_line(pod+Vector2(-23,-5),pod+Vector2(-23,5),JET,3.,true)

static func flagship(c,at: Vector2,rotation: float,scale_value: float,now: float,burning: bool,shield: bool,exposed: bool=false) -> void:
	c.draw_set_transform(at,rotation,Vector2.ONE*scale_value)
	var t=0. if c.fx.reduced else now
	var heat=JET if shield else RED
	for side in [-1.,1.]:
		var port=Vector2(-67.,side*36.)
		var reach=(77. if burning else 35.)+5.*sin(t*9.+side)
		var flare=PackedVector2Array([port+Vector2(1,-7),port+Vector2(-reach*.5,-5),port+Vector2(-reach,0),port+Vector2(-reach*.5,5),port+Vector2(1,7)])
		c.draw_circle(port,15.,Color(heat,.08))
		c.draw_polygon(flare,PackedColorArray([IVORY,Color(heat,.54),Color(RED,0.),Color(heat,.54),IVORY]))
		c.draw_line(port,port+Vector2(-reach*.64,0),IVORY,2.4,true)
		wing(c,side)
	var hull=PackedVector2Array([Vector2(94,0),Vector2(43,-20),Vector2(9,-29),Vector2(-41,-26),Vector2(-65,-12),Vector2(-59,0),Vector2(-65,12),Vector2(-41,26),Vector2(9,29),Vector2(43,20)])
	plate(c,hull,INK,GOLD)
	for side in [-1.,1.]:
		plate(c,PackedVector2Array([Vector2(88,0),Vector2(34,side*16.),Vector2(7,side*20.),Vector2(22,side*5.)]),Color("d19585") if side<0. else BRONZE,IVORY)
		c.draw_line(Vector2(-47,side*17.),Vector2(-19,side*19.),GOLD,2.5,true)
		var window=PackedVector2Array([Vector2(69,side*2.),Vector2(39,side*11.),Vector2(21,side*9.),Vector2(34,side*3.)])
		c.draw_polygon(window,PackedColorArray([Color("ecffff"),JET,Color("31677f"),Color("5994af")]))
		for vent in range(4):
			var p=Vector2(-41.+vent*6.,side*11.)
			c.draw_line(p,p+Vector2(3.,side*4.),RED,1.7,true)
	var core=Vector2(-4.,0.)
	var reactor=JET if exposed else GOLD
	c.draw_circle(core,28.,Color(reactor,.11))
	c.draw_circle(core,23.,Color("402741"))
	c.draw_arc(core,23.,0.,TAU,48,BRONZE,3.,true)
	for tooth in range(10):
		var spoke=Vector2.from_angle(tooth*TAU/10.-t*.35)
		c.draw_line(core+spoke*23.,core+spoke*20.,IVORY,1.7,true)
	for petal in range(3):
		var a=t*.9+petal*TAU/3.
		c.draw_arc(core,16.,a,a+1.49,16,reactor,3.,true)
	c.draw_colored_polygon(PackedVector2Array([core+Vector2(12,0),core+Vector2(0,-7),core+Vector2(-12,0),core+Vector2(0,7)]),IVORY)
	c.draw_circle(core,4.,Color("fffdf1"))
	if shield:
		for arc in range(3):
			var a=t*.28+arc*TAU/3.
			c.draw_arc(Vector2.ZERO,99.,a,a+1.32,26,Color(GOLD,.45),1.5,true)
	c.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if shield:
		var font=UI.role_font()
		var pos=at+Vector2(-82.,-102.*scale_value)
		c.draw_string_outline(font,pos,"风暴王冠",HORIZONTAL_ALIGNMENT_CENTER,164,16,4,INK)
		c.draw_string(font,pos,"风暴王冠",HORIZONTAL_ALIGNMENT_CENTER,164,16,IVORY)

static func pad(c,at: Vector2,angle: float,state: int,now: float) -> void:
	c.draw_set_transform(at,angle,Vector2.ONE)
	var intensity: float=[.20,1.,.50][state]
	var tint=Color(JET,intensity)
	var rim=Color(JET,.33*intensity)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-86,-60),Vector2(68,-60),Vector2(95,0),Vector2(68,60),Vector2(-86,60),Vector2(-60,0)]),Color(JET,.065*intensity))
	for side in [-1.,1.]:
		var y=side*60.
		c.draw_polyline(PackedVector2Array([Vector2(-90,y*.68),Vector2(-67,y),Vector2(50,y),Vector2(81,y*.60)]),rim,5.,true)
		c.draw_line(Vector2(-49,y),Vector2(-21,y),tint,3.,true)
	for i in range(3):
		var x=-46.+i*39.
		var points=PackedVector2Array([Vector2(x-9.,-22.),Vector2(x+9.,0.),Vector2(x-9.,22.)])
		c.draw_polyline(points,Color(JET,intensity*(.50+.5*(.5+.5*cos(now*5.-i*1.9)))),4.,true)
	c.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)

static func draw_course(c,chase,view: Rect2,now: float) -> void:
	var t=0. if c.fx.reduced else now
	# Small baked sections are culled before drawing. Keep the jet transparent
	# enough that rhythm notes and combat projectiles retain their contrast.
	for i in range(chase.course.size()-1):
		var point: Vector2=chase.course[i]
		if not view.has_point(point):continue
		var next: Vector2=chase.course[i+1]
		var axis=point.direction_to(next)
		var side=axis.orthogonal()
		for sign_value in [-1.,1.]:
			var bank=side*sign_value*138.
			c.draw_line(point+bank,point.lerp(next,.82)+bank,Color(JET,.17),1.4,true)
			c.draw_line(point+bank*1.09,point+bank*1.09+axis*15.,Color(GOLD,.34),2.,true)
	for i in range(chase.pads.size()):
		var d: float=chase.pads[i]
		var point: Vector2=chase.curve.sample_baked(d)
		if view.has_point(point):pad(c,point,point.direction_to(chase.curve.sample_baked(d+8.)).angle(),1 if i==chase.passed else (0 if i<chase.passed else 2),t)
	var end: Vector2=chase.course[-1]
	if not view.grow(450.).has_point(end):return
	var tint: Color=[Color("edbb78"),Color("e28193"),Color("cea5fc")][chase.leg]
	for arm in range(3+chase.leg):
		var points=PackedVector2Array()
		for k in range(34):
			var u=k/33.
			var angle=arm*TAU/(3.+chase.leg)+u*2.7+t*.045
			points.append(end+Vector2.from_angle(angle)*(140.+u*470.)*Vector2(1.,.76))
		c.draw_polyline(points,Color(tint,.075),8.,true)
		c.draw_polyline(points,Color(tint,.18),1.5,true)

static func escape_wake(c,path: Curve2D,distance: float,view: Rect2) -> void:
	for i in range(14):
		var start=maxf(0.,distance-65.-i*45.)
		var finish=maxf(0.,start-45.)
		if start<=finish:break
		var a=path.sample_baked(start)
		var b=path.sample_baked(finish)
		if not view.has_point(a):continue
		var side=b.direction_to(a).orthogonal()*38.
		var bright=1.-float(i)/14.
		for sign_value in [-1.,1.]:
			c.draw_line(a+side*sign_value,b+side*sign_value,Color(JET,.27*bright),10.*bright,true)
			c.draw_line(a+side*sign_value,b+side*sign_value,Color(IVORY,.78*bright),2.,true)

static func dock_frame(c,at: Vector2,sector: int,open: bool,saturn: bool) -> void:
	var tint=GOLD if open else Color("a0a0b7",.65)
	var tilt=.28 if saturn else -.28
	c.draw_set_transform(at,tilt,Vector2(1.,.64))
	for i in range(4 if saturn else 3):
		var a=TAU*i/(4. if saturn else 3.)
		c.draw_arc(Vector2.ZERO,90.,a,a+.87,20,tint,4.,true)
		c.draw_arc(Vector2.ZERO,100.,a+.14,a+.74,16,Color(tint,.34),1.5,true)
	c.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if not open:
		c.draw_string(UI.role_font(),at+Vector2(-75,8),"第 %d 段完成后开放"%sector,HORIZONTAL_ALIGNMENT_CENTER,150,14,tint)
