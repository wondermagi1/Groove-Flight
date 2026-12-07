extends RefCounted
## Objectives persist through optional docks. All progress uses combat time.
const SPECS={
	"mercury":{"title":"航标采样","type":"collect","goal":3,"verb":"靠近航标采样","hint":"光圈内采样0.8秒，可边移动边完成"},
	"venus":{"title":"护送勘测艇","type":"escort","goal":7,"verb":"护送至下个航点","hint":"靠近护送；敌人接触会损伤勘测艇"},
	"earth":{"title":"守住通讯站","type":"defend","goal":7,"verb":"保护通讯站","hint":"拦截袭击站体的敌群；波间自动修复"},
	"mars":{"title":"拔除攻城据点","type":"destroy","goal":3,"verb":"摧毁标记据点","hint":"靠近据点，用武器击破核心"},
	"jupiter":{"title":"风暴追猎","type":"hunt","goal":3,"verb":"追猎标记舰","hint":"标记舰会绕行逃逸；击破后出现下个目标"},
	"saturn":{"title":"星环航门","type":"gates","goal":4,"verb":"沿箭头穿过环门","hint":"从入口一侧穿过中央缺口"},
	"uranus":{"title":"冰轴共振","type":"resonance","goal":3,"verb":"为晶体奏响4次","hint":"在晶体光圈内完成琴块；漏按不充能"},
	"neptune":{"title":"终潮远征","type":"finale","goal":4,"verb":"完成四阶段任务","hint":"采样 → 护送 → 破核 → 共振"}
}
const BEACON_ART=preload("res://scripts/navigation_beacon.gd")
const MODELS=preload("res://scripts/expedition_models.gd")
const OUTER_ART=preload("res://scripts/outer_expedition_art.gd")
const BALANCE=preload("res://scripts/run_balance.gd")
const MARS=preload("res://scripts/mars_patrols.gd")
const STORM=preload("res://scripts/storm_chase.gd")
const GATE_SCAN_RADIUS=210.
const PLATE_RADIUS=200.
const TIMEOUT_REASONS={"gates":"未穿过航门","resonance":"琴阵共振不足","collect":"扫描未完成","escort":"勘测艇未抵达","destroy":"核心仍在线"}
var enabled: bool=false
var expedition: bool=false
var planet: String="mercury"
var done: int=0
var capture: float=0.
var resonance: int=0
var guard_elapsed: float=0.
var guard_phase: int=0
var beacon_hit_at: float=-INF
var hit_bearing: float=0.
var intercept_at: float=-INF
var intercept_from: Vector2
var beacon: Vector2=Vector2.ZERO
var beacon_hp: float=180.
var last_player: Vector2=Vector2.ZERO
var last_time: float=0.
var last_hits: int=0
var last_target_beat: int=-1
var defended: int=0
var hostiles: Array[Dictionary]=[]
var pending: Dictionary={}
var target_uid: int=-1
var failed: bool=false
var reward_waves: Dictionary={}
var focus_set: bool=false
var start_anchor: Vector2=Vector2.ZERO
var message: String=""
var objective: Dictionary=SPECS.mercury
var escort_start=Vector2.ZERO
var escort_heading=Vector2.UP
var escort_progress: float=0.
var escort_moving: bool=false
var relay_active: bool=false
var patrols=MARS.new()
var storm=STORM.new()
var resonance_plate=0
var gate_assist=0.
var resonance_hit_at=-INF
var scan_checkpoint=0
var sector_deadline: float=INF
var objective_secured=false

func timed_objective() -> bool:
	return expedition and planet in ["saturn","uranus","neptune"]

func active_deadline() -> float:
	if complete() or failed:return INF
	return storm.deadline if role()=="storm_chase" else sector_deadline
static func expedition_spec(id: String) -> Dictionary:
	var data: Dictionary=SPECS.get(id,SPECS.mercury)
	var route_spec=data.duplicate()
	match id:
		"mercury":
			route_spec.title="信标防线"
			route_spec.hint="接通信标，守护 60 秒后回到信标领取补给"
		"earth":
			route_spec.title="通讯阵列防务"
			route_spec.goal=3
			route_spec.hint="进入内圈接通阵列，拦截两轮袭击"
		"venus":
			route_spec.goal=3
			route_spec.hint="护送圈内跟船，过弯时贴近可保持速度"
		"mars":
			route_spec.title="火星精英拦截"
			route_spec.type="patrol"
			route_spec.hint="靠近航点，迎击分批入场的精英敌机"
		"jupiter":
			route_spec.type="storm_chase"
			route_spec.title="王冠追击"
			route_spec.hint="穿越加速带，每处拦截点限时 60 秒击坠普通敌机"
		"saturn":route_spec.hint="在入口圈内校准，绿灯后沿箭头穿门"
		"uranus":route_spec.hint="进入发亮的琴阵，依次完成两侧共振"
		"neptune":route_spec.hint="扫描、护送、击破核心、双区共振"
	return route_spec
func spec() -> Dictionary:return objective
func role() -> String:
	if str(spec().type)!="finale":return str(spec().type)
	return ["collect","escort","destroy","resonance"][mini(done,3)]

func engaged(game) -> bool:
	if not focus_set or complete() or failed:return false
	if is_finite(active_deadline()):return true
	match role():
		"collect":
			var radius=BALANCE.BEACON_GUARD_RADIUS if planet=="mercury" and guard_phase==1 else sample_radius()
			return _inside(game,beacon,radius)
		"escort":return _inside(game,beacon,escort_radius())
		"defend":return (relay_active and _inside(game,beacon,BALANCE.EARTH_RELAY_RADIUS)) or _inside(game,beacon,185.)
		"patrol":return patrols.active()
		"storm_chase":return storm.passed>0
		"hunt","destroy":return target_uid>=0 or (not pending.is_empty() and float(pending.due)!=INF and _inside(game,beacon,840.))
		"gates":return capture<gate_seconds() and _inside(game,gate_entrance(game),gate_scan_radius())
		"resonance":return _inside(game,resonance_position(game,resonance_plate),plate_radius())
	return false
