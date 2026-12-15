extends Control
## Original vector emblems, drawn at the card's scale without texture filtering.
const PLATE := [
	Vector2(-17, -25), Vector2(17, -25), Vector2(25, -17), Vector2(25, 17),
	Vector2(17, 25), Vector2(-17, 25), Vector2(-25, 17), Vector2(-25, -17),
]

var _item_id := ""
var _ink := Color("86d9f2")
var _mythic := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func configure(id: String, tint: Color, mythic: bool = false) -> void:
	_item_id = id
	_ink = tint
	_mythic = mythic
	queue_redraw()

func _stroke(points: Array, tint: Color, width: float = 2.0, close: bool = false) -> void:
	var line := PackedVector2Array(points)
	if close:
		line.append(line[0])
	draw_polyline(line, tint, width, true)

func _facet(points: Array, glint: Color, strength: float = .36) -> void:
	draw_colored_polygon(PackedVector2Array(points), Color(_ink.lerp(glint, .25), strength))
	_stroke(points, glint, 1.8, true)

func _arc(at: Vector2, radius: float, start: float, finish: float, tint: Color, width: float = 2.0) -> void:
	draw_arc(at, radius, start, finish, 28, tint, width, true)

func _spark(at: Vector2, reach: float, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -reach), at + Vector2(reach * .42, 0),
		at + Vector2(0, reach), at + Vector2(-reach * .42, 0),
	]), tint)

func _plate(glint: Color) -> void:
	if _mythic:
		for radius in [29., 27.5, 26.]:
			draw_circle(Vector2.ZERO, radius, Color(_ink, .065), true, -1., true)
	draw_colored_polygon(PackedVector2Array(PLATE), Color("171b2c").lerp(_ink, .15 if _mythic else .06))
	_stroke(PLATE, Color(_ink, .76 if _mythic else .54), 1.1, true)
	_stroke([Vector2(-25, -14), Vector2(-25, -17), Vector2(-17, -25), Vector2(-9, -25)], glint, 1.85)
	_stroke([Vector2(25, 14), Vector2(25, 17), Vector2(17, 25), Vector2(9, 25)], Color(_ink, .68), 1.85)
	if _mythic:
		_arc(Vector2.ZERO, 29., .28, 1.27, Color(glint, .52), .95)
		_arc(Vector2.ZERO, 29., PI + .28, PI + 1.27, Color(glint, .52), .95)
		_spark(Vector2(25, -25), 4.2, glint)
		_spark(Vector2(-25, 25), 3.0, _ink)

