extends RefCounted
## One optional encounter per fourth Endless wave. All clocks are combat seconds.
const INTERVAL=4
const LEAD=2.
const DURATION=18.
const TREASURE_COUNT=22
const TREASURE_VALUE=3
const GOAL=90
const WELL_RADIUS=375.
const NAMES={
	"meteor":"陨石风暴","treasure":"财富航线","gravity":"引力异常",
	"performance":"完美演奏","bounty":"悬赏目标"
}
const COLORS={
	"meteor":Color("ff9966"),"treasure":Color("ffda83"),"gravity":Color("bb9cff"),
	"performance":Color("74e5df"),"bounty":Color("ff89ad")
}
const REWARD={"meteor":20,"treasure":0,"gravity":20,"performance":36,"bounty":36}

var rng=RandomNumberGenerator.new()
var layout_rng=RandomNumberGenerator.new()
var bag: Array=[]
var last_id=""
var id=""
var wave=0
var starts=0.
var ends=0.
var resolved=false
var summary=""
var show_until=-INF
var completed=0
var attempted=0
var bonus_dust=0
var earned=0
var possible=0
var collected=0
var target_uid=-1
var original_hp=0.
var gems: Array[Vector2]=[]
var rocks: Array[Dictionary]=[]
var wells: Array[Vector2]=[]
var next_batch=0.
var origin=Vector2.ZERO
var axis=Vector2.ZERO
var previous=Vector2.ZERO

func reset(seed_value: int) -> void:
	# Event rolls never advance the shop, loot, or formation RNG.
	rng.seed=seed_value^0x45564E54
	layout_rng.seed=seed_value^0x4C41594F
	bag.clear()
	last_id=""
	wave=0
	completed=0
	attempted=0
	bonus_dust=0
	clear()

func clear() -> void:
	id=""
	resolved=false
	summary=""
	earned=0
	possible=0
	collected=0
	target_uid=-1
	gems.clear()
	rocks.clear()
	wells.clear()

func begin(game) -> void:
	if not game.endless_run or game.wave<=wave:return
	clear()
	wave=game.wave
	if wave%INTERVAL!=0:return
	if bag.is_empty():bag=NAMES.keys()
	var choices=bag.duplicate()
	choices.erase(last_id)
	id=choices[rng.randi_range(0,choices.size()-1)]
	bag.erase(id)
	last_id=id
	attempted+=1
	starts=game.wave_start+LEAD
	ends=starts+DURATION
	next_batch=starts
	previous=game.player

func active(now: float) -> bool:
	return not id.is_empty() and not resolved and now>=starts and now<ends

func record(points: int,deadline: float) -> void:
	# Same mark boundaries as the ammo ledger, including hold bodies and tails.
	if id=="performance" and active(deadline):
		earned+=points
		possible+=100

func on_kill(game,enemy: Dictionary) -> void:
	if id=="bounty" and int(enemy.uid)==target_uid and active(game.music.timeline):
		_finish(game,true,"目标已击破")

func _finish(game,success: bool,message: String) -> void:
	if resolved:return
	resolved=true
	summary=message
	show_until=game.music.timeline+3.5
	if success:
		completed+=1
		var reward=int(REWARD[id])
		if reward>0:
			game.dust+=reward
			bonus_dust+=reward
			summary+="    +%d 星屑"%reward
	if id=="bounty" and game.by_id.has(target_uid):
		var target: Dictionary=game.by_id[target_uid]
		target.erase("bounty")
		target.max_hp=original_hp
		target.hp=minf(target.hp,original_hp)
	rocks.clear()
	wells.clear()
	gems.clear()

func expire(game) -> void:
	if resolved or id.is_empty():return
	match id:
		"performance":
			var win=possible>0 and earned*100>=GOAL*possible
			_finish(game,win,("达标" if win else "未达标")+"  "+accuracy())
		"bounty":_finish(game,false,"追踪超时")
		"treasure":
			_finish(game,collected>0,"收集 %d / %d    +%d 星屑"%[collected,TREASURE_COUNT,collected*TREASURE_VALUE])
		_:_finish(game,true,"成功穿越")

func accuracy() -> String:
	return "%.1f%%"%(100.*earned/possible) if possible>0 else "暂无判定"

func step(game,dt: float) -> void:
	if id.is_empty() or resolved or not game.endless_run or game.state!="combat":return
	var now=float(game.music.timeline)
	if now<starts:
		previous=game.player
		return
	if now>=ends:
		expire(game)
		return
	match id:
		"meteor":_storm(game,now)
		"treasure":_treasure(game,dt)
		"gravity":_gravity(game,now)
		"bounty":
			if target_uid<0:_mark_target(game)
	previous=game.player