func reset(game,active: bool) -> void:
	enabled=active;expedition=game.expedition.enabled;planet=game.active_planet;done=0;capture=0.;resonance=0;beacon_hp=180.;defended=0;failed=false
	objective=expedition_spec(planet) if expedition else SPECS.get(planet,SPECS.mercury)
	guard_elapsed=0.;guard_phase=0
	beacon_hit_at=-INF
	intercept_at=-INF
	escort_progress=0.;escort_moving=false;escort_heading=Vector2.UP;relay_active=false
	patrols.reset(0.);resonance_plate=0;gate_assist=0.;resonance_hit_at=-INF;scan_checkpoint=0
	storm=STORM.new()
	sector_deadline=INF
	objective_secured=false
	hostiles.clear();pending.clear();target_uid=-1;reward_waves.clear();focus_set=false;message="";last_target_beat=-1
	start_anchor=game.player;beacon=game.player+Vector2(0,-390);last_player=game.player;last_time=0.;last_hits=0
	if role()=="defend":beacon=game.player+Vector2(0,-210)
func complete() -> bool:return enabled and done>=int(spec().goal) and not failed
func unlock_wave() -> int:
	if str(spec().type)=="defend":return 1
	if str(spec().type)=="escort":return done+1
	return [1,3,5,7][mini(done,3)]
func available(game) -> bool:return expedition or game.wave>=unlock_wave() or game.boss_down
func _inside(game,point: Vector2,radius: float) -> bool:return game.player.distance_to(point)<=radius
func sample_radius() -> float:
	if expedition and planet=="neptune":return BALANCE.NEPTUNE_SCAN_RADIUS
	return 160. if planet=="mercury" else 110.

func gate_scan_radius() -> float:
	return BALANCE.outer_opening_radius(planet,done,GATE_SCAN_RADIUS) if expedition else GATE_SCAN_RADIUS

func plate_radius() -> float:
	return BALANCE.outer_opening_radius(planet,done,PLATE_RADIUS) if expedition else 230.

func opening_birth_zone(game) -> Dictionary:
	if not expedition or done!=0:return {}
	match role():
		"collect":return {"center":beacon,"radius":sample_radius()}
		"gates":return {"center":gate_entrance(game),"radius":gate_scan_radius()}
		"resonance":return {"center":beacon,"radius":plate_radius()+beacon.distance_to(resonance_position(game,0))}
	return {}

func is_beacon_defense() -> bool:return expedition and planet=="mercury" and guard_phase==1
func protected_objective() -> bool:
	if expedition and planet=="earth":return relay_active
	if expedition and planet=="neptune" and role()=="escort":return is_finite(sector_deadline)
	return is_beacon_defense() or role() in ["escort","defend"]
func _safe_point(game,preferred: Vector2,radius: float=65.,avoid_formations: bool=false) -> Vector2:
	for i in range(65):
		var point=preferred if i==0 else preferred+Vector2.from_angle(float(i)*2.39996)*(70.+i*11.)
		point=point.clamp(game.field().position+Vector2.ONE*180.,game.field().end-Vector2.ONE*180.)
		if point.distance_to(game.player)<260.:continue
		if avoid_formations and game.spawn_telegraphs.any(func(plan):return Rect2(plan.rect).grow(radius).has_point(point)):continue
		var safe=true
		for e in game.enemies:
			if float(e.hp)>0. and point.distance_to(e.at)<radius+float(e.radius)+25.:safe=false;break
		if safe:return point
	return Vector2.INF
func _set_focus(game) -> void:
	if focus_set or complete() or not available(game):return
	focus_set=true
	var direction=Vector2.UP.rotated([0.,-.65,.65,0.][mini(done,3)])
	var route_point: Vector2=game.expedition.point(done) if expedition else Vector2.INF
	if role()=="storm_chase":
		storm.begin(game.expedition,done)
		beacon=route_point
	elif role() in ["collect","resonance","gates","patrol"]:
		var desired=(game.player+direction*(360. if planet=="mercury" and done==0 else 560.)).clamp(game.field().position+Vector2.ONE*260.,game.field().end-Vector2.ONE*260.)
		if expedition:desired=route_point
		if planet=="mercury":
			var safe=_safe_point(game,desired,160.)
			if safe==Vector2.INF:focus_set=false;return
			beacon=safe
		else:beacon=desired
	elif role()=="escort":
		if str(spec().type)=="finale":beacon=game.player+Vector2(0,-120)
		if expedition:
			if planet=="neptune":
				var launch: Vector2=game.expedition.point(done-1)
				beacon=launch.move_toward(route_point,740.)
			escort_start=beacon
			escort_heading=(escort_goal(game)-escort_start).normalized()
			escort_progress=0.
			escort_moving=false
	elif role()=="defend" and expedition:
		beacon=route_point
	elif role() in ["destroy","hunt"]:
		var point=_safe_point(game,route_point if expedition else game.player+direction*620.,65.,expedition)
		if point==Vector2.INF:focus_set=false;return
		pending={"at":point,"due":INF if expedition else game.music.timeline+1.2,"role":role()};beacon=point
func on_wave(game) -> void:
	if not enabled:return
	for e in hostiles:
		if float(e.hp)>0. and not game.by_id.has(int(e.uid)):game.enemies.append(e);game.by_id[int(e.uid)]=e
	_set_focus(game);last_time=game.music.timeline;last_player=game.player;last_hits=game.rhythm.hits
