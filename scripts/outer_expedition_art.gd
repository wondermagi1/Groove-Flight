extends RefCounted
const MODELS=preload("res://scripts/expedition_models.gd")
const SHAPE=preload("res://scripts/navigation_beacon.gd")

static func gate(canvas: CanvasItem,at: Vector2,axis: Vector2,ready: bool,tint: Color) -> void:
	var side=axis.orthogonal()
	for sign_value in [-1.,1.]:
		var pylon=at+side*sign_value*175.
		MODELS.deck(canvas,pylon,28.,9.,Color("404766"),Color("9a9fb9"))
		var jaw=pylon-side*sign_value*30.
		var tip=jaw+axis*35.
		canvas.draw_line(pylon+axis*8.,pylon+axis*42.,Color("2d3350"),11.,true)
		canvas.draw_circle(pylon+axis*43.,4.,Color(tint,.92 if ready else .42))
		var plate=PackedVector2Array([jaw-axis*24.,tip,tip+side*sign_value*13.,pylon-axis*27.])
		canvas.draw_colored_polygon(plate,Color("4b5068"))
		SHAPE.edge(canvas,plate,Color(tint,.82),1.8)
		canvas.draw_line(jaw-axis*22.,tip,tint if ready else Color(tint,.43),3.,true)
	if ready:
		canvas.draw_dashed_line(at-side*145.,at+side*145.,Color(tint,.47),2.,11.,true)

static func crystal(canvas: CanvasItem,at: Vector2,tint: Color,radius: float,filled: int,total: int,active: bool,done: bool,pulse: float) -> void:
	var light=tint if active or done else Color(tint,.42)
	var footprint=39. if active else 31.
	MODELS.deck(canvas,at,footprint,8.,Color("354363"),Color(light,.8))
	var face=at+Vector2(0.,-15.)
	var prism=PackedVector2Array([face+Vector2(0,-28),face+Vector2(16,-7),face+Vector2(10,15),face+Vector2(0,22),face+Vector2(-10,15),face+Vector2(-16,-7)])
	canvas.draw_colored_polygon(prism,Color(tint.darkened(.71),.95))
	SHAPE.edge(canvas,prism,light,2.2)
	canvas.draw_line(prism[0],prism[3],light,2.5 if active else 1.5,true)
	canvas.draw_arc(at,radius,0.,TAU,64,Color(light,.40 if active else .21),1.5,true)
	if active or done:
		for tick in range(total):
			var angle=-PI*.5+TAU*float(tick)/float(total)
			canvas.draw_arc(at,radius-9.,angle,angle+TAU*.61/float(total),12,tint if tick<filled else Color(tint,.23),3.,true)
	if active and pulse>0.:
		canvas.draw_arc(at,radius+5.+(1.-pulse)*10.,0.,TAU,48,Color(tint,pulse*.6),2.,true)

static func scanner(canvas: CanvasItem,at: Vector2,tint: Color,reach: float,fill: float,now: float,reduced: bool) -> void:
	MODELS.deck(canvas,at,39.,9.,Color("31475e"),Color("94b8d1"))
	var dish=at+Vector2(0.,-42.)
	canvas.draw_line(at+Vector2(-16.,7.),dish,Color("51677f"),7.,true)
	canvas.draw_line(at+Vector2(16.,7.),dish,Color("6f879e"),5.,true)
	canvas.draw_arc(dish,25.,PI*.10,PI*.95,18,Color("476a82"),8.,true)
	canvas.draw_arc(dish,25.,PI*.10,PI*.95,18,tint,2.5,true)
	canvas.draw_line(dish,dish+Vector2(0.,25.),tint,2.,true)
	canvas.draw_circle(dish,4.5,tint)
	canvas.draw_arc(at,reach,0.,TAU,48,Color(tint,.22),1.5,true)
	canvas.draw_arc(at,reach,-PI*.5,-PI*.5+fill*TAU,48,tint,3.,true)
	if not reduced:
		var heading=Vector2.from_angle(now*1.35)
		canvas.draw_line(at+heading*46.,at+heading*reach,Color(tint,.46),1.4,true)
