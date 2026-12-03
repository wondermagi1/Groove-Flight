extends RefCounted
## A single command ship leads the player along three authored jet streams.
const ART=preload("res://scripts/storm_chase_art.gd")
const NAMES=["云顶尾流","赤斑切线","风眼封锁"]
const GUARDS=[16,24,32]
const QUOTAS=[12,18,24]
const LIMIT=preload("res://scripts/run_balance.gd").OUTER_STAGE_SECONDS
const SPEED=[555.,630.,705.]
const ESCAPE_SPEED=1450.
const ESCAPE_LEAD=1600.
const WARNING_SECONDS=1.25
const BOOST=2.35
const BOOST_SECONDS=3.4
const PAD_RADIUS=100.
const PLAYER_CLEARANCE=175.
enum Phase { FLIGHT, WARNING, DEFENSE }
var phase=Phase.FLIGHT
var leg=0
var curve=Curve2D.new()
var course=PackedVector2Array()
var length=0.
var traveled=0.
var ship=Vector2.ZERO
var heading=Vector2.UP
var intercept=Vector2.ZERO
var intercept_heading=Vector2.UP
var escape_curve: Curve2D
var escape_distance=0.
var escape_started=INF
var pads: Array[float]=[]
var passed=0
var boost_until=-INF
var markers: Array[Vector2]=[]
var guards: Array[Dictionary]=[]
var deadline=INF
var arrival_at=INF
var next_warning=0.
var defeated=0
var urgent=false

func begin(route,stage: int) -> void:
	var lead=650. if stage==0 else escape_distance
	curve=_route_curve(route,stage) if stage==0 else escape_curve
	leg=stage
	phase=Phase.FLIGHT
	passed=0
	defeated=0
	urgent=false
	deadline=INF
	arrival_at=INF
	next_warning=0.
	boost_until=-INF
	markers.clear()
	guards.clear()
	_set_course(3+leg)
	intercept=curve.sample_baked(length)
	intercept_heading=_heading_at(curve,length)
	escape_curve=_route_curve(route,leg+1) if leg<2 else Curve2D.new()
	if leg==2:
		escape_curve.add_point(intercept)
		escape_curve.add_point((intercept+intercept_heading*1880.).clamp(route.bounds().position+Vector2.ONE*540.,route.bounds().end-Vector2.ONE*540.))
	escape_distance=0.
	escape_started=INF
	traveled=lead
	_place_ship(curve,traveled)

static func _route_curve(route,stage: int) -> Curve2D:
	var path=Curve2D.new()
	var start: Vector2=Vector2.ZERO if stage==0 else route.point(stage-1)
	var end: Vector2=route.point(stage)
	var axis=start.direction_to(end)
	var side=axis.orthogonal()*float(route.mirror)
	var points=[start,start.lerp(end,.33)+side*float([330.,-670.,930.][stage]),start.lerp(end,.68)+side*float([150.,470.,-720.][stage]),end]
	for i in range(points.size()):
		var before: Vector2=points[maxi(0,i-1)]
		var after: Vector2=points[mini(i+1,points.size()-1)]
		var handle=(after-before)/6.
		path.add_point(points[i],-handle,handle)
	return path

func _set_course(pad_count: int) -> void:
	length=curve.get_baked_length()
	course.clear()
	var segments=ceili(length/125.)
	for i in range(segments+1):course.append(curve.sample_baked(length*i/segments))
	pads.clear()
	for i in range(pad_count):
		pads.append(lerpf(310.,length*.82,float(i)/float(pad_count-1)))

static func _heading_at(path: Curve2D,distance: float) -> Vector2:
	return path.sample_baked(maxf(0.,distance-6.)).direction_to(path.sample_baked(minf(path.get_baked_length(),distance+6.)))

func _place_ship(path: Curve2D,distance: float) -> void:
	ship=path.sample_baked(distance)
	heading=_heading_at(path,distance)

func _update_departure(now: float) -> void:
	var reach=ESCAPE_LEAD if leg<2 else escape_curve.get_baked_length()
	escape_distance=clampf((now-escape_started)*ESCAPE_SPEED,0.,reach)
	_place_ship(escape_curve,escape_distance)

func prepare_flagship() -> Vector2:
	curve=escape_curve
	_set_course(2)
	passed=0
	return curve.sample_baked(length)

func final_approach(game,previous: Vector2,now: float) -> void:
	_update_departure(now)
	_cross_pad(game,previous,now)