func wave_cleared(game) -> void:
	if not enabled or reward_waves.has(game.wave):return
	reward_waves[game.wave]=true
	if str(spec().type)=="defend":defended=mini(7,defended+1);done=defended
	if role() in ["escort","defend"]:beacon_hp=minf(180.,beacon_hp+12.)
func _advance(game) -> void:
	if timed_objective():
		if objective_secured or not is_finite(sector_deadline) or game.music.timeline>sector_deadline:return
		objective_secured=true
		escort_moving=false
		game.notice="目标达成 · 掩护至补给窗口开启"
		game.notice_until=game.music.timeline+2.
		game.fx.ring(beacon,MODELS.CYAN,135.,.5)
		game.sound("reward",-15.)
		return
	_clear_sector(game)

func _clear_sector(game) -> void:
	var at=beacon
	var completed_role=role()
	sector_deadline=INF
	objective_secured=false
	done+=1;capture=0.;resonance=0;focus_set=false;target_uid=-1;pending.clear()
	guard_phase=0;guard_elapsed=0.;relay_active=false;resonance_plate=0;gate_assist=0.;resonance_hit_at=-INF;scan_checkpoint=0
	patrols.reset(float(game.music.timeline)+2.)
	beacon_hit_at=-INF
	intercept_at=-INF
	if planet=="mercury" or (expedition and planet=="earth"):beacon_hp=180.
	message="任务完成，击破旗舰后撤离" if complete() else "阶段完成 · 下一目标随航线开放"
	if planet=="mercury":
		game.notice="信标完成 %d/3"%done;game.notice_until=game.music.timeline+1.6
	if complete():
		for e in game.enemies:e.erase("mission_target")
	game.fx.ring(at,game.planet_rules.accent,115.,.5)
	if expedition:
		if planet=="venus":
			game.mixer.play(game.mixer.samples.convoy_latch,"alert",-10.)
			game.fx.ring(at,MODELS.AMBER,155.,.42)
		elif planet=="earth":
			game.mixer.play(game.mixer.samples.relay_return,"alert",-11.,1.22)
			game.fx.ring(at,MODELS.CYAN,165.,.42)
		elif planet=="mars":
			game.sound("reward",-10.)
			game.fx.ring(at,MARS.TINTS[2],160.,.55)
		if completed_role in ["escort","defend"]:beacon_hp=minf(180.,beacon_hp+(55. if planet=="venus" else 24.))
		if planet in ["venus","earth","mars"]:_recover_loot(game,at,850.)
		elif planet in ["jupiter","saturn","uranus","neptune"]:_recover_loot(game,game.player,480.)
		game.expedition.clear_sector(game,at)
	_set_focus(game)
func _spawn_pending(game) -> void:
	if pending.is_empty():return
	var point: Vector2=pending.at
	if float(pending.due)==INF:
		if not _inside(game,point,840.):return
		var landing=_safe_point(game,point,65.,true)
		if landing==Vector2.INF:return
		point=landing;pending.at=point;beacon=point
		pending.due=game.music.timeline+1.2
		game.sound("spawn",-18.)
	if game.music.timeline<float(pending.due):return
	var safe=_safe_point(game,point,65.,expedition)
	if safe==Vector2.INF:return
	if safe.distance_to(point)>1.:pending.at=safe;pending.due=game.music.timeline+1.2;beacon=safe;return
	var hunted=str(pending.role)=="hunt"
	var e: Dictionary=game.spawn_enemy("dart" if hunted else "sentinel",point)
	if e.is_empty():return
	e.mission_target_unit=true;e.mission_node=not hunted;e.warned_entry=true;e.damage=0.8 if hunted else 0.
	e.hp=(1250. if hunted and expedition else (650. if hunted else 500.))*(1.+(.24 if hunted and expedition else .20)*done)
	if expedition and planet=="neptune":e.hp=BALANCE.NEPTUNE_CORE_HP
	e.hp*=1.18 if game.difficulty>0 else 1.;e.max_hp=e.hp
	e.speed=210. if hunted else 0.;e.radius=game.ARRIVAL.hull_radius("dart") if hunted else 52.
	if expedition and planet=="neptune":e.radius=63.
	e.armed_after=game.music.timeline+1.2
	hostiles.append(e);target_uid=int(e.uid);pending.clear()

func reserves_target_birth(rect: Rect2) -> bool:
	if role()=="storm_chase":return storm.reserve(rect)
	return not pending.is_empty() and float(pending.due)!=INF and rect.grow(65.).has_point(pending.at)

func escort_radius() -> float:
	return BALANCE.VENUS_ESCORT_RADIUS if expedition and planet=="venus" else 290.
func escort_goal(game=null) -> Vector2:
	if expedition and game!=null:return game.expedition.point(done)
	if str(spec().type)=="finale":return start_anchor+Vector2(750.,-1600.)
	var index=done if str(spec().type)=="escort" else 0
	return start_anchor+Vector2([0.,-400.,380.,-340.,420.,-280.,0.][mini(index,6)],-650.-index*330.)

func gate_axis(game) -> Vector2:
	if not expedition:return Vector2.UP
	var prior: Vector2=Vector2.ZERO if done==0 else game.expedition.point(done-1)
	return (beacon-prior).normalized()

func gate_entrance(game) -> Vector2:return beacon-gate_axis(game)*265.

func gate_seconds() -> float:return BALANCE.SATURN_CALIBRATION[mini(done,3)]

func scan_seconds() -> float:return BALANCE.NEPTUNE_SCAN_SECONDS if expedition and planet=="neptune" else .8

func resonance_quota() -> int:
	return [6,7,8][mini(done,2)] if expedition else 4

