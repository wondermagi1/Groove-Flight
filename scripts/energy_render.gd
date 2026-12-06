extends Node2D
## Independent instanced energy batch;no simulation/damage in the renderer.
const EFFECT=preload("res://shaders/weapon_effect.gdshader")
const V70=preload("res://scripts/v70_weapon_materials.gd")
const CAPACITY=16384
var instances: MultiMeshInstance2D
var v70_instances: MultiMeshInstance2D
var rendered: int=0
func _ready() -> void:
	var quad=QuadMesh.new(); quad.size=Vector2.ONE
	instances=_layer(quad,EFFECT)
	v70_instances=_layer(quad,V70.EFFECT)
func _layer(quad: QuadMesh,shader: Shader) -> MultiMeshInstance2D:
	var mesh=MultiMesh.new(); mesh.transform_format=MultiMesh.TRANSFORM_2D; mesh.use_colors=true; mesh.use_custom_data=true
	mesh.mesh=quad; mesh.instance_count=CAPACITY; mesh.visible_instance_count=0
	var layer=MultiMeshInstance2D.new(); layer.multimesh=mesh
	var material=ShaderMaterial.new(); material.shader=shader; layer.material=material; add_child(layer)
	return layer
func update_packets(packets: Array,now: float,bounds: Rect2) -> void:
	if not is_instance_valid(instances): return
	rendered=0
	var current_count=0
	var legacy_count=0
	for packet in packets:
		if float(packet.until)<=now: continue
		var a=Vector2(packet.a); var b=Vector2(packet.b)
		var rect=Rect2(a,Vector2.ZERO).expand(b).grow(80.)
		if not rect.intersects(bounds): continue
		if rendered>=CAPACITY: break
		var legacy=bool(packet.get("v70_material",false))
		var mesh=v70_instances.multimesh if legacy else instances.multimesh
		var index=legacy_count if legacy else current_count
		var axis=b-a; var age=clampf((now-float(packet.born))/float(packet.duration),0.,1.)
		var size_value=Vector2(maxf(1.,axis.length()),float(packet.width)*6.)
		mesh.set_instance_transform_2d(index,Transform2D(axis.angle(),(a+b)*.5).scaled_local(size_value))
		mesh.set_instance_color(index,Color(packet.color))
		mesh.set_instance_custom_data(index,Color(.2 if packet.electric else 0.,age,.95,float(packet.seed)))
		if legacy:legacy_count+=1
		else:current_count+=1
		rendered+=1
	instances.multimesh.visible_instance_count=current_count
	v70_instances.multimesh.visible_instance_count=legacy_count