func _draw() -> void:
	var scale_factor := minf(size.x, size.y) / 64.
	if scale_factor <= 0.:
		return
	draw_set_transform(size * .5, 0., Vector2.ONE * scale_factor)
	var glint := _ink.lerp(Color("fff5e7"), .58)
	_plate(glint)
	match _item_id:
		"entry_shield":
			_facet([Vector2(-16,-9), Vector2(0,-16), Vector2(16,-9), Vector2(12,7), Vector2(0,17), Vector2(-12,7)], glint)
			_stroke([Vector2(-8,-5), Vector2(0,-9), Vector2(8,-5), Vector2(6,4), Vector2(0,9), Vector2(-6,4)], _ink, 1.4, true)
			_spark(Vector2.ZERO, 5., glint)
		"long_dash":
			_stroke([Vector2(-13,5), Vector2(-13,-13), Vector2(8,-17), Vector2(8,0)], glint)
			_arc(Vector2(-16,5), 4., 0., TAU, _ink, 2.5)
			_arc(Vector2(5,0), 4., 0., TAU, _ink, 2.5)
			_stroke([Vector2(-11,16), Vector2(4,12), Vector2(16,4)], _ink, 2.6)
			_stroke([Vector2(10,3), Vector2(16,4), Vector2(14,10)], glint)
		"star_dividend":
			for center in [Vector2(-8, 7), Vector2(3, 11), Vector2(12, 3)]:
				_arc(center, 6.1, 0., TAU, _ink, 2.7)
			_spark(Vector2(-1,-8), 9., glint)
			_spark(Vector2(15,-10), 3.1, _ink)
		"armor_mesh":
			for y in [-9., 0., 9.]:
				_facet([Vector2(-16,y), Vector2(-8,y-4), Vector2(8,y-4), Vector2(16,y), Vector2(8,y+4), Vector2(-8,y+4)], glint, .17 if y != 0. else .41)
			_stroke([Vector2(-8,-13), Vector2(-2,-4), Vector2(8,4), Vector2(5,13)], _ink, 1.65)
		"field_medkit","reserve_repair":
			_facet([Vector2(-17,-7), Vector2(-12,-12), Vector2(12,-12), Vector2(17,-7), Vector2(17,12), Vector2(-17,12)], glint, .23)
			_stroke([Vector2(-6,-13), Vector2(-6,-17), Vector2(6,-17), Vector2(6,-13)], _ink, 1.7)
			_stroke([Vector2(-7,1), Vector2(7,1)], glint, 4.)
			_stroke([Vector2(0,-6), Vector2(0,8)], glint, 4.)
		"quick_thrusters":
			for x in [-9., 9.]:
				_facet([Vector2(x-5,-5), Vector2(x-3,-15), Vector2(x+3,-15), Vector2(x+5,-5)], glint)
				_facet([Vector2(x-4,-1), Vector2(x+4,-1), Vector2(x,15)], _ink, .61)
			_stroke([Vector2(-7,-5), Vector2(7,-5)], glint, 2.4)
		"echo_magnet":
			_arc(Vector2(0,-3), 12.7, 0., PI, glint, 4.1)
			for side in [-1., 1.]:
				_stroke([Vector2(side*13,-3), Vector2(side*13,-13), Vector2(side*8,-13)], glint, 3.4)
			_spark(Vector2(0,-4), 5.8, _ink)
			_stroke([Vector2(-5,17), Vector2(0,13), Vector2(5,17)], _ink, 1.7)
		"calibrated_sight":
			_arc(Vector2.ZERO, 11.2, 0., TAU, glint)
			_spark(Vector2.ZERO, 5.3, glint)
			for angle in [0., PI*.5, PI, PI*1.5]:
				draw_line(Vector2.from_angle(angle)*15., Vector2.from_angle(angle)*20., _ink, 1.8, true)
		"steady_feed":
			for x in [-11., 0., 11.]:
				_facet([Vector2(x-4,6), Vector2(x-4,-6), Vector2(x,-14), Vector2(x+4,-6), Vector2(x+4,6)], glint, .24 if x != 0. else .52)
			_stroke([Vector2(-17,9), Vector2(-14,14), Vector2(14,14), Vector2(17,9)], _ink, 2.1)
		"perfect_repair":
			_arc(Vector2.ZERO, 15.3, .42, 5.58, glint, 1.85)
			_stroke([Vector2(-13,2), Vector2(-7,2), Vector2(-3,-7), Vector2(3,8), Vector2(7,-2), Vector2(13,-2)], glint, 2.35)
			_spark(Vector2(13,-11), 5., _ink)
		"guard_break":
			_facet([Vector2(-17,-9), Vector2(-2,-15), Vector2(-6,-4), Vector2(-1,0), Vector2(-7,11), Vector2(-14,7)], glint)
			_facet([Vector2(5,-14), Vector2(15,-8), Vector2(12,8), Vector2(0,16), Vector2(5,4), Vector2(1,0)], glint, .21)
			_spark(Vector2(16,9), 4.0, _ink)
			_spark(Vector2(-14,15), 3.5, _ink)
		"supply_cache","reserve_stars":
			_facet([Vector2(-17,-5), Vector2(0,-11), Vector2(17,-5), Vector2(17,12), Vector2(-17,12)], glint, .31)
			_stroke([Vector2(-17,-3), Vector2(0,3), Vector2(17,-3)], _ink, 1.9)
			_spark(Vector2(0,3), 5.8, glint)
			_stroke([Vector2(-9,-11), Vector2(-5,-16), Vector2(5,-16), Vector2(9,-11)], glint, 1.9)
		"reprise_engine":
			for y in [-7., 7.]:
				_facet([Vector2(-15,y-4), Vector2(6,y-4), Vector2(16,y), Vector2(6,y+4), Vector2(-15,y+4), Vector2(-10,y)], glint, .38)
			_arc(Vector2.ZERO, 15.4, -2.12, -1.0, _ink, 1.75)
			_spark(Vector2(18,0), 7., glint)
		"breach_wings":
			_facet([Vector2(-19,10), Vector2(-17,-5), Vector2(-6,-13), Vector2(-4,3), Vector2(-10,9)], glint, .52)
			_facet([Vector2(19,10), Vector2(17,-5), Vector2(6,-13), Vector2(4,3), Vector2(10,9)], glint, .52)
			_spark(Vector2(0,0), 15.5, glint)
			_arc(Vector2.ZERO, 17.5, .72, 2.42, _ink, 1.8)
		"stardust_reactor":
			_facet([Vector2(-15,-7), Vector2(0,-18), Vector2(15,-7), Vector2(15,7), Vector2(0,18), Vector2(-15,7)], glint, .25)
			_arc(Vector2.ZERO, 8.8, 0., TAU, _ink, 1.7)
			_spark(Vector2.ZERO, 7.6, glint)
			for x in [-19., 19.]:
				_spark(Vector2(x,0), 4., glint)
		"aegis_core":
			_facet([Vector2(0,-18), Vector2(16,-7), Vector2(13,9), Vector2(0,18), Vector2(-13,9), Vector2(-16,-7)], glint, .32)
			_arc(Vector2.ZERO, 10.2, 0., TAU, _ink, 2.)
			_stroke([Vector2(-5,0), Vector2(-1,4), Vector2(6,-4)], glint, 2.65)
			_stroke([Vector2(-18,6), Vector2(-15,13), Vector2(-8,17)], _ink, 1.6)
			_stroke([Vector2(18,6), Vector2(15,13), Vector2(8,17)], _ink, 1.6)
		"redline_drive":
			_facet([Vector2(0,-20), Vector2(12,6), Vector2(0,1), Vector2(-12,6)], glint, .56)
			_facet([Vector2(0,6), Vector2(4,11), Vector2(0,20), Vector2(-4,11)], _ink, .62)
			for side in [-1., 1.]:
				_stroke([Vector2(side*17,11), Vector2(side*15,-1), Vector2(side*10,-10)], _ink, 2.0)
		"relay_crown":
			_facet([Vector2(-17,-8), Vector2(-7,-1), Vector2(0,-17), Vector2(7,-1), Vector2(17,-8), Vector2(12,12), Vector2(-12,12)], glint, .47)
			_stroke([Vector2(-11,16), Vector2(11,16)], _ink, 2.2)
			_spark(Vector2(0,4), 5.4, glint)
		"gravity_spool":
			_arc(Vector2.ZERO, 17., -2.83, 1.92, glint, 2.2)
			_arc(Vector2.ZERO, 12.3, -.45, 4.4, _ink, 2.6)
			_arc(Vector2.ZERO, 7.8, -2.38, 1.7, glint, 1.65)
			draw_circle(Vector2.ZERO, 3., glint, true, -1., true)
			_spark(Vector2(-12,-12), 4.2, _ink)
		"phase_lattice":
			_facet([Vector2(-16,-10), Vector2(-6,-15), Vector2(16,9), Vector2(6,14)], glint, .33)
			_facet([Vector2(6,-15), Vector2(16,-10), Vector2(-6,14), Vector2(-16,9)], glint, .44)
			_spark(Vector2.ZERO, 8.4, glint)
			_spark(Vector2(-16,17), 3.5, _ink)
			_spark(Vector2(16,-17), 3.5, _ink)
		_:
			_spark(Vector2.ZERO, 15., glint)