func resonance_position(game,plate: int) -> Vector2:
	if not expedition:return beacon
	var axis=gate_axis(game)
	return beacon+axis.orthogonal()*(1. if plate==0 else -1.)*260.

func objective_position(game) -> Vector2:
	if not expedition:return beacon
	if objective_secured:return beacon
	match role():
		"storm_chase":return storm.objective(game.player,game.enemies)
		"patrol":return patrols.focus(beacon)
		"resonance":return resonance_position(game,resonance_plate)
		"gates":
			return gate_entrance(game) if capture<gate_seconds() or (game.player-beacon).dot(gate_axis(game))>=0. else beacon
	return beacon

func defense_quota() -> int:
	if expedition and planet=="earth":return BALANCE.EARTH_INTERCEPTS[mini(done,2)]
	return [12,19,28][mini(done,2)]

func relay_counterattack() -> bool:return relay_active and defended*2>=defense_quota()

func enemy_defeated(game,enemy: Dictionary) -> void:
	if not enabled or not expedition or complete() or failed:return
	if planet=="neptune" and role()=="destroy" and int(enemy.uid)==target_uid:
		_advance(game)
		return
	if not game.SWARM.is_ordinary(enemy):return
	if role()=="storm_chase":
		storm.credit(game.music.timeline)
		return
	if role()=="gates":
		var entrance=gate_entrance(game)
		if capture>=gate_seconds() or not _inside(game,entrance,gate_scan_radius()) or entrance.distance_to(enemy.at)>340.:return
		var credit=minf(BALANCE.SATURN_KILL_CREDIT,maxf(0.,gate_seconds()*BALANCE.SATURN_KILL_CREDIT_LIMIT-gate_assist))
		gate_assist+=credit
		_charge_gate(game,credit)
		return
	if planet not in ["venus","earth"]:return
	if planet=="earth":
		if not relay_active or beacon.distance_to(enemy.at)>BALANCE.EARTH_RELAY_RADIUS:return
		defended+=1
		if defended==ceili(defense_quota()*.5):
			game.expedition.timing.mark(game.music.timeline,done+1,"relay_counterattack")
			game.fx.ring(beacon,MODELS.AMBER,BALANCE.EARTH_RELAY_RADIUS,.72)
			game.sound("spawn",-14.,.9)
	elif not enemy.has("mission_target") or beacon.distance_to(enemy.at)>BALANCE.VENUS_ESCORT_RADIUS:return
	var now=float(game.music.timeline)
	if now-intercept_at<.22:return
	intercept_at=now
	intercept_from=enemy.at
	if planet=="earth":
		if defended<defense_quota():game.mixer.play(game.mixer.samples.relay_return,"hit",-17.)
	else:
		game.mixer.play(game.mixer.samples.convoy_latch,"hit",-17.,1.12)

func step(game) -> void:
	if not enabled or game.state!="combat" or failed:return
	if complete():
		if role()=="storm_chase" and not game.flagship_wave():
			storm.final_approach(game,last_player,game.music.timeline)
			last_player=game.player
		return
	var now=float(game.music.timeline);var dt=clampf(now-last_time,0.,.1);last_time=now
	_set_focus(game);_spawn_pending(game)
	var gained=maxi(0,game.rhythm.hits-last_hits);last_hits=game.rhythm.hits
	if not available(game) or not focus_set:last_player=game.player;return
	if timed_objective():
		if not is_finite(sector_deadline):
			var arrived=target_uid>=0 if role()=="destroy" else engaged(game)
			if arrived:
				sector_deadline=now+BALANCE.OUTER_STAGE_SECONDS
				game.expedition.timing.mark(now,done+1,"outer_stage_start",{"objective":role()})
				game.notice="第 %d 航段 · 一分钟行动开始"%(done+1)
				game.notice_until=now+1.6
		if now>=sector_deadline and objective_secured:
			_clear_sector(game)
			last_player=game.player
			return
		if now>sector_deadline:
			failed=true
			game.last_damage_reason="第 %d 航段超时 · %s"%[done+1,TIMEOUT_REASONS[role()]]
			game.receipt.death_reason=game.last_damage_reason
			game.finish_run(false)
			return
		if objective_secured:
			last_player=game.player
			_update_targets(game)
			return
	match role():
		"collect":
			if expedition and planet=="mercury":_step_beacon(game,dt)
			else:
				if _inside(game,beacon,sample_radius()):
					capture+=dt
					if expedition and planet=="neptune":_scan_neptune(game)
				elif not expedition:capture=maxf(0.,capture-dt*.5)
				if capture>=scan_seconds():_advance(game)
		"resonance":
			var plate=resonance_position(game,resonance_plate)
			if gained>0 and _inside(game,plate,plate_radius()):
				resonance+=gained
				resonance_hit_at=now
			if resonance>=resonance_quota():
				if expedition and resonance_plate==0:
					resonance_plate=1;resonance=0
					resonance_hit_at=-INF
					game.expedition.timing.mark(now,done+1,"resonance_switch")
					game.fx.ring(plate,game.planet_rules.accent,plate_radius(),.45)
					game.sound("reward",-12.)
				else:_advance(game)
		"escort":
			var goal=escort_goal(game)
			if expedition:_step_convoy(game,goal,dt)
			else:
				if _inside(game,beacon,290.):beacon=beacon.move_toward(goal,85.*dt)
				if beacon.distance_to(goal)<18.:_advance(game)
		"defend":
			if expedition and planet=="earth" and not relay_active:
				capture+=dt if _inside(game,beacon,185.) else -capture
				if capture>=.65:
					relay_active=true;last_target_beat=-1
					game.fx.ring(beacon,game.planet_rules.accent,175.,.5)
					game.sound("reward",-12.)
			if expedition and defended>=defense_quota():
				defended=0;_advance(game)
		"patrol":
			if patrols.step(game,beacon,done,now):_advance(game)
		"storm_chase":
			if storm.step(game,last_player,now,dt):_advance(game)
			if failed:return
		"destroy","hunt":
			if target_uid>=0:
				var enemy: Dictionary={}
				for e in hostiles:
					if int(e.uid)==target_uid:enemy=e;break
				if not enemy.is_empty():
					beacon=enemy.at
					if float(enemy.hp)<=0.:_advance(game)
		"gates":
			if expedition and capture<gate_seconds():
				if _inside(game,gate_entrance(game),gate_scan_radius()):
					_charge_gate(game,dt)
				last_player=game.player
				return
			var axis=gate_axis(game);var a=(last_player-beacon).dot(axis);var b=(game.player-beacon).dot(axis)
			if a<0. and b>=0.:
				var crossing=last_player.lerp(game.player,clampf(-a/maxf(.001,b-a),0.,1.))
				if absf((crossing-beacon).dot(axis.orthogonal()))<=145.:_advance(game)
	last_player=game.player
	if beacon_hp<=0.:
		failed=true;game.last_damage_reason="任务目标被摧毁";game.receipt.death_reason=game.last_damage_reason;game.finish_run(false)
	_update_targets(game)

