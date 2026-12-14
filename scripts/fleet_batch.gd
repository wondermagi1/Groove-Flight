extends Node2D
## Instanced, filled aircraft for large fleets. Eight shared meshes replace
## thousands of per-aircraft canvas commands while retaining role silhouettes.
const TYPES=["mote","armor","shooter","dart","splitter","sentinel","lance","mirror"]
const CAPACITY=1024
const CHASSIS=Color("101b2c")
const ALLOY=Color("cbc6e5")
const ENEMY_LIGHT=Color("ff7ea5")
const NOZZLE_LIGHT=Color("9ddaff")
var fleets: Dictionary={}
var counts: Dictionary={}
var active_count: int=0
var depth_material: ShaderMaterial

func _ready() -> void:
	depth_material=ShaderMaterial.new(); depth_material.shader=preload("res://shaders/fleet_depth.gdshader"); material=depth_material
	for kind in TYPES:
		var fleet=MultiMesh.new()
		fleet.transform_format=MultiMesh.TRANSFORM_2D
		fleet.use_colors=true; fleet.use_custom_data=true; fleet.mesh=make_mesh(kind)
		fleet.instance_count=CAPACITY; fleet.visible_instance_count=0
		fleets[kind]=fleet; counts[kind]=0

# The eight recipes are baked once into triangle meshes. UV.x is deck height.
# UV.y distinguishes walls, flat paint, two lamp circuits and sloped panels.
class Hull:
	const INK=Color("211b37")
	const TITANIUM=Color("9382af")
	const PEARL=Color("ece9ff")
	var vertices=PackedVector3Array()
	var colors=PackedColorArray()
	var uvs=PackedVector2Array()

	func vertex(p: Vector2,color: Color,height: float,surface: float) -> void:
		vertices.append(Vector3(p.x,p.y,0.))
		colors.append(color)
		uvs.append(Vector2(height,surface))

	func plate(points: Array,color: Color,side: float=1.) -> void:
		var polygon=PackedVector2Array()
		for p in points:polygon.append(Vector2(p[0],p[1]*side))
		var triangles=Geometry2D.triangulate_polygon(polygon)
		if color==CHASSIS:
			for index in triangles:vertex(polygon[index],Color.WHITE,-1.,5.)
			for i in polygon.size():
				var a=polygon[i]
				var b=polygon[(i+1)%polygon.size()]
				var normal=(b-a).orthogonal().angle()
				for item in [[a,0.],[b,0.],[a,1.],[a,1.],[b,0.],[b,1.]]:
					vertex(item[0],Color("81789e"),item[1],normal)
		var surface=8. if color==ENEMY_LIGHT else (7. if color==NOZZLE_LIGHT else 5.)
		for index in triangles:vertex(polygon[index],color,1. if color==CHASSIS else 1.04,surface)

	func stripe(a: Vector2,b: Vector2,width: float,color: Color,side: float=1.) -> void:
		var n=(b-a).orthogonal().normalized()*width*.5
		plate([a-n,b-n,b+n,a+n],color,side)

	# Raised ridge. Duplicate the ridge point per face to keep the seams sharp.
	func facet(points: Array,ridge: Vector2,tint: Color,side: float=1.) -> void:
		var center=ridge*Vector2(1.,side)
		for i in points.size():
			var p=points[i]
			var q=points[(i+1)%points.size()]
			var a=Vector2(p[0],p[1]*side)
			var b=Vector2(q[0],q[1]*side)
			var normal=(b-a).orthogonal()
			if normal.dot(a-center)<0.:normal=-normal
			var surface=14.+normal.angle()
			vertex(a,tint.darkened(.11),1.04,surface)
			vertex(b,tint,1.04,surface)
			vertex(center,tint.lightened(.19),1.12,surface)

	func engine(x: float,y: float,side: float) -> void:
		plate([[x,y-.14],[x+.31,y-.18],[x+.52,y-.04],[x+.39,y+.13],[x,y+.15]],INK,side)
		facet([[x+.09,y-.11],[x+.31,y-.14],[x+.49,y-.04],[x+.35,y+.08],[x+.09,y+.11]],Vector2(x+.21,y),TITANIUM,side)
		for dx in [.18,.28]:
			stripe(Vector2(x+dx,y-.08),Vector2(x+dx+.04,y+.06),.046,INK,side)
		stripe(Vector2(x+.01,y-.105),Vector2(x+.01,y+.105),.11,NOZZLE_LIGHT,side)
		stripe(Vector2(x-.015,y-.072),Vector2(x-.015,y+.072),.045,Color.WHITE,side)

	func canopy(x: float,span: float) -> void:
		# The nested glass and reflection remain legible at a 10-pixel radius.
		plate([[x+.51,0],[x+.20,-span],[x-.31,-span*.93],[x-.46,0],[x-.31,span*.93],[x+.20,span]],INK)
		facet([[x+.46,0],[x+.18,-span*.87],[x-.27,-span*.80],[x-.36,0],[x-.27,span*.80],[x+.18,span*.87]],Vector2(x,0),TITANIUM)
		plate([[x+.36,0],[x+.11,-span*.7],[x-.19,-span*.66],[x-.31,0],[x-.19,span*.66],[x+.11,span*.7]],Color("12162e"))
		plate([[x+.26,0],[x+.07,-span*.49],[x-.15,-span*.47],[x-.22,0],[x-.12,span*.44],[x+.10,span*.40]],ENEMY_LIGHT)
		plate([[x+.26,0],[x+.10,span*.40],[x-.12,span*.44],[x-.18,span*.19]],Color("a7376d"))
		stripe(Vector2(x-.12,-span*.32),Vector2(x+.04,-span*.29),.055,PEARL)

	func bake() -> ArrayMesh:
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=vertices
		arrays[Mesh.ARRAY_COLOR]=colors
		arrays[Mesh.ARRAY_TEX_UV]=uvs
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		return mesh

