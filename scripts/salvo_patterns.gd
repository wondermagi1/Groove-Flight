extends RefCounted
## Actual deployment/motion of long-charge salvos;never adds projectiles/audio.
const PROFILES={
	"kaleidoscope":{"label":"六瓣旋转甩射花海","reach":2300.},
	"nova":{"label":"三层交错星环","reach":1850.},
	"scatter_prism":{"label":"四斜向绽放羽冠","reach":2050.},
	"recorded_heavy":{"label":"三列交叉攻城齐射","reach":2400.},
	"gilded_helix":{"label":"三重反向螺旋","reach":2150.},
	"weave_cross":{"label":"八翼交织十字阵","reach":2050.},
	"crown_orbit":{"label":"扩展多层星冠","reach":0.,"radius":230.,"ring_gap":52.},
	"stern_fan":{"label":"后射层叠彩虹幕","reach":2050.},
	"dawn_fan":{"label":"前向三瓣羽扇","reach":2050.},
	"tidal_weave":{"label":"四股反相潮汐","reach":2250.},
	"firefly_rain":{"label":"宽幅彩虹扫射幕","reach":2100.},
	"rail_rift":{"label":"交叉羽弹","reach":1740.,"exact_reach":true,"half":.43,"detail":"两侧羽弹错峰向内交会，越过中心后分开；各弹按自身速度和受力留下弧形尾迹"},
	"missile_skein":{"label":"双翼延迟跟踪","reach":1720.,"exact_reach":true,"half":.62,"detail":"导弹从两翼向外错峰抛出，短暂加速后才向敌机转弯，接触后爆破"},
	"nova_tide":{"label":"双重反向潮环","reach":1880.,"exact_reach":true,"detail":"两层反向弯转的能量潮环覆盖四周；内圈先发且较慢，外圈随后高速扩散"},
	"orbit_shear":{"label":"交错椭圆护刃","reach":0.,"inner":119.,"outer":207.,"detail":"两道方向相反的椭圆护刃展开后随战机惯性移动，适合切过近身敌群"},
	"needle_braid":{"label":"三列织针","reach":1090.,"exact_reach":true,"half":.30,"detail":"三列羽弹轮流出膛，左右弹列沿弧线汇入中路，适合补齐步调短的连射"},
	"rebound_disc":{"label":"弧线回收","reach":1220.,"exact_reach":true,"half":.58,"preview_reach":510.,"detail":"光刃向两侧飞出后回收至战机，去程和回程各自扫掠，同一枚光刃只命中同一架敌机一次"},
	"split_comet":{"label":"快慢两梢","reach":1220.,"exact_reach":true,"half":.59,"detail":"第一枚早转向、第二枚绕开更宽角度再追踪；命中触发小范围爆破"}
}
static func _rotate(b: Dictionary,angle: float,guide: bool=true) -> void:
	b.v=Vector2(b.v).rotated(angle);b.flight_axis=Vector2(b.flight_axis).rotated(angle)
	if b.has("stern_launch_axis"):b.stern_launch_axis=Vector2(b.stern_launch_axis).rotated(angle)
	if guide and b.has("stern_axis"):b.stern_axis=Vector2(b.stern_axis).rotated(angle)
static func coverage(kind: String,forward: Vector2,count: int,reach: float) -> Array:
	var result: Array=[]
	if kind=="crown_orbit":
		for ring in range(clampi(ceili(float(count)/10.),3,8)):result.append({"circle":true,"radius":230.+ring*52.})
	elif kind=="orbit_shear":
		result.append({"circle":true,"radius":PROFILES[kind].inner*1.05})
		if count>1:result.append({"circle":true,"radius":PROFILES[kind].outer*1.05})
	elif kind in ["nova","gilded_helix","kaleidoscope","nova_tide"]:result.append({"circle":true,"radius":reach})
	else:
		var axes: Array=[-forward if kind=="stern_fan" else forward]
		var half=deg_to_rad(22. if kind=="recorded_heavy" else (70. if kind in ["stern_fan","dawn_fan"] else 52.))
		if kind=="weave_cross":axes=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT];half=.32
		if kind=="scatter_prism":axes=[Vector2(-1,-1).normalized(),Vector2(1,-1).normalized(),Vector2(-1,1).normalized(),Vector2(1,1).normalized()];half=.82
		var profile: Dictionary=PROFILES.get(kind,{})
		half=float(profile.get("half",half))
		var extent=minf(reach,float(profile.get("preview_reach",reach)))
		for axis in axes:result.append({"circle":false,"axis":axis,"half":half,"radius":extent})
	return result