func _scan_neptune(game) -> void:
	var checkpoint=mini(3,floori(capture/(scan_seconds()/3.)))
	if checkpoint==0 or checkpoint<=scan_checkpoint:return
	scan_checkpoint=checkpoint
	game.fx.ring(beacon,game.planet_rules.accent,sample_radius(),.36)
	game.sound("reward",-19.,.89+.08*checkpoint)

func _charge_gate(game,seconds: float) -> void:
	capture=minf(gate_seconds(),capture+seconds)
	if capture>=gate_seconds():
		game.expedition.timing.mark(game.music.timeline,done+1,"gate_open",{"intercept_seconds":gate_assist})
		game.sound("reward",-12.)

func escort_point(game,goal: Vector2,part: float) -> Vector2:
	var segment=goal-escort_start
	var bend=sin(PI*part)*minf(290.,segment.length()*.21)*game.expedition.mirror*(1. if done%2==0 else -1.)
	return escort_start+segment*part+segment.normalized().orthogonal()*bend

func _step_convoy(game,goal: Vector2,dt: float) -> void:
	escort_moving=_inside(game,beacon,escort_radius())
	if not escort_moving:return
	var previous=beacon
	var speed=escort_start.distance_to(goal)/BALANCE.NEPTUNE_ESCORT_SECONDS
	if planet=="venus":
		var gap: float=game.player.distance_to(beacon)
		var bend=smoothstep(.25,.43,escort_progress)*(1.-smoothstep(.56,.77,escort_progress))
		var loose=smoothstep(BALANCE.VENUS_TURN_ESCORT_RADIUS,BALANCE.VENUS_TURN_SLOW_RADIUS,gap)
		speed=BALANCE.VENUS_ESCORT_SPEED*(1.-.46*bend*loose)
	escort_progress=minf(1.,escort_progress+speed*dt/maxf(1.,escort_start.distance_to(goal)))
	beacon=escort_point(game,goal,escort_progress)
	if beacon.distance_squared_to(previous)>.0001:escort_heading=(beacon-previous).normalized()
	if escort_progress>=1.:_advance(game)

func convoy_turning() -> bool:return escort_progress>=.25 and escort_progress<.77

func _recover_loot(game,at: Vector2,reach: float) -> void:
	for index in range(game.pickups.size()-1,-1,-1):
		if at.distance_to(game.pickups[index].at)>reach:continue
		game.collect_pickup(game.pickups[index],false)
		game.pickups.remove_at(index)
func _step_beacon(game,dt: float) -> void:
	match guard_phase:
		0:
			capture=capture+dt if _inside(game,beacon,sample_radius()) else maxf(0.,capture-dt)
			if capture>=.8:
				guard_phase=1;guard_elapsed=0.;last_target_beat=-1
				game.fx.ring(beacon,BEACON_ART.LIGHT,205.,.55)
				game.sound("reward",-12.)
		1:
			if _inside(game,beacon,BALANCE.BEACON_GUARD_RADIUS):
				guard_elapsed=minf(BALANCE.BEACON_SECONDS,guard_elapsed+dt)
			if guard_elapsed>=BALANCE.BEACON_SECONDS-.000001:
				guard_phase=2
				game.fx.ring(beacon,Color("f8d492"),235.,.6)
				if done==0:game.expedition.seal_first_beacon(game)
				game.sound("reward",-8.)
		2:
			if _inside(game,beacon,game.expedition.DOCK_RADIUS):
				# Recovery removes only earned local drops. Keep their health
				# effect and leave unrelated pickups elsewhere on the map.
				_recover_loot(game,beacon,1280.)
				var repair=BALANCE.MERCURY_FIRST_BEACON_REPAIR if done==0 and game.difficulty==0 else 2.
				game.health=minf(float(game.loadout.max_health),game.health+repair)
				_advance(game)
func _update_targets(game) -> void:
	var beat=floori(game.music.timeline/.25)
	if beat==last_target_beat:return
	last_target_beat=beat
	var objective_slots=3 if role()=="defend" or is_beacon_defense() else 2
	if expedition and planet=="earth" and relay_counterattack():objective_slots=4
	if is_beacon_defense() and done==0 and game.difficulty==0 and guard_elapsed<12.:objective_slots=2
	for e in game.enemies:
		if not game.SWARM.is_ordinary(e):continue
		if e.has("storm_guard"):storm.steer_guard(e,game.player,game.music.timeline)
		elif bool(e.get("mission_target_unit",false)) and not bool(e.get("mission_node",false)):
			e.mission_target=game.player+Vector2.from_angle(game.music.timeline*.24+done*1.9)*700.
		elif protected_objective() and int(e.uid)%5<objective_slots:e.mission_target=beacon
		else:e.erase("mission_target")