static func make_mesh(kind: String) -> ArrayMesh:
	var h=Hull.new()
	var ink=Hull.INK
	var metal=Hull.TITANIUM
	var pearl=Hull.PEARL
	var light=ENEMY_LIGHT
	match kind:
		"mote","dart":
			var wing=1.2 if kind=="mote" else .75
			h.plate([[1.45,0],[-.7,-wing],[-1.,-.65],[-.6,0],[-1.,.65],[-.7,wing]],CHASSIS)
			for side in [-1.,1.]:
				h.facet([[1.29,0],[-.65,wing*.88],[-.88,.61],[-.40,.06]],Vector2(-.27,wing*.50),ALLOY,side)
				h.stripe(Vector2(.73,wing*.22),Vector2(-.68,wing*.83),.048,pearl,side)
				if kind=="mote":
					h.plate([[-.77,.72],[-.61,.97],[.26,.47],[-.31,.52]],ink,side)
					h.stripe(Vector2(-.66,.82),Vector2(-.23,.64),.09,light,side)
				else:
					h.plate([[-.92,.66],[-.09,.39],[-.39,.29],[-.75,.31]],metal,side)
					h.stripe(Vector2(-.79,.57),Vector2(.10,.34),.09,light,side)
				h.engine(-.88,.37,side)
			h.facet([[1.31,0],[.09,-.28],[-.71,0],[.09,.28]],Vector2(.48,0),ALLOY)
			h.canopy(.10,.34 if kind=="mote" else .28)
		"armor":
			h.plate([[1.12,0],[.79,-.69],[-.54,-.94],[-1.,-.38],[-1.,.38],[-.54,.94],[.79,.69]],CHASSIS)
			for side in [-1.,1.]:
				h.facet([[.97,.04],[.72,.60],[.16,.70],[.34,.19]],Vector2(.62,.38),ALLOY,side)
				h.facet([[.08,.72],[-.51,.84],[-.87,.42],[-.25,.28],[.18,.38]],Vector2(-.26,.59),metal,side)
				h.stripe(Vector2(-.49,.75),Vector2(.05,.65),.06,pearl,side)
				h.stripe(Vector2(.74,.18),Vector2(.57,.52),.115,light,side)
				h.engine(-.94,.30,side)
			h.canopy(-.06,.44)
		"shooter":
			h.plate(hex(Vector2.ZERO,1.),CHASSIS)
			h.facet(hex(Vector2.ZERO,.87),Vector2(-.28,0),metal)
			for side in [-1.,1.]:
				h.engine(-.79,.32,side)
				h.plate([[-.20,.22],[1.27,.22],[1.27,.52],[.01,.60]],ink,side)
				h.facet([[-.15,.28],[1.23,.27],[1.23,.46],[.08,.54]],Vector2(.24,.39),ALLOY,side)
				h.stripe(Vector2(.51,.32),Vector2(1.06,.32),.065,pearl,side)
				h.stripe(Vector2(1.20,.27),Vector2(1.20,.48),.095,light,side)
			h.canopy(.02,.34)
		"splitter":
			for side in [-1.,1.]:
				var center=Vector2(-.10,side*.46)
				h.plate(hex(center,.67),CHASSIS)
				h.facet(hex(center,.55),center,ALLOY)
				h.plate(hex(center,.32),ink)
				h.plate(hex(center,.205),light)
				h.stripe(center+Vector2(-.10,-.11),center+Vector2(.06,-.11),.043,pearl)
				h.facet([[.28,.05],[.40,.30],[1.08,.58],[.78,.06]],Vector2(.72,.22),metal,side)
				h.engine(-.78,.44,side)
			h.stripe(Vector2(-.50,0),Vector2(.68,0),.21,ink)
			h.stripe(Vector2(-.40,0),Vector2(.61,0),.08,ALLOY)
		"sentinel":
			h.plate(hex(Vector2.ZERO,.9),CHASSIS)
			h.facet(hex(Vector2.ZERO,.75),Vector2(.32,0),metal)
			for side in [-1.,1.]:
				h.plate([[.7,.40],[.97,.7],[-.30,1.13],[-.93,.63]],ink,side)
				h.facet([[.65,.46],[.84,.66],[-.32,1.04],[-.81,.66]],Vector2(-.13,.76),ALLOY,side)
				h.stripe(Vector2(.63,.62),Vector2(-.39,.85),.12,light,side)
				h.stripe(Vector2(.12,.58),Vector2(.26,.86),.08,ink,side)
				h.engine(-.80,.34,side)
			h.canopy(.13,.39)
		"lance":
			h.plate([[1.72,0],[.45,-.25],[-.8,-.9],[-1.3,-.5],[-.95,0],[-1.3,.5],[-.8,.9],[.45,.25]],CHASSIS)
			for side in [-1.,1.]:
				h.facet([[.35,.15],[-.76,.78],[-1.12,.47],[-.68,.09]],Vector2(-.60,.46),ALLOY,side)
				h.stripe(Vector2(-.78,.63),Vector2(.11,.22),.08,light,side)
				h.plate([[-.25,.32],[.86,.27],[.86,.49],[-.11,.53]],ink,side)
				h.stripe(Vector2(-.13,.41),Vector2(.75,.38),.108,ALLOY,side)
				h.stripe(Vector2(.78,.30),Vector2(.78,.47),.11,light,side)
				h.engine(-1.16,.41,side)
			h.facet([[1.58,0],[.44,-.18],[-.78,-.19],[-.91,0],[-.78,.19],[.44,.18]],Vector2(.41,0),ALLOY)
			h.canopy(-.11,.28)
		"mirror":
			for side in [-1.,1.]:
				h.plate([[.64,.14],[-.04,.82],[-1.04,.72],[-.96,.36],[-.4,.39],[-.1,.20]],CHASSIS,side)
				h.facet([[.48,.21],[-.07,.73],[-.93,.63],[-.84,.43],[-.33,.43]],Vector2(-.14,.54),ALLOY,side)
				h.plate(hex(Vector2(-.22,.54),.19),ink,side)
				h.plate(hex(Vector2(-.22,.54),.119),light,side)
				h.stripe(Vector2(-.87,.55),Vector2(-.51,.57),.074,pearl,side)
				h.engine(-.98,.51,side)
			h.facet([[.96,0],[.34,-.18],[-.6,-.18],[-.92,0],[-.6,.18],[.34,.18]],Vector2(.16,0),ALLOY)
			h.canopy(.06,.28)
	return h.bake()

