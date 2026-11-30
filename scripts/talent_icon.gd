extends Control
## Icons use the same 52-unit grid at card and inspector sizes.
const FRAME=[Vector2(-16,-22),Vector2(16,-22),Vector2(22,-16),Vector2(22,16),Vector2(16,22),Vector2(-16,22),Vector2(-22,16),Vector2(-22,-16)]
var talent_id=""
var ink=Color.WHITE

func configure(id: String,tint: Color) -> void:
	talent_id=id
	ink=tint
	queue_redraw()

func stroke(points: Array,closed: bool=false) -> void:
	var line=PackedVector2Array(points)
	if closed:line.append(line[0])
	draw_polyline(line,ink,1.9,true)

func dot(at: Vector2) -> void:
	draw_circle(at,2.1,ink)

func ring(at: Vector2,radius: float) -> void:
	draw_arc(at,radius,0.,TAU,36,ink,1.7,true)

func _draw() -> void:
	draw_set_transform(size*.5,0.,Vector2.ONE*minf(size.x,size.y)/52.)
	var rim=PackedVector2Array(FRAME)
	draw_colored_polygon(rim,Color(ink,.11))
	rim.append(rim[0])
	draw_polyline(rim,Color(ink,.48),1.2,true)
	match talent_id:
		"hull":
			stroke([Vector2(0,-16),Vector2(14,-9),Vector2(13,3),Vector2(8,11),Vector2(0,16),Vector2(-8,11),Vector2(-13,3),Vector2(-14,-9)],true)
			stroke([Vector2(-6,-1),Vector2(6,-1)])
			stroke([Vector2(0,-7),Vector2(0,5)])
		"armor":
			for offset in [-8.,0.,8.]:
				stroke([Vector2(-13,offset-4.),Vector2(0,offset+2.),Vector2(13,offset-4.),Vector2(13,offset),Vector2(0,offset+6.),Vector2(-13,offset)],true)
		"repair":
			ring(Vector2.ZERO,13.)
			stroke([Vector2(-10,1),Vector2(-5,1),Vector2(-2,-7),Vector2(3,7),Vector2(6,1),Vector2(10,1)])
		"drive":
			stroke([Vector2(-15,10),Vector2(-8,-9),Vector2(0,0),Vector2(8,-9),Vector2(15,10)])
			stroke([Vector2(-5,9),Vector2(0,-4),Vector2(5,9)])
			dot(Vector2(0,13))
		"firepower":
			ring(Vector2.ZERO,10.)
			for side in [-1.,1.]:
				stroke([Vector2(0,8.*side),Vector2(0,16.*side)])
				stroke([Vector2(8.*side,0),Vector2(16.*side,0)])
			dot(Vector2.ZERO)
		"magazine":
			stroke([Vector2(-15,2),Vector2(15,2),Vector2(12,11),Vector2(-12,11)],true)
			for x in [-9.,0.,9.]:
				stroke([Vector2(x-2.,1),Vector2(x-2.,-8),Vector2(x,-12),Vector2(x+2.,-8),Vector2(x+2.,1)])
		"penetrator":
			stroke([Vector2(-14,-9),Vector2(-4,-9),Vector2(1,-2),Vector2(9,-13)])
			stroke([Vector2(-14,9),Vector2(-5,9),Vector2(1,2),Vector2(9,13)])
			stroke([Vector2(-14,0),Vector2(13,0),Vector2(7,-5)])
			stroke([Vector2(13,0),Vector2(7,5)])
		"precision":
			stroke([Vector2(0,-14),Vector2(14,0),Vector2(0,14),Vector2(-14,0)],true)
			ring(Vector2.ZERO,5.5)
			for y in [-17.,17.]:dot(Vector2(0,y))
		"thruster":
			stroke([Vector2(-12,4),Vector2(-8,-11),Vector2(8,-11),Vector2(12,4)],true)
			for x in [-6.,0.,6.]:stroke([Vector2(x,7),Vector2(x,13 if x!=0. else 17)])
		"capacitor":
			stroke([Vector2(-11,-11),Vector2(11,-11),Vector2(11,11),Vector2(-11,11)],true)
			stroke([Vector2(0,-9),Vector2(-5,1),Vector2(3,1),Vector2(-1,8)])
			for y in [-1.,1.]:stroke([Vector2(-5,11.*y),Vector2(-5,16.*y)])
		"cruise":
			for y in [-11.,0.,11.]:
				stroke([Vector2(-14,y),Vector2(3,y),Vector2(12,y-5.),Vector2(15,y)])
		"phase_skin":
			stroke([Vector2(-13,6),Vector2(-11,-5),Vector2(0,-15),Vector2(11,-5),Vector2(13,6)])
			stroke([Vector2(-9,10),Vector2(0,2),Vector2(9,10)])
			stroke([Vector2(0,-10),Vector2(0,0)])
			dot(Vector2(0,14))
		"tractor":
			draw_arc(Vector2(0,-5),10.,0.,PI,24,ink,2.2,true)
			for x in [-10.,10.]:stroke([Vector2(x,-6),Vector2(x,-13),Vector2(x*.7,-13)])
			dot(Vector2(0,13))
		"survey":
			draw_arc(Vector2.ZERO,13.,PI*.10,PI*1.86,34,ink,1.8,true)
			draw_arc(Vector2.ZERO,7.,PI*.10,PI*1.86,26,ink,1.5,true)
			stroke([Vector2(0,0),Vector2(12,-10)])
			dot(Vector2(-7,-8))
		"drydock":
			stroke([Vector2(-14,-11),Vector2(-14,12),Vector2(14,12),Vector2(14,-11)])
			stroke([Vector2(-6,4),Vector2(0,-11),Vector2(6,4),Vector2(0,1)],true)
			for x in [-16.,16.]:dot(Vector2(x,-12))
		"salvage":
			stroke([Vector2(-14,-11),Vector2(-14,3),Vector2(-6,11)])
			stroke([Vector2(14,-11),Vector2(14,3),Vector2(6,11)])
			stroke([Vector2(0,-9),Vector2(7,-1),Vector2(0,7),Vector2(-7,-1)],true)
			dot(Vector2(0,13))
		"bulkhead":
			stroke([Vector2(-14,-12),Vector2(14,-12),Vector2(14,12),Vector2(-14,12)],true)
			for x in [-7.,7.]:stroke([Vector2(x,-12),Vector2(x,12)])
		"hardplate":
			stroke([Vector2(0,-15),Vector2(15,-6),Vector2(12,9),Vector2(0,15),Vector2(-12,9),Vector2(-15,-6)],true)
			stroke([Vector2(-8,0),Vector2(-3,5),Vector2(8,-6)])
		"medbay":
			stroke([Vector2(-14,-8),Vector2(14,-8),Vector2(14,11),Vector2(-14,11)],true)
			stroke([Vector2(-7,-8),Vector2(-7,-14),Vector2(7,-14),Vector2(7,-8)])
			stroke([Vector2(0,-4),Vector2(0,7)])
			stroke([Vector2(-5,1),Vector2(5,1)])
		"sealant":
			stroke([Vector2(-13,-11),Vector2(13,-11),Vector2(13,11),Vector2(-13,11)],true)
			stroke([Vector2(-9,7),Vector2(-4,-2),Vector2(0,3),Vector2(5,-6),Vector2(9,1)])
		"survival_cell":
			ring(Vector2.ZERO,13.)
			stroke([Vector2(-6,-5),Vector2(0,-10),Vector2(6,-5),Vector2(0,9)],true)
		"chamber":
			stroke([Vector2(-13,-7),Vector2(13,-7),Vector2(13,10),Vector2(-13,10)],true)
			for x in [-6.,6.]:stroke([Vector2(x,-11),Vector2(x,6)])
		"bore":
			for y in [-7.,7.]:stroke([Vector2(-15,y),Vector2(3,y),Vector2(3,y*.5),Vector2(15,y*.5)])
			stroke([Vector2(-10,-12),Vector2(-10,12)])
		"spotter":
			stroke([Vector2(-15,0),Vector2(0,-9),Vector2(15,0),Vector2(0,9)],true)
			ring(Vector2.ZERO,4.)
			dot(Vector2(0,-14))
		"analysis":
			for index in range(3):stroke([Vector2(-13.+index*9.,10),Vector2(-13.+index*9.,3.-index*6.)])
			stroke([Vector2(-14,13),Vector2(14,13)])
		"predictor":
			stroke([Vector2(-15.,9.),Vector2(-7.,0.),Vector2(3.,-5.),Vector2(13.,-12.)])
			stroke([Vector2(5.,-12.),Vector2(13.,-12.),Vector2(13.,-4.)])
			dot(Vector2(11,7))
		"vernier":
			for x in [-8.,8.]:
				stroke([Vector2(x-4.,-7.),Vector2(x+4.,-7.),Vector2(x+5.,4.),Vector2(x-5.,4.)],true)
				stroke([Vector2(x,7),Vector2(x,14)])
		"sprint":
			for x in [-10.,0.,10.]:stroke([Vector2(x-4.,-6.),Vector2(x+2.,0.),Vector2(x-4.,6.)])
		"recovery":
			draw_arc(Vector2.ZERO,12.,-.6,PI*1.43,28,ink,1.8,true)
			stroke([Vector2(-9,-11),Vector2(-1,-12),Vector2(-4,-3)])
		"gyro":
			ring(Vector2.ZERO,12.)
			draw_arc(Vector2.ZERO,17.,-.9,1.1,18,ink,1.6,true)
			stroke([Vector2(-7,7),Vector2(7,-7)])
			dot(Vector2.ZERO)
		"slip":
			stroke([Vector2(-13,10),Vector2(3,-13),Vector2(1,-3),Vector2(12,-3),Vector2(-4,13),Vector2(-2,3)],true)
		"net":
			stroke([Vector2(-14,-13),Vector2(-10,6),Vector2(0,14),Vector2(10,6),Vector2(14,-13)])
			for y in [-6.,1.,7.]:stroke([Vector2(-9,y),Vector2(9,y)])
		"locator":
			stroke([Vector2(0,-14),Vector2(12,-4),Vector2(0,15),Vector2(-12,-4)],true)
			ring(Vector2(0,-4),3.8)
		"quartermaster":
			for x in [-12.,0.,12.]:stroke([Vector2(x-4.,-7.),Vector2(x+4.,-7.),Vector2(x+4.,7.),Vector2(x-4.,7.)],true)
		"refit":
			stroke([Vector2(-14,10),Vector2(0,-11),Vector2(10,-7),Vector2(6,-2),Vector2(1,-3),Vector2(-8,13)],true)
			dot(Vector2(12,9))
		"workshop":
			stroke([Vector2(-13,-6),Vector2(0,-13),Vector2(13,-6),Vector2(13,13),Vector2(-13,13)],true)
			stroke([Vector2(-5,-2),Vector2(5,-2),Vector2(5,8),Vector2(-5,8)],true)
