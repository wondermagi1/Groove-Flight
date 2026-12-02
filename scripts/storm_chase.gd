extends RefCounted
## A single command ship leads the player along three authored jet streams.
const ART=preload("res://scripts/storm_chase_art.gd")
const NAMES=["云顶尾流","赤斑切线","风眼封锁"]
const GUARDS=[5,8,12]
const LIMIT=[30.,34.,38.]
const SPEED=[555.,630.,705.]
const BOOST=2.35
const BOOST_SECONDS=3.4
const PAD_RADIUS=100.
enum Phase { FLIGHT, WARNING, DEFENSE }
var phase=Phase.FLIGHT
var leg=0
var curve=Curve2D.new()
var course=PackedVector2Array()
var length=0.
var traveled=0.
var ship=Vector2.ZERO
var heading=Vector2.UP
var pads: Array[float]=[]
var passed=0
var boost_until=-INF
var markers: Array[Vector2]=[]
var guards: Array[Dictionary]=[]
var deadline=INF
var next_warning=0.
var defeated=0
var clear_time=-INF
var urgent=false

func begin(route,stage: int) -> void:
	leg=stage
	phase=Phase.FLIGHT
	passed=0
	defeated=0
	urgent=false
	deadline=INF
	next_warning=0.
	boost_until=-INF
	markers.clear()
	guards.clear()
	pads.clear()
	var start: Vector2=Vector2.ZERO if leg==0 else route.point(leg-1)
	var end: Vector2=route.point(leg)
	var axis=start.direction_to(end)
	var side=axis.orthogonal()*float(route.mirror)
	var points=[start,start.lerp(end,.33)+side*float([330.,-670.,930.][leg]),start.lerp(end,.68)+side*float([150.,470.,-720.][leg]),end]
	curve.clear_points()
	for i in range(points.size()):
		var before: Vector2=points[maxi(0,i-1)]
		var after: Vector2=points[mini(i+1,points.size()-1)]
		var handle=(after-before)/6.
		curve.add_point(points[i],-handle,handle)
	length=curve.get_baked_length()
	course.clear()
	var segments=ceili(length/125.)
	for i in range(segments+1):course.append(curve.sample_baked(length*i/segments))
	for i in range(3+leg):
		pads.append(lerpf(310.,length*.82,float(i)/(2.+leg)))
	traveled=650. if leg==0 else 0.
	_move_ship()

func _move_ship() -> void:
	ship=curve.sample_baked(traveled)
	heading=curve.sample_baked(maxf(0.,traveled-6.)).direction_to(curve.sample_baked(minf(length,traveled+6.)))

func objective(player: Vector2) -> Vector2:
	if phase==Phase.DEFENSE:
		var nearest=Vector2.INF
		var best=INF
		for guard in guards:
			if float(guard.hp)<=0.:continue
			var distance=player.distance_squared_to(guard.at)
			if distance<best:
				best=distance
				nearest=guard.at
		if nearest!=Vector2.INF:return nearest
	if passed<pads.size():return curve.sample_baked(pads[passed])
	return ship

func reserve(rect: Rect2) -> bool:
	var margin=rect.grow(54.)
	return markers.any(func(at):return margin.has_point(at))

func _clear(game,point: Vector2) -> bool:
	if game.player.distance_to(point)<175.:return false
	for enemy in game.enemies:
		if float(enemy.hp)>0. and point.distance_to(enemy.at)<float(enemy.radius)+42.:return false
	for plan in game.spawn_telegraphs:
		if Rect2(plan.rect).grow(47.).has_point(point):return false
	return true

func _slot(index: int) -> Vector2:
	var rear=-heading
	var side=heading.orthogonal()
	match leg:
		0:
			var lane=index-2
			return ship+rear*(250.-absf(lane)*55.)+side*lane*98.
		1:
			var rank=floori(index/2.)
			var flank=-1. if index%2==0 else 1.
			return ship+side*flank*(235.+27.*rank)+rear*(185.-rank*107.)
	var outer=index>=6
	return ship+rear.rotated(TAU*(index%6)/6.+(PI/6. if outer else 0.))*(385. if outer else 205.)

func _warn(game,now: float) -> void:
	markers.clear()
	var count: int=GUARDS[leg]
	var angle=heading.angle()+leg*.7
	for ring in range(-1,3):
		for index in range(count+3):
			if ring==-1 and index>=count:break
			var point=_slot(index) if ring==-1 else ship+Vector2.from_angle(angle+TAU*index/(count+3.)+ring*.4)*(245.+ring*125.)
			if _clear(game,point) and not markers.any(func(other):return point.distance_squared_to(other)<74.*74.):markers.append(point)
			if markers.size()==count-guards.size():
				deadline=now+1.25
				game.sound("spawn",-15.)
				return
	markers.clear()
	next_warning=now+.4

