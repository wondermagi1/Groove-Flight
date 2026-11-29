extends RefCounted
## The expedition advances on confirmed kills of its own fighters.
const GROUPS=[[[0],[1]],[[1],[0,1]],[[0,1],[2]]]
const NAMES=["赤隼截击机","赤蝎炮艇","赤铁指挥机"]
const TINTS=[Color("ff9b72"),Color("ff7594"),Color("ffd398")]
const HULLS=[[1080.,1360.,0.],[1500.,1710.,0.],[2050.,2360.,4200.]]
const WARNING=1.65
const APPROACH=780.
const RECOVERY=1.25
var group=0
var markers: Array[Vector2]=[]
var fighters: Array[Dictionary]=[]
var arrival_at=INF
var next_entry=0.

func reset(now: float) -> void:
	group=0
	markers.clear()
	fighters.clear()
	arrival_at=INF
	next_entry=now

func active() -> bool:
	return not fighters.is_empty() or not markers.is_empty() or group>0

func remaining(sector: int) -> int:
	var count=0
	for fighter in fighters:
		if float(fighter.hp)>0.:count+=1
	for index in range(group+(0 if fighters.is_empty() else 1),GROUPS[sector].size()):
		count+=GROUPS[sector][index].size()
	return count

func focus(anchor: Vector2) -> Vector2:
	for fighter in fighters:
		if float(fighter.hp)>0.:return fighter.at
	return markers[0] if not markers.is_empty() else anchor

func hint(now: float) -> String:
	if not markers.is_empty():return "红圈即将入场 · 留出交战距离"
	var incoming=""
	for fighter in fighters:
		if float(fighter.hp)<=0.:continue
		var attack: Dictionary=fighter.patrol_attack
		if not attack.is_empty() and now<float(attack.due):
			return "横向避开冲刺走廊" if bool(attack.dash) else "避开预警扇面"
		if exposed(fighter,now):incoming="露芯 · 命中伤害 +25%"
		elif incoming.is_empty():incoming="保持射界 · 观察敌机预警"
	return incoming if not incoming.is_empty() else ("下一批待命 · 在航点附近迎击" if group>0 else "靠近航点触发拦截")

func progress(sector: int) -> float:
	var fill=0.
	for fighter in fighters:fill+=1.-clampf(float(fighter.hp)/float(fighter.max_hp),0.,1.)
	return (group+fill/maxf(1.,float(fighters.size())))/float(GROUPS[sector].size())

func _clear(game,point: Vector2) -> bool:
	if game.player.distance_to(point)<285.:return false
	for enemy in game.enemies:
		if float(enemy.hp)>0. and point.distance_to(enemy.at)<float(enemy.radius)+74.:return false
	for plan in game.spawn_telegraphs:
		if Rect2(plan.rect).grow(74.).has_point(point):return false
	return true

func _warn(game,anchor: Vector2,count: int,now: float) -> void:
	var inward: Vector2=game.player.direction_to(anchor)
	if inward==Vector2.ZERO:inward=Vector2.UP
	var interior: Rect2=game.field().grow(-155.)
	for turn in [0.,.8,-.8,1.55,-1.55,PI]:
		var axis=inward.rotated(turn)
		var center: Vector2=game.player+axis*500.
		var candidates: Array[Vector2]=[]
		for index in range(count):
			var lateral: float=(index-(count-1)*.5)*190.
			var candidate=(center+axis.orthogonal()*lateral).clamp(interior.position,interior.end)
			if not _clear(game,candidate) or (not candidates.is_empty() and candidates[0].distance_to(candidate)<148.):break
			candidates.append(candidate)
		if candidates.size()==count:
			markers=candidates
			arrival_at=now+WARNING
			game.sound("spawn",-15.)
			return
	next_entry=now+.45

func step(game,anchor: Vector2,sector: int,now: float) -> bool:
	var waves: Array=GROUPS[sector]
	if not fighters.is_empty():
		if fighters.any(func(enemy):return float(enemy.hp)>0.):return false
		fighters.clear()
		group+=1
		if group==waves.size():return true
		next_entry=now+1.9
	if markers.is_empty():
		if now>=next_entry and game.player.distance_to(anchor)<=APPROACH:
			_warn(game,anchor,waves[group].size(),now)
		return false
	if now<arrival_at:return false
	if game.enemies.size()+markers.size()>game.MAX_ENEMIES or markers.any(func(point):return not _clear(game,point)):
		markers.clear()
		next_entry=now+.3
		return false
	for index in range(markers.size()):
		var role: int=waves[group][index]
		var enemy: Dictionary=game.spawn_enemy("elite",markers[index])
		enemy.mars_role=role
		enemy.warned_entry=true
		enemy.armed_after=now+.9
		enemy.hp=float(HULLS[sector][role])*(1.18 if game.difficulty>0 else 1.)
		enemy.max_hp=enemy.hp
		enemy.radius=50. if role==2 else 42.
		enemy.patrol_next=now+1.6+1.3*index
		enemy.patrol_attack={}
		fighters.append(enemy)
	markers.clear()
	return false