func _storm(game,now: float) -> void:
	# Each front telegraphs its course for a full second before moving.
	if now>=next_batch and ends-now>2.5:
		next_batch=now+2.25
		var forward=Vector2(layout_rng.randf_range(-.56,.56),1.).normalized()
		var opening=layout_rng.randi_range(-2,2)
		var shift=layout_rng.randf_range(-48.,48.)
		for lane in range(-4,5):
			if lane==opening:continue
			var start=game.player+forward.orthogonal()*(lane*143.+shift)-forward*590.
			rocks.append({"at":start,"start":start,"velocity":forward*layout_rng.randf_range(395.,495.),
				"radius":layout_rng.randf_range(27.,43.),"launch":now+1.,"angle":layout_rng.randf_range(0.,TAU)})
	for i in range(rocks.size()-1,-1,-1):
		var rock=rocks[i]
		var age=now-float(rock.launch)
		if age<0.:continue
		var before=rock.at-previous
		rock.at=rock.start+rock.velocity*age
		var after=rock.at-game.player
		var gap=Geometry2D.get_closest_point_to_segment(Vector2.ZERO,before,after).length()
		if gap<rock.radius+13.:
			rocks.remove_at(i)
			game.fx.ring(rock.at,COLORS.meteor,rock.radius*1.6,.24)
			game.last_damage_reason="陨石风暴"
			game.hurt_player(1.)
			if game.state!="combat":return
		elif age>3.6:rocks.remove_at(i)

func _treasure(game,dt: float) -> void:
	if gems.is_empty():
		# Aim inwards, including at a corner. Keep the unclaimed gems out of
		# the normal pickup list, which is automatically banked at wave end.
		var bounds: Rect2=game.field().grow(-50.)
		var inward=bounds.get_center()-game.player
		var direction=inward.normalized() if inward.length()>1000. else game.movement_facing
		direction=direction.rotated(layout_rng.randf_range(-.32,.32))
		for i in TREASURE_COUNT:
			var at=game.player+direction*(260.+i*111.)+direction.orthogonal()*sin(i*.43)*195.
			gems.append(at.clamp(bounds.position,bounds.end))
	var reach=175.*float(game.stats_snapshot.get("magnet",1.))*game.endless_rewards.pickup_multiplier()
	for i in range(gems.size()-1,-1,-1):
		var distance=gems[i].distance_to(game.player)
		if distance<reach:gems[i]=gems[i].move_toward(game.player,dt*(350.+distance*3.))
		if gems[i].distance_to(game.player)<=28.:
			gems.remove_at(i)
			collected+=1
			game.collect_pickup({"amount":TREASURE_VALUE})
			bonus_dust+=TREASURE_VALUE
	if gems.is_empty():expire(game)

func _gravity(game,now: float) -> void:
	if now>=next_batch:
		next_batch=now+6.
		origin=game.player
		axis=Vector2.from_angle(layout_rng.randf_range(0.,TAU))
		wells.resize(2)
	var t=6.-(next_batch-now)
	for i in 2:
		var side=1. if i==0 else -1.
		# Offset the two passes so their forces do not cancel at entry.
		var phase=t-.7*i
		wells[i]=origin+side*(axis*(phase-3.)*190.+axis.orthogonal()*(150.+68.*sin(phase*1.4)))

func drift(player: Vector2,now: float) -> Vector2:
	if id!="gravity" or not active(now):return Vector2.ZERO
	var pull=Vector2.ZERO
	for well in wells:
		var delta=well-player
		pull+=delta.normalized()*(1.-smoothstep(0.,WELL_RADIUS,delta.length()))*190.
	return pull.limit_length(190.)

func _mark_target(game) -> void:
	# Upgrade an existing arrival so bounty waves use the same warning and
	# separation rules as ordinary ones, without stealing the elite slot.
	var best=INF
	var target: Dictionary={}
	for enemy in game.enemies:
		if enemy.hp<=0. or not game.SWARM.is_ordinary(enemy):continue
		var gap=game.player.distance_squared_to(enemy.at)
		if gap<best:
			best=gap
			target=enemy
	if target.is_empty():return
	target_uid=int(target.uid)
	target.bounty=true
	original_hp=float(target.max_hp)
	var bonus=95.+mini(wave,32)*5.
	target.max_hp+=bonus
	target.hp+=bonus

func guide(game) -> Vector2:
	if id=="bounty" and game.by_id.has(target_uid):return game.by_id[target_uid].at
	if id=="treasure" and not gems.is_empty():
		var nearest=gems[0]
		for at in gems:
			if at.distance_squared_to(game.player)<nearest.distance_squared_to(game.player):nearest=at
		return nearest
	return Vector2.INF