func enemy_contact(game,e: Dictionary,previous: Vector2) -> void:
	if not enabled or complete() or failed or not protected_objective() or not e.has("mission_target") or bool(e.get("mission_target_unit",false)):return
	if game.music.timeline<float(e.get("armed_after",0.)):return
	if Geometry2D.get_closest_point_to_segment(beacon,previous,e.at).distance_to(beacon)<=float(e.radius)+58.:
		var damage=(2.6+.55*done)*(1.20 if game.difficulty>0 else 1.) if is_beacon_defense() else .8
		if is_beacon_defense() and done==0 and game.difficulty==0:damage=BALANCE.MERCURY_FIRST_BEACON_HIT
		if expedition and planet=="earth":damage=(2.2+.55*done)*(1.20 if game.difficulty>0 else 1.)
		elif expedition and planet=="venus":damage=(1.5+.2*done)*(1.20 if game.difficulty>0 else 1.)
		beacon_hp=maxf(0.,beacon_hp-damage);e.hp=0.;game.by_id.erase(int(e.uid))
		if is_beacon_defense():
			if game.music.timeline-beacon_hit_at>=.55:game.sound("metal",-18.,.88)
			beacon_hit_at=game.music.timeline
		elif expedition and planet in ["venus","earth","neptune"]:
			if game.music.timeline-beacon_hit_at>=.25:
				game.mixer.play(game.mixer.samples.armor,"hit",-13.,.86)
			beacon_hit_at=game.music.timeline
			var bearing=beacon.direction_to(previous)
			hit_bearing=bearing.angle()
		game.fx.impact(beacon,Color("ee9c9c"),false)
		if beacon_hp<=0.:
			failed=true;game.last_damage_reason="任务目标被摧毁";game.receipt.death_reason=game.last_damage_reason;game.finish_run(false)
func progress() -> float:
	var fraction=0.
	if expedition and planet=="mercury":fraction=guard_elapsed/BALANCE.BEACON_SECONDS
	elif role()=="collect":fraction=capture/scan_seconds()
	elif role()=="resonance":fraction=(resonance_plate+float(resonance)/resonance_quota())/(2. if expedition else 1.)
	elif expedition and role()=="gates":fraction=.8*capture/gate_seconds()
	elif expedition and role()=="defend":fraction=float(defended)/defense_quota()
	elif expedition and role()=="escort":fraction=escort_progress
	elif role()=="patrol" and not complete():fraction=patrols.progress(done)
	elif role()=="storm_chase" and not complete():fraction=storm.progress()
	elif expedition and role() in ["destroy","hunt"] and target_uid>=0:fraction=1.-progress_of_target()
	return clampf((done+fraction)/float(spec().goal),0.,1.)
func caption(game) -> String:
	if complete():return "任务完成 · 旗舰已击破，可撤离" if game.boss_down else "任务完成 · 击破旗舰后撤离"
	if expedition and planet=="mercury":
		if guard_phase==1:return "守护 %02d 秒 · 信标 %d%%"%[ceili(BALANCE.BEACON_SECONDS-guard_elapsed),roundi(beacon_hp/1.8)]
		if guard_phase==2:return "信标防守完成"
		return "接通信标 %d/3"%(done+1)
	if not available(game):return "阶段 %d/%d · 第%d波开放下个目标"%[done,int(spec().goal),unlock_wave()]
	if timed_objective() and is_inf(sector_deadline):
		var destination={"gates":"航门入口","resonance":"第一琴阵","collect":"扫描站","escort":"勘测艇","destroy":"终潮核心"}
		return "%d/%d · 前往%s"%[done+1,int(spec().goal),destination[role()]]
	if expedition and planet=="venus":
		var action="靠近勘测艇"
		if escort_moving:action="过弯 · 贴近跟船" if convoy_turning() else "护送"
		return "%s %d%% · 船体 %d%%"%[action,roundi(escort_progress*100.),roundi(beacon_hp/1.8)]
	if expedition and planet=="neptune" and role()=="escort":
		return "%s %d%% · 船体 %d%%"%["护送" if escort_moving else "靠近勘测艇",roundi(escort_progress*100.),roundi(beacon_hp/1.8)]
	if expedition and planet=="earth" and not relay_active:return "接通通讯站 %d/3 · 进入内圈"%(done+1)
	if role()=="patrol":
		if not patrols.active():return "接近精英航点 %d/3"%(done+1)
		var name="精英"
		for e in patrols.fighters:
			if float(e.hp)>0.:
				name=MARS.NAMES[int(e.mars_role)]
				if MARS.exposed(e,game.music.timeline):name+=" · 露芯"
				break
		return "%s · 本区剩余 %d 架"%[name,patrols.remaining(done)]
	if expedition and role()=="defend":
		return "%s %d/%d · 站体 %d%%"%["阵列反扑" if relay_counterattack() else "拦截",defended,defense_quota(),roundi(beacon_hp/180.*100.)]
	if role() in ["escort","defend"]:return "%d/%d · 目标耐久 %d%%"%[done,int(spec().goal),roundi(beacon_hp/180.*100.)]
	if expedition and role()=="gates":
		if capture<gate_seconds():return "航门 %d/4 · 校准 %02d 秒"%[done+1,ceili(gate_seconds()-capture)]
		if (game.player-beacon).dot(gate_axis(game))>=0.:return "航门 %d/4 · 绕回入口侧"%(done+1)
		return "航门 %d/4 · 沿绿箭头穿门"%(done+1)
	if role()=="storm_chase":return storm.caption(game.music.timeline)
	if expedition and role()=="resonance":return "共振区 %d/2 · 琴键 %d/%d"%[resonance_plate+1,resonance,resonance_quota()]
	if role()=="resonance":return "%d/%d · 共振 %d/4"%[done,int(spec().goal),resonance]
	if expedition and planet=="neptune" and role()=="collect":
		return "回收深空记录 · %02d 秒"%ceili(scan_seconds()-capture)
	if expedition and planet=="neptune" and role()=="destroy":
		return "击破终潮核心 · %d%%"%roundi(progress_of_target()*100.) if target_uid>=0 else "接近终潮核心"
	return "%s · %d/%d"%[str(spec().verb),done,int(spec().goal)]