func objective(player: Vector2,enemies: Array=[]) -> Vector2:
	if phase==Phase.DEFENSE:
		var nearest=Vector2.INF
		var best=INF
		for enemy in enemies:
			if float(enemy.hp)<=0. or enemy.kind in ["elite","boss"] or enemy.has("boss_owner"):continue
			var distance=player.distance_squared_to(enemy.at)
			if distance<best:
				best=distance
				nearest=enemy.at
		if nearest!=Vector2.INF:return nearest
	if phase!=Phase.FLIGHT:return intercept
	if passed<pads.size():return curve.sample_baked(pads[passed])
	return ship

func reserve(rect: Rect2) -> bool:
	var margin=rect.grow(54.)
	return markers.any(func(at):return margin.has_point(at))

func _clear(game,point: Vector2) -> bool:
	if game.player.distance_to(point)<PLAYER_CLEARANCE:return false
	for enemy in game.enemies:
		if float(enemy.hp)>0. and point.distance_to(enemy.at)<float(enemy.radius)+42.:return false
	for plan in game.spawn_telegraphs:
		if Rect2(plan.rect).grow(47.).has_point(point):return false
	return true

func _slot(index: int) -> Vector2:
	var rear=-intercept_heading
	var side=intercept_heading.orthogonal()
	match leg:
		0:
			var lane=float(index%4)-1.5
			var rank=index/4
			return intercept+rear*(245.+rank*90.-absf(lane)*38.)+side*lane*100.
		1:
			var rank=index/2
			var flank=-1. if index%2==0 else 1.
			return intercept+side*flank*(235.+(rank/4)*95.)+rear*(175.-(rank%4)*110.)
	var outer=index>=12
	var angle=TAU*(index-12)/20.+PI/12. if outer else TAU*index/12.
	return intercept+rear.rotated(angle)*(405. if outer else 215.)

func _warn(game,now: float) -> void:
	markers.clear()
	var count: int=GUARDS[leg]
	var angle=intercept_heading.angle()+leg*.7
	for ring in range(-1,3):
		for index in range(count+3):
			if ring==-1 and index>=count:break
			var point=_slot(index) if ring==-1 else intercept+Vector2.from_angle(angle+TAU*index/(count+3.)+ring*.4)*(265.+ring*140.)
			if _clear(game,point) and not markers.any(func(other):return point.distance_squared_to(other)<74.*74.):markers.append(point)
			if markers.size()==count-guards.size():
				arrival_at=now+WARNING_SECONDS
				game.sound("spawn",-15.)
				return
	if markers.is_empty():next_warning=now+.4
	else:
		arrival_at=now+WARNING_SECONDS
		game.sound("spawn",-15.)

func _deploy(game,now: float) -> void:
	for point in markers:
		if game.enemies.size()>=game.MAX_ENEMIES or not _clear(game,point):continue
		var guard: Dictionary=game.spawn_enemy(["mirror","lance","armor"][leg],point)
		guard.storm_guard=leg
		guard.storm_cruise=guard.speed
		guard.storm_side=signf(intercept_heading.orthogonal().dot(point-intercept))
		guard.warned_entry=true
		guard.armed_after=now+.75
		guard.hp=(58.+leg*16.)*(1.20 if game.difficulty>0 else 1.)
		guard.max_hp=guard.hp
		guards.append(guard)
	markers.clear()
	next_warning=now+.3
	if phase==Phase.DEFENSE or guards.is_empty():return
	phase=Phase.DEFENSE
	deadline=now+LIMIT
	game.fx.ring(intercept,ART.RED,200.,.48)
	game.notice="拦截开始 · 60 秒内击坠 %d 架敌机"%QUOTAS[leg]
	game.notice_until=now+1.6
	game.expedition.timing.mark(now,leg+1,"storm_guard_entry",{"count":guards.size(),"limit":LIMIT,"quota":QUOTAS[leg]})

func steer_guard(guard: Dictionary,player: Vector2,now: float) -> void:
	if leg==1 and now-float(guard.born)<4. and player.distance_to(guard.at)>180.:
		guard.mission_target=player+intercept_heading.orthogonal()*float(guard.storm_side)*190.
	else:guard.erase("mission_target")
	if leg==2 and defeated>=QUOTAS[leg]/2:guard.speed=float(guard.storm_cruise)*1.32

func credit(now: float) -> void:
	if phase==Phase.DEFENSE and now<=deadline:
		defeated=mini(defeated+1,QUOTAS[leg])

