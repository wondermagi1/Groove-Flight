extends RefCounted
## A wave owns one moving front. Rendering and swept hits use the same samples.
const IDS=["silk_wave","corona_fault","tide_wave"]
const PROFILES={
	"silk_wave":{"visual_class":"ribbon_wave","reach":1520.,"half":.63,"cap":28,"half_width":7.,"color":Color("9bf4df"),"secondary":Color("ed93ff"),"detail":"双翼错峰铺出青紫流带。整条折脊随惯性前行和摆动，实际扫到的舰体才受伤"},
	"corona_fault":{"visual_class":"pressure_front","reach":1640.,"half":PI,"cap":32,"half_width":9.,"color":Color("ffcb79"),"secondary":Color("ff78b4"),"detail":"金粉月牙波面从发射点分段外扩，波脊扩宽而段间留缝。暂留的内圈余波只显示实际走过的轮廓"},
	"tide_wave":{"visual_class":"ribbon_wave","reach":900.,"half":.24,"cap":16,"half_width":5.,"color":Color("71dcff"),"secondary":Color("a5f4ec"),"detail":"机头依次推出左右两道短弧波脊，边飞边展开并轻微摆动，只有波脊经过的舰体才会受伤"},
}
const FRONT_POINTS=13
const SAMPLE_INTERVAL=.048
const HISTORY_SIZE=4

static func setup(b: Dictionary,index: int,count: int,forward: Vector2,origin: Vector2,time: float) -> void:
	var kind=str(b.kind)
	var profile: Dictionary=PROFILES[kind]
	var phase=float(b.flight_phase)
	var grain=sin(phase)
	var wing=-1. if index%2==0 else 1.
	var pair=index/2
	var axis: Vector2
	var cruise_scale=1.14
	var muzzle_speed=.66
	if kind=="silk_wave":
		var opening=.19+.10*sin(time*2.4+pair*.56)+grain*.06
		axis=forward.rotated(wing*opening)
		b.at=origin+axis*32.+forward.orthogonal()*wing*(32.+10.*grain)
		b.wave_span=86.+12.*grain
		b.curve_rate=wing*(.15+.06*grain)
		b.launch_delay=minf(.52,pair*.055+absf(grain)*.02)
		cruise_scale=1.04
		muzzle_speed=.78
	elif kind=="tide_wave":
		var pairs=ceili(float(count)*.5)
		var fraction=float(pair)/maxf(1.,pairs-1)
		var offset_side=0. if count==1 else wing
		axis=forward.rotated(offset_side*(.064+.061*fraction)+grain*.018)
		b.at=origin+forward*27.+forward.orthogonal()*offset_side*(17.+14.*fraction)
		b.wave_span=49.+4.*grain
		b.curve_rate=wing*(.072+.057*grain)
		var delivery=minf(.42,.105*(count-1))
		b.launch_delay=delivery*float(index)/maxf(1.,count-1)
		cruise_scale=1.
		muzzle_speed=.84
	else:
		var band=index/10
		var sector=index%10
		var ring_count=mini(10,count-band*10)
		axis=forward.rotated(TAU*sector/ring_count+band*.28+time*.25+grain*.035)
		b.at=origin+axis*(48.+band*13.)
		b.wave_span=minf(.61,TAU/ring_count*.44)
		b.curve_rate=(.045+grain*.028)*(1. if band%2==0 else -1.)
		b.launch_delay=minf(.52,band*.132+sector*.009+absf(grain)*.025)
	var cruise=Vector2(b.v).length()*cruise_scale
	b.v=axis*cruise*muzzle_speed
	b.flight_axis=axis
	b.flight_cruise=cruise
	b.wave_heading=axis.angle()
	b.wave_half_width=float(profile.half_width)
	b.radius=b.wave_half_width
	b.wave_history=[]
	b.wave_clock=0.
	b.color=Color(b.color).lerp(Color(profile.secondary),(.18+.15*absf(grain)) if index%2==0 else .64)
	b.trail_points=[Vector2(b.at)];b.trail_clock=0.

static func front(b: Dictionary,at: Vector2,scale: float=1.) -> PackedVector2Array:
	var points=PackedVector2Array()
	var direction=Vector2.from_angle(float(b.wave_heading))
	var side=direction.orthogonal()
	var age=float(b.age)
	var phase=float(b.flight_phase)
	var span=float(b.wave_span)
	var distance=float(b.travelled)
	var radius=maxf(42.,distance+48.)
	var kind=str(b.kind)
	var unfurl=lerpf(.56,1.,smoothstep(0.,.32,age))
	var aperture=minf(span,(90.+distance*.12)/radius)
	for i in range(FRONT_POINTS):
		var t=2.*i/(FRONT_POINTS-1)-1.
		if kind=="silk_wave":
			var ripple=(sin(t*3.4+phase-age*7.)-sin(phase-age*7.))*16.
			var curl=pow(absf(t),2.)*-34.+ripple
			points.append(at+(side*t*span*unfurl+direction*curl*unfurl)*scale)
		elif kind=="tide_wave":
			var opening=lerpf(.24,1.,smoothstep(0.,.23,age))
			var ripple=sin(t*PI)*sin(phase-age*8.)*7.
			var curl=-17.*t*t+ripple
			points.append(at+(side*t*span+direction*curl)*opening*scale)
		else:
			var bulge=sin(t*6.+phase-age*5.)*5.*t
			var spoke=direction.rotated(t*aperture)*(radius+bulge)
			points.append(at+(spoke-direction*radius)*scale)
	return points

static func record(b: Dictionary,previous: PackedVector2Array,delta: float,scale: float=1.) -> void:
	var velocity=Vector2(b.v)
	if velocity.length_squared()>1.:
		b.wave_heading=lerp_angle(float(b.wave_heading),velocity.angle(),1.-exp(-delta*10.))
	b.wave_clock=float(b.wave_clock)+delta
	if float(b.wave_clock)>=SAMPLE_INTERVAL:
		b.wave_clock=fposmod(float(b.wave_clock),SAMPLE_INTERVAL)
		b.wave_history.append(previous)
		if b.wave_history.size()>HISTORY_SIZE:b.wave_history.pop_front()
	b.wave_front=front(b,Vector2(b.at),scale)

static func sweep_bounds(before: PackedVector2Array,after: PackedVector2Array) -> Rect2:
	var bounds=Rect2(after[0],Vector2.ZERO)
	for i in range(after.size()):
		bounds=bounds.expand(after[i]).expand(before[i])
	return bounds

static func _triangle(p: Vector2,a: Vector2,b: Vector2,c: Vector2) -> bool:
	if absf((b-a).cross(c-a))<.0001:return false
	var x=(b-a).cross(p-a)
	var y=(c-b).cross(p-b)
	var z=(a-c).cross(p-c)
	return (x>=0. and y>=0. and z>=0.) or (x<=0. and y<=0. and z<=0.)

static func _near_segment(p: Vector2,radius_squared: float,a: Vector2,b: Vector2) -> bool:
	return p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,a,b))<=radius_squared

static func swept_hit(p: Vector2,radius: float,before: PackedVector2Array,after: PackedVector2Array) -> bool:
	var radius_squared=radius*radius
	for i in range(1,after.size()):
		var a=before[i-1];var b=before[i];var c=after[i];var d=after[i-1]
		if _triangle(p,a,b,c) or _triangle(p,a,c,d):return true
		if _near_segment(p,radius_squared,a,b) or _near_segment(p,radius_squared,b,c) or _near_segment(p,radius_squared,c,d) or _near_segment(p,radius_squared,d,a):return true
	return false