static func hex(at: Vector2,radius: float) -> Array:
	var points=[]
	for i in range(6):points.append(at+Vector2.from_angle(i*TAU/6.)*radius)
	return points

func update_fleet(enemies: Array,bounds: Rect2) -> void:
	if fleets.is_empty(): return
	active_count=0
	for kind in TYPES: counts[kind]=0
	for enemy in enemies:
		var kind=str(enemy.kind)
		if bool(enemy.get("mission_node",false)):continue
		if enemy.hp<=0 or not fleets.has(kind) or not bounds.has_point(enemy.at): continue
		var index=int(counts[kind]); var mesh: MultiMesh=fleets[kind]
		if index>=CAPACITY: continue
		var transform=Transform2D(float(enemy.angle),enemy.at).scaled_local(Vector2.ONE*float(enemy.radius))
		mesh.set_instance_transform_2d(index,transform)
		var objective_target=enemy.has("mission_target") and not bool(enemy.get("mission_target_unit",false))
		mesh.set_instance_custom_data(index,Color(float(enemy.angle),1. if objective_target else 0.,0.,0.))
		mesh.set_instance_color(index,Color.WHITE*(1.+clampf(float(enemy.flash)*12.,0,1.5)))
		counts[kind]=index+1; active_count+=1
	for kind in TYPES: fleets[kind].visible_instance_count=int(counts[kind])
	queue_redraw()

func _draw() -> void:
	for kind in TYPES:
		if int(counts.get(kind,0))>0: draw_multimesh(fleets[kind],null)