func _cross_pad(game,previous: Vector2,now: float) -> void:
	if passed>=pads.size():return
	var point=curve.sample_baked(pads[passed])
	var closest=Geometry2D.get_closest_point_to_segment(point,previous,game.player) if previous!=game.player else previous
	if closest.distance_to(point)>PAD_RADIUS:return
	passed+=1
	boost_until=now+BOOST_SECONDS
	game.fx.ring(point,ART.JET,PAD_RADIUS,.4)
	game.sound("dash",-14.,1.12)

func _start_departure(game,now: float) -> void:
	phase=Phase.WARNING
	escape_started=now
	game.fx.ring(intercept,ART.GOLD,145.,.45)
	game.sound("dash",-12.,.79)
	game.notice="风暴王冠正在撤离 · 留守敌机入场"
	game.notice_until=now+1.7
	game.expedition.timing.mark(now,leg+1,"storm_departure")
	_warn(game,now)

func step(game,previous: Vector2,now: float,dt: float) -> bool:
	if phase==Phase.FLIGHT:
		_cross_pad(game,previous,now)
		if passed>0:
			traveled=minf(length,traveled+float(SPEED[leg])*dt)
			_place_ship(curve,traveled)
		if passed==pads.size() and traveled>=length and game.player.distance_to(intercept)<=550.:
			_start_departure(game,now)
		return false
	_update_departure(now)
	if phase==Phase.DEFENSE:
		if now>=deadline and defeated>=QUOTAS[leg]:
			markers.clear()
			for guard in guards:
				guard.speed=guard.storm_cruise
				guard.erase("storm_guard")
				guard.erase("mission_target")
			return true
		if now>deadline:
			game.mission.failed=true
			game.last_damage_reason="60 秒内击坠数不足，风暴王冠已脱离追踪"
			game.receipt.death_reason=game.last_damage_reason
			game.finish_run(false)
			return false
		if deadline-now<=5. and not urgent:
			urgent=true
			game.sound("spawn",-13.,1.22)
	if not markers.is_empty():
		if now>=arrival_at:_deploy(game,now)
	elif guards.size()<GUARDS[leg] and now>=next_warning:_warn(game,now)
	return false

func progress() -> float:
	if phase==Phase.DEFENSE:return .5+.5*defeated/float(QUOTAS[leg])
	if phase==Phase.WARNING:return .5
	return .34*passed/float(maxi(1,pads.size()))+.16*traveled/maxf(1.,length)

func caption(now: float) -> String:
	if phase==Phase.DEFENSE:return "%d/3 %s · 击坠 %d/%d · %ds"%[leg+1,NAMES[leg],defeated,QUOTAS[leg],maxi(0,ceili(deadline-now-0.000001))]
	return "%d/3 %s · 加速带 %d/%d"%[leg+1,NAMES[leg],passed,pads.size()]

func hint(now: float,player: Vector2) -> String:
	if phase==Phase.DEFENSE and defeated>=QUOTAS[leg]:return "击坠已达标 · 掩护追踪信号至倒计时结束"
	if urgent:return "最后五秒 · 继续击坠敌机"
	if phase==Phase.DEFENSE:return "所有普通敌机均计入击坠数"
	if phase==Phase.WARNING:return "王冠舰正在撤离 · 留守敌机即将入场"
	var gap=roundi(player.distance_to(ship))
	if now<boost_until:return "航速 ×%.2f · 距旗舰 %dm"%[BOOST,gap]
	if passed==pads.size():return "靠近拦截点 · 距旗舰 %dm"%gap
	return "青色箭门加速 · 距旗舰 %dm"%gap

func draw(game,now: float) -> void:
	var view: Rect2=game.visible_world().grow(230.)
	ART.draw_course(game,self,view,now)
	if phase!=Phase.FLIGHT and now-escape_started<1.55 and not game.fx.reduced:
		ART.escape_wake(game,escape_curve,escape_distance,view)
	if view.has_point(ship):
		var burning=passed>0 and traveled<length if phase==Phase.FLIGHT else now-escape_started<1.4
		ART.flagship(game,ship,heading.angle(),1.12,now,burning,true)
	for point in markers:
		if view.has_point(point):
			game.draw_arc(point,34.,0.,TAU,32,Color(ART.RED,.7),1.5,true)
			game.draw_arc(point,40.,-PI*.5,-PI*.5+TAU*clampf(1.-(arrival_at-now)/WARNING_SECONDS,.001,1.),32,ART.RED,3.,true)