static func apply(b: Dictionary,kind: String,index: int,count: int,forward: Vector2,origin: Vector2,time: float) -> void:
	if not PROFILES.has(kind):return
	if kind=="kaleidoscope": b.salvo_pattern=PROFILES[kind].label; return
	var lanes=mini(count,8 if count<64 else 12);var row=index/lanes;var lane=index%lanes
	var rows=ceili(float(count)/lanes);var t=float(lane)/maxf(1.,mini(lanes,count-row*lanes)-1)
	var right=Vector2(-forward.y,forward.x)
	b.salvo_pattern=PROFILES[kind].label
	if kind in ["nova","gilded_helix"]:
		var layers=mini(3,count);var layer=index%layers;var rank=index/layers
		var ring_count=ceili(float(count-layer)/layers)
		var angle=forward.angle()+float(rank)*TAU/ring_count+float(layer)*TAU/count+time*.18
		angle+=sin(float(b.flight_phase))*.012
		var axis=Vector2.from_angle(angle)
		b.at=origin+axis*(34.+layer*(18. if kind=="nova" else 24.))
		b.v=axis*Vector2(b.v).length();b.flight_axis=axis
		b.launch_delay=layer*.075+rank*.0012
		b.curve_rate=float(b.curve_rate)*(-1. if layer==1 else 1.)
	elif kind=="scatter_prism":
		var rank=index/4;var arm_count=ceili(float(count-index%4)/4.)
		var opening=(float(rank%8)/maxf(1.,mini(8,arm_count)-1)-.5)*.30
		_rotate(b,opening,false);b.guide_amplitude=.24;b.guide_frequency=2.4
		b.launch_delay=minf(.48,float(rank/8)*.085+float(rank%8)*.009)
		b.at+=Vector2(b.stern_axis)*float(rank/8)*13.
	elif kind=="recorded_heavy":
		var wings=mini(3,count);var wing=index%wings;var rank=index/wings
		var opening=(float(wing)-float(wings-1)*.5)*.24
		_rotate(b,opening);b.at+=right*(float(wing)-float(wings-1)*.5)*30.
		b.launch_delay=minf(.45,rank*.019+wing*.012)
	elif kind=="weave_cross":
		var rank=index/4;var side=-1. if rank%2==0 else 1.
		_rotate(b,side*.16);b.weave_amplitude=31.
		b.at+=Vector2(b.flight_axis).orthogonal()*side*16.
		b.launch_delay=minf(.48,float(rank/8)*.045+float(rank%8)*.006)
	elif kind=="crown_orbit":
		var layers=clampi(ceili(float(count)/10.),3,8);var ring=index%layers
		b.orbit_base_radius=230.+ring*52.;b.orbit_spawn_radius=100.+ring*14.;b.orbit_deploy_time=.48
		b.orbit_radius=b.orbit_spawn_radius;b.orbit_center=origin
		b.at=origin+Vector2.from_angle(float(b.orbit_angle))*float(b.orbit_radius)
		b.orbit_rate*=(-1. if ring%2==1 else 1.)
		b.launch_delay=minf(.35,ring*.04+float(index/layers)*.003)
	elif kind=="stern_fan":
		_rotate(b,(t-.5)*.26,false)
		b.at+=right*(t-.5)*45.;b.launch_delay=minf(.55,row*.045+lane*.002)
		b.plume_phase=time*2.1+row*.55+lane*.24;b.guide_amplitude=.12;b.guide_frequency=2.5
	elif kind=="dawn_fan":
		var petal=row%3-1
		_rotate(b,petal*.23);b.at+=right*petal*18.
		b.launch_delay=minf(.5,row*.055+lane*.002)
		b.guide_amplitude=.16;b.plume_phase+=row*.62
	elif kind=="tidal_weave":
		var arm=index%2;var sub=(index/2)%2;var side=-1. if sub==0 else 1.
		_rotate(b,side*.13);b.at+=right*side*18.
		b.guide_amplitude=.40;b.guide_frequency=2.6;b.plume_phase+=sub*PI+row*.24
		b.launch_delay=minf(.55,row*.055+sub*.018+arm*.008)
	elif kind=="firefly_rain":
		_rotate(b,(t-.5)*.50+.06*sin(row*1.1+time))
		b.at+=right*(t-.5)*70.;b.guide_amplitude=.22
		b.launch_delay=minf(.5,row*.055+lane*.004)
	elif kind=="rail_rift" or kind=="missile_skein":
		var wing=1. if index%2==0 else -1.
		var pair=index/2
		var grain=sin(float(b.flight_phase))
		var missile=kind=="missile_skein"
		var facing_angle=(.46+.12*grain) if missile else -(.24+.085*sin(pair*.67+time)+.05*grain)
		var axis=forward.rotated(wing*facing_angle)
		b.at=origin+forward*(22.+grain*4.)+right*wing*((50. if missile else 68.)+grain*9.)
		b.v=axis*Vector2(b.v).length();b.flight_axis=axis
		b.launch_delay=minf(.50,float(pair)*(.033 if missile else .017))+absf(grain)*.025
		if missile:
			b.homing_after=.21+absf(grain)*.13
			b.flight_cruise=Vector2(b.v).length()*1.24
			b.v*=.72
		else:
			b.curve_rate=-wing*(.10+.07*absf(grain))
	elif kind=="nova_tide":
		var layer=index%2
		var rank=index/2
		var ring_count=ceili(float(count-layer)/2.)
		var grain=sin(float(b.flight_phase))
		var angle=forward.angle()+(rank+layer*.46)*TAU/ring_count+time*.21+grain*.025
		var axis=Vector2.from_angle(angle)
		b.at=origin+axis*(29.+layer*23.+grain*4.)
		b.v=axis*Vector2(b.v).length()*(.82 if layer==0 else 1.15);b.flight_axis=axis
		b.curve_rate=(.43 if layer==0 else -.32)*(1.+grain*.18)
		b.launch_delay=layer*.22+float(rank)/maxf(1.,ring_count-1)*.12+absf(grain)*.025
		if layer==1:b.color=Color(b.color).lerp(Color("91efff"),.53)
	elif kind=="orbit_shear":
		var ring=index%2
		var rank=index/2
		var ring_count=ceili(float(count-ring)/2.)
		var grain=sin(float(b.flight_phase))
		b.orbit_angle=(rank+ring*.5)*TAU/ring_count+grain*.1
		b.orbit_tilt=time*.26+ring*PI*.5
		b.orbit_flatten=.63
		b.orbit_rate=(2.6 if ring==0 else -1.85)*float(b.flight_speed_scale)
		b.orbit_base_radius=float(PROFILES[kind].inner if ring==0 else PROFILES[kind].outer)
		b.orbit_spawn_radius=64.+ring*24.;b.orbit_deploy_time=.42
		b.orbit_radius=b.orbit_spawn_radius;b.orbit_center=origin
		b.at=origin+(Vector2.from_angle(float(b.orbit_angle))*Vector2(1.,float(b.orbit_flatten))).rotated(float(b.orbit_tilt))*float(b.orbit_radius)
		b.launch_delay=ring*.08+float(rank)/maxf(1.,ring_count-1)*.15+absf(grain)*.02
		if ring==1:b.color=Color(b.color).lerp(Color("ffb4a4"),.53)
	elif kind=="needle_braid":
		var strand=[0.,-1.,1.][index%3]
		var grain=sin(float(b.flight_phase))
		var axis=forward.rotated(strand*.13+grain*.045)
		b.at=origin+forward*25.+right*(strand*22.+grain*3.)
		b.v=axis*Vector2(b.v).length()
		b.flight_axis=axis
		b.curve_rate=-strand*(.55+absf(grain)*.12)
		b.launch_delay=minf(.42,float(index)*.021+absf(grain)*.012)
		b.color=Color(b.color).lerp(Color("f4ffc1"),.26 if strand==0. else 0.)
	elif kind=="rebound_disc":
		var wing=1. if index%2==0 else -1.
		var grain=sin(float(b.flight_phase))
		var axis=forward.rotated(wing*(.39+grain*.10))
		b.at=origin+forward*20.+right*(wing*27.+grain*3.)
		b.v=axis*Vector2(b.v).length()
		b.flight_axis=axis
		b.curve_rate=wing*(.44+grain*.12)
		b.return_at=.40+grain*.05
		b.launch_delay=minf(.36,float(index)*.041+absf(grain)*.012)
	elif kind=="split_comet":
		var wide=index%2==1
		var parity=int(floorf(time/.75))+index/2
		var wing=1. if (parity+(1 if wide else 0))%2==0 else -1.
		var grain=sin(float(b.flight_phase))
		var axis=forward.rotated(wing*(.46 if wide else .15)+grain*.036)
		var cruise=Vector2(b.v).length()
		b.at=origin+forward*22.+right*(wing*24.+grain*3.)
		b.v=axis*cruise*(.75 if wide else .92)
		b.flight_axis=axis
		b.flight_cruise=cruise*(1.15 if wide else 1.03)
		b.homing_after=(.38 if wide else .10)+absf(grain)*.035
		b.launch_delay=minf(.42,float(index/2)*.055+(.10 if wide else 0.))
		if wide:b.color=Color(b.color).lerp(Color("ff7c88"),.62)
	# A new sampled path starts at the true new muzzle,not the archived origin.
	b.trail_points=[Vector2(b.at)];b.trail_clock=0.

static func steer_return(b: Dictionary,player: Vector2,delta: float) -> Vector2:
	var turning_at=maxf(.72,float(b.return_at)) if b.has("kaleido_center") else float(b.return_at)
	if float(b.age)<turning_at or b.has("wind_burst_start"):return Vector2.ZERO
	b.returning=true
	b.curve_rate=0.
	var before=Vector2(b.v)
	var toward=player-Vector2(b.at)
	var turn_rate=6.2/sqrt(float(b.flight_mass))
	var turn=clampf(before.angle_to(toward),-turn_rate*delta,turn_rate*delta)
	b.v=before.rotated(turn)
	b.flight_axis=Vector2(b.v).normalized()
	return -(Vector2(b.v)-before)*.5*delta