static func _arm(game,enemy: Dictionary,role: int,now: float) -> void:
	var origin: Vector2=enemy.at
	var axis=origin.direction_to(game.player)
	if axis==Vector2.ZERO:axis=Vector2.UP
	var dashing=role==0 or (role==2 and int(enemy.get("patrol_cycles",0))%2==0)
	var interior: Rect2=game.field().grow(-68.)
	var reach=minf(760.,origin.distance_to(game.player)+140.)
	var finish=(origin+axis*reach).clamp(interior.position,interior.end)
	var due=now+(1.02 if dashing else .82)
	enemy.patrol_attack={"from":origin,"to":finish,"axis":axis,"dash":dashing,"due":due,"end":due+.70 if dashing else due}
	enemy.patrol_cycles=int(enemy.get("patrol_cycles",0))+1

static func update_fighter(game,enemy: Dictionary,now: float,delta: float) -> void:
	var role=int(enemy.mars_role)
	var attack: Dictionary=enemy.patrol_attack
	if not attack.is_empty():
		enemy.angle=Vector2(attack.axis).angle()
		if now<float(attack.due):return
		if bool(attack.dash):
			enemy.at=Vector2(attack.from).lerp(attack.to,clampf((now-float(attack.due))/.70,0.,1.))
			if now<float(attack.end):return
		else:
			var count=7 if role==2 else 5
			for lane in range(count):
				var ray=Vector2(attack.axis).rotated((lane-(count-1)*.5)*.18)
				game.enemy_shot(Vector2(enemy.at)+ray*(float(enemy.radius)+10.),ray,305. if role==2 else 270.)
			game.fx.muzzle(enemy.at,attack.axis,TINTS[role],1.2)
		enemy.patrol_attack={}
		enemy.patrol_exposed_until=now+RECOVERY
		enemy.patrol_next=now+[3.25,3.4,2.6][role]
		return
	var gap: float=game.player.distance_to(enemy.at)
	if now>=float(enemy.patrol_next) and gap<=880.:
		_arm(game,enemy,role,now)
		return
	var axis: Vector2=Vector2(enemy.at).direction_to(game.player)
	var desired: float=[340.,480.,410.][role]
	var drift=axis*clampf((gap-desired)/125.,-.73,1.)
	drift+=axis.orthogonal()*(.24 if int(enemy.uid)%2==0 else -.24)
	var interior: Rect2=game.field().grow(-68.)
	enemy.at=(Vector2(enemy.at)+drift*[185.,145.,168.][role]*delta).clamp(interior.position,interior.end)

func draw_route(game,anchor: Vector2,now: float) -> void:
	var view: Rect2=game.visible_world().grow(95.)
	var tint=TINTS[0]
	if fighters.is_empty() and markers.is_empty() and view.has_point(anchor):
		game.draw_arc(anchor,83.,now,now+TAU*.88,42,Color(tint,.56),2.,true)
		game.draw_colored_polygon(game.polygon(anchor,4,17.,0.),tint)
	for at in markers:
		if not view.has_point(at):continue
		var fill=clampf(1.-(arrival_at-now)/WARNING,0.,1.)
		game.draw_circle(at,58.,Color(tint,.10))
		game.draw_arc(at,64.,0.,TAU,42,Color(tint,.57),2.,true)
		game.draw_arc(at,69.,-PI*.5,-PI*.5+fill*TAU,42,tint,3.,true)

static func draw_attack(game,enemy: Dictionary,now: float) -> void:
	var role=int(enemy.mars_role)
	var attack: Dictionary=enemy.patrol_attack
	var tint=TINTS[role]
	var at: Vector2=enemy.at
	if not attack.is_empty() and now<float(attack.due):
		var axis: Vector2=attack.axis
		if bool(attack.dash):
			var start: Vector2=attack.from
			var finish: Vector2=attack.to
			var side=(finish-start).normalized().orthogonal()*(float(enemy.radius)+13.)
			game.draw_line(start,finish,Color(tint,.14),side.length()*2.,true)
			game.draw_dashed_line(start+side,finish+side,tint,2.,13.,true)
			game.draw_dashed_line(start-side,finish-side,tint,2.,13.,true)
		else:
			var spread=.54 if role==2 else .36
			for angle in [-spread,0.,spread]:
				game.draw_dashed_line(at,at+axis.rotated(angle)*620.,Color(tint,.75),2.,13.,true)
static func draw_fighter(game,enemy: Dictionary,now: float) -> void:
	var tint=TINTS[int(enemy.mars_role)]
	var at: Vector2=enemy.at
	var radius=float(enemy.radius)
	var forward=Vector2.from_angle(float(enemy.angle))
	for side in [-1.,1.]:
		var wing=at+forward.orthogonal()*radius*.62*side
		game.draw_line(wing-forward*radius*.31,wing+forward*radius*.36,tint,3.5,true)
	var width=radius*1.8
	var bar=at+Vector2(-width*.5,-radius-20.)
	game.draw_line(bar,bar+Vector2(width,0.),Color("251725"),6.)
	game.draw_line(bar,bar+Vector2(width*clampf(float(enemy.hp)/float(enemy.max_hp),0.,1.),0.),tint,3.)
	if exposed(enemy,now):
		game.draw_arc(at,radius+9.,enemy.angle+PI*.60,enemy.angle+PI*1.40,24,Color("ffe8b8"),3.,true)

static func exposed(enemy: Dictionary,now: float) -> bool:
	return enemy.has("mars_role") and now<float(enemy.get("patrol_exposed_until",-INF))