func _deploy(game,now: float) -> void:
	for point in markers:
		if game.enemies.size()>=game.MAX_ENEMIES or not _clear(game,point):continue
		var guard: Dictionary=game.spawn_enemy(["mirror","lance","armor"][leg],point)
		guard.storm_guard=leg
		guard.storm_cruise=guard.speed
		guard.storm_side=signf(heading.orthogonal().dot(point-ship))
		guard.warned_entry=true
		guard.armed_after=now+.75
		guard.hp=(58.+leg*16.)*(1.20 if game.difficulty>0 else 1.)
		guard.max_hp=guard.hp
		guards.append(guard)
	markers.clear()
	if guards.size()<GUARDS[leg]:
		next_warning=now+.3
		return
	phase=Phase.DEFENSE
	deadline=now+float(LIMIT[leg])-(4. if game.difficulty>0 else 0.)
	game.fx.ring(ship,ART.RED,200.,.48)
	game.notice="护卫已部署 · %d 秒内清除菱标目标"%ceili(deadline-now)
	game.notice_until=now+1.6
	game.expedition.timing.mark(now,leg+1,"storm_guard_entry",{"count":guards.size(),"limit":deadline-now})

func steer_guard(guard: Dictionary,player: Vector2,now: float) -> void:
	if leg==1 and now-float(guard.born)<4. and player.distance_to(guard.at)>180.:
		guard.mission_target=player+heading.orthogonal()*float(guard.storm_side)*190.
	else:guard.erase("mission_target")
	if leg==2 and defeated>=6:guard.speed=float(guard.storm_cruise)*1.32

func credit(enemy: Dictionary,now: float) -> void:
	if (phase==Phase.WARNING or (phase==Phase.DEFENSE and now<=deadline)) and int(enemy.get("storm_guard",-1))==leg and not bool(enemy.get("storm_credited",false)):
		enemy.storm_credited=true
		defeated+=1

func step(game,previous: Vector2,now: float,dt: float) -> bool:
	match phase:
		Phase.FLIGHT:
			if passed<pads.size():
				var point=curve.sample_baked(pads[passed])
				var closest=Geometry2D.get_closest_point_to_segment(point,previous,game.player) if previous!=game.player else previous
				if closest.distance_to(point)<=PAD_RADIUS:
					passed+=1
					boost_until=now+BOOST_SECONDS
					game.fx.ring(point,ART.JET,PAD_RADIUS,.4)
					game.sound("dash",-14.,1.12)
			if passed>0 or traveled<650.:
				traveled=minf(length if passed>0 else 650.,traveled+float(SPEED[leg])*dt)
				_move_ship()
			if passed==pads.size() and traveled>=length and game.player.distance_to(ship)<=550.:
				phase=Phase.WARNING
		Phase.WARNING:
			if markers.is_empty():
				if now>=next_warning:_warn(game,now)
			elif now>=deadline:_deploy(game,now)
		Phase.DEFENSE:
			if defeated==GUARDS[leg]:
				clear_time=now
				return true
			if now>=deadline:
				game.mission.failed=true
				game.last_damage_reason="护卫未能限时清除，风暴王冠已脱离追踪"
				game.receipt.death_reason=game.last_damage_reason
				game.finish_run(false)
			elif deadline-now<=5. and not urgent:
				urgent=true
				game.sound("spawn",-13.,1.22)
	return false

func progress() -> float:
	if phase==Phase.DEFENSE:return .5+.5*defeated/float(GUARDS[leg])
	if phase==Phase.WARNING:return .5
	return .34*passed/float(maxi(1,pads.size()))+.16*traveled/maxf(1.,length)

func caption(now: float) -> String:
	if phase==Phase.DEFENSE:return "%d/3 %s · 护卫 %d/%d · %ds"%[leg+1,NAMES[leg],defeated,GUARDS[leg],maxi(0,ceili(deadline-now))]
	return "%d/3 %s · 加速带 %d/%d"%[leg+1,NAMES[leg],passed,pads.size()]

func hint(now: float) -> String:
	if urgent:return "最后五秒 · 击破剩余菱标护卫"
	if phase==Phase.DEFENSE:
		if leg==1:return "护卫从两翼包夹 · 先突破一侧"
		if leg==2:return "剩余护卫已加速 · 留意近身" if defeated>=6 else "双环护卫 · 击破半数后敌群加速"
		return "限时击破菱标护卫 · 清除后开放补给"
	if phase==Phase.WARNING:return "护卫即将入场 · 倒计时随后开始"
	if passed==pads.size():return "追到王冠舰附近，截住它的护卫"
	if now<boost_until:return "航速 ×%.2f · %.1fs · 跟随下一道青色箭门"%[BOOST,boost_until-now]
	return "穿过青色箭门，沿尾流追击王冠舰"

func draw(game,now: float) -> void:
	var view: Rect2=game.visible_world().grow(230.)
	ART.draw_course(game,self,view,now)
	if view.has_point(ship):
		ART.flagship(game,ship,heading.angle(),1.12,now,phase==Phase.FLIGHT and (passed>0 or traveled<650.) and traveled<length,true)
	for point in markers:
		if view.has_point(point):
			game.draw_arc(point,34.,0.,TAU,32,Color(ART.RED,.7),1.5,true)
			game.draw_arc(point,40.,-PI*.5,-PI*.5+TAU*clampf(1.-(deadline-now)/1.25,.001,1.),32,ART.RED,3.,true)