func progress_of_target() -> float:
	for enemy in hostiles:
		if int(enemy.uid)==target_uid:return clampf(float(enemy.hp)/float(enemy.max_hp),0.,1.)
	return 0.
func draw_world(game) -> void:
	if not enabled or complete() or not available(game):return
	var color: Color=game.planet_rules.accent;var now=float(game.music.timeline)
	if role()=="storm_chase":
		storm.draw(game,now)
		return
	if planet=="mercury":
		var fill=guard_elapsed/BALANCE.BEACON_SECONDS if expedition and guard_phase>0 else capture/.8
		var recovering=expedition and guard_phase==2
		var ring_radius: float=game.expedition.DOCK_RADIUS if recovering else sample_radius()
		var shield_flash=1.-smoothstep(0.,.36,now-beacon_hit_at)
		var damagedness=clampf(1.-beacon_hp/180.,0.,1.)
		BEACON_ART.draw(game,beacon,now,clampf(fill,0.,1.),_inside(game,beacon,ring_radius),done+1,bool(game.settings.reduced_fx),ring_radius,recovering,damagedness,shield_flash)
		if is_beacon_defense():
			var gap: float=Vector2(game.player).distance_to(beacon)
			var boundary=clampf((gap-BALANCE.BEACON_GUARD_RADIUS+115.)/115.,0.,1.)
			var field_color=BEACON_ART.LIGHT.lerp(BEACON_ART.GOLD,boundary)
			game.draw_arc(beacon,BALANCE.BEACON_GUARD_RADIUS,0.,TAU,88,Color(field_color,.20+boundary*.25),1.5,true)
			if done==0:
				var crest_age=now-float(game.expedition.beacon_crest_at)
				if crest_age>=0. and crest_age<1.1:
					var alpha=(1.-crest_age/1.1)*.72
					for quadrant in range(4):
						var angle=float(quadrant)*PI*.5+PI*.12
						game.draw_arc(beacon,BALANCE.BEACON_GUARD_RADIUS-7.,angle,angle+PI*.25,18,Color("f8cd86",alpha),2.,true)
		elif expedition and guard_phase==2:
			game.draw_arc(beacon,ring_radius+10.,0.,TAU,48,Color(BEACON_ART.GOLD,.55),2.,true)
		var distance=game.player.distance_to(beacon)
		if distance>sample_radius()+90.:
			var axis=(beacon-game.player).normalized();var side=axis.orthogonal()
			for i in range(3):
				var point=game.player+axis*(95.+i*27.)
				game.draw_polyline(PackedVector2Array([point-axis*7.-side*8.,point,point-axis*7.+side*8.]),Color(BEACON_ART.LIGHT,.55),2.,true)
		return
	if role()=="patrol":
		patrols.draw_route(game,beacon,now)
		return
	if not pending.is_empty():
		if float(pending.due)==INF:
			game.draw_arc(pending.at,72.,now,now+TAU*.8,44,Color(color,.7),2.,true)
			return
		var rect=Rect2(Vector2(pending.at)-Vector2.ONE*75.,Vector2.ONE*150.)
		game.draw_rect(rect,Color("f18a94",.08));game.draw_rect(rect,Color("f18a94",.8),false,2.)
		game.draw_arc(pending.at,66.,0.,TAU,40,Color("f18a94",.7),2.,true);return
	if expedition and (planet in ["venus","earth"] or (planet=="neptune" and role()=="escort")):
		MODELS.guard_feedback(game,beacon,intercept_from,now-intercept_at,now-beacon_hit_at,hit_bearing,planet,game.fx.reduced)
	if role() in ["destroy","hunt"]:
		for e in hostiles:
			if e.hp<=0.:continue
			if expedition and planet=="neptune":
				MODELS.siege(game,e.at,float(e.hp)/float(e.max_hp),true,false,now,float(e.flash)/.09,game.fx.reduced)
			elif bool(e.get("mission_node",false)):_draw_station(game,e.at,52.,Color("dd8c83"),float(e.hp)/float(e.max_hp),false)
			else:
				game.draw_arc(e.at,44.,now*.7,now*.7+TAU*.8,32,Color(color,.85),2.,true)
				var at: Vector2=e.at+Vector2(-28,-53)
				game.draw_line(at,at+Vector2(56.,0.),Color("243247"),5.)
				game.draw_line(at,at+Vector2(56.*clampf(float(e.hp)/float(e.max_hp),0.,1.),0.),Color("f0e6c8"),2.)
		return
	match role():
		"defend":
			if expedition and planet=="earth":
				var rim=MODELS.AMBER if relay_counterattack() else color
				game.draw_arc(beacon,BALANCE.EARTH_RELAY_RADIUS if relay_active else 185.,0.,TAU,80,Color(rim,.33),1.5,true)
				var charge=float(defended)/defense_quota() if relay_active else capture/.65
				MODELS.relay(game,beacon,now,relay_active,beacon_hp/180.,charge,defense_quota(),game.fx.reduced)
			else:_draw_station(game,beacon,44.,color,beacon_hp/180.,true)
		"escort":
			if expedition:
				var goal=escort_goal(game)
				var guide=MODELS.AMBER if planet=="venus" else color
				var points=PackedVector2Array()
				for i in range(16):points.append(escort_point(game,goal,lerpf(escort_progress,1.,float(i)/15.)))
				game.draw_polyline(points,Color(guide,.46),2.,true)
				game.draw_arc(beacon,escort_radius(),0.,TAU,64,Color(guide,.32),1.5,true)
				if planet=="venus" and convoy_turning():
					game.draw_arc(beacon,BALANCE.VENUS_TURN_ESCORT_RADIUS,0.,TAU,48,Color(MODELS.AMBER,.54),2.,true)
				game.draw_arc(goal,58.,0.,TAU,40,Color(guide,.72),2.,true)
				MODELS.convoy(game,beacon,escort_heading,escort_moving,beacon_hp/180.,now,1.-smoothstep(0.,.35,now-intercept_at),game.fx.reduced,guide)
				return
			var goal=escort_goal(game);game.draw_dashed_line(beacon,goal,Color(color,.28),2.,22.,true)
			game.draw_arc(beacon,290.,0.,TAU,64,Color(color,.20),1.,true)
			game.ART.draw_ship(game,beacon,26.,(goal-beacon).angle(),"manta",game.music.pulse(),1.)
			game.draw_line(beacon+Vector2(-36,-47),beacon+Vector2(36,-47),Color("28323e"),4.)
			game.draw_line(beacon+Vector2(-36,-47),beacon+Vector2(lerpf(-36.,36.,beacon_hp/180.),-47),color,3.)
			game.draw_arc(goal,58.,0,TAU,40,Color(color,.6),2.,true)
		"gates":
			var axis=gate_axis(game);var tangent=axis.orthogonal()
			if expedition:
				if capture<gate_seconds():
					var entry=gate_entrance(game)
					game.draw_arc(entry,gate_scan_radius(),0.,TAU,72,Color(color,.31),1.5,true)
					game.draw_arc(entry,gate_scan_radius(),-PI*.5,-PI*.5+TAU*capture/gate_seconds(),72,color,3.,true)
					_draw_station(game,entry,18.,color,capture/gate_seconds(),true)
				else:
					color=Color("9ee4b8")
					game.draw_arc(gate_entrance(game),36.,0.,TAU,30,Color(color,.45),2.,true)
			game.draw_arc(beacon,145.,axis.angle()-PI*.5,axis.angle()+PI*.5,44,Color(color,.2),2.,true)
			if expedition:OUTER_ART.gate(game,beacon,axis,capture>=gate_seconds(),color)
			else:
				for side in [-1.,1.]:_draw_station(game,beacon+tangent*side*155.,18.,color,1.,true)
			for i in range(3):
				var p=beacon-axis*(70.-i*45.);game.draw_polyline(PackedVector2Array([p-axis*12.-tangent*17.,p,p-axis*12.+tangent*17.]),Color(color,.7),2.,true)
		"resonance":
			if expedition:
				var a=resonance_position(game,0)
				var b=resonance_position(game,1)
				var direction=a.direction_to(b)
				var radius=plate_radius()
				game.draw_dashed_line(a+direction*radius,b-direction*radius,Color(color,.55 if resonance_plate==1 else .23),2.,9.,true)
				for index in range(2):
					var plate=resonance_position(game,index)
					var active=index==resonance_plate
					var filled=resonance if active else (resonance_quota() if index<resonance_plate else 0)
					var pulse=0. if game.fx.reduced else 1.-smoothstep(0.,.27,now-resonance_hit_at)
					OUTER_ART.crystal(game,plate,color,radius,filled,resonance_quota(),active,index<resonance_plate,pulse)
			else:
				game.draw_arc(beacon,230.,0.,TAU,64,Color(color,.3),1.5,true)
				_draw_station(game,beacon,30.,color,float(resonance)/4.,true)
		_:
			var reach=sample_radius()
			if expedition and planet=="neptune":OUTER_ART.scanner(game,beacon,color,reach,capture/scan_seconds(),now,game.fx.reduced)
			else:
				game.draw_arc(beacon,reach,0.,TAU,64,Color(color,.3),1.5,true)
				_draw_station(game,beacon,30.,color,capture/scan_seconds(),true)
func _draw_station(game,at: Vector2,radius: float,color: Color,hp: float,friendly: bool) -> void:
	var base=game.polygon(at+Vector2(0,8),6,radius*1.10,PI/6.)
	game.draw_colored_polygon(base,Color("070b12"));game.draw_colored_polygon(game.polygon(at,6,radius,PI/6.),Color("28323e"))
	game.draw_polyline(game.polygon(at,6,radius,PI/6.)+PackedVector2Array([game.polygon(at,6,radius,PI/6.)[0]]),Color("b6c2cc"),2.,true)
	game.draw_circle(at,radius*.52,Color(color,.16));game.draw_arc(at,radius*.54,0.,TAU,32,Color(color,.85),2.,true)
	game.draw_colored_polygon(game.polygon(at,4,radius*.28,PI/4.),Color("e9eadc") if friendly else color)
	game.draw_line(at+Vector2(-radius,-radius-13),at+Vector2(radius,-radius-13),Color("28323e"),4.)
	game.draw_line(at+Vector2(-radius,-radius-13),at+Vector2(lerpf(-radius,radius,clampf(hp,0.,1.)),-radius-13),color,3.)
