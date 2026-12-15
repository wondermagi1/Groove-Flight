extends RefCounted
## Wave rewards owned by the current Endless run.
const BUFFS={
	"entry_shield":["护航余拍","每波前 8 秒，可抵挡一次伤害。"],
	"long_dash":["长音助推","完整按完长音时，冲刺剩余冷却减少 0.55 秒。冷却 7 秒。"],
	"star_dividend":["拾星返利","每波前 12 次实战拾取星屑，各额外获得 1 枚。"],
	"armor_mesh":["织甲回响","损失生命的伤害降低 8%。"],
	"field_medkit":["战间检修","每波开始时恢复 0.9 生命。"],
	"quick_thrusters":["双涡推进","普通飞行速度额外提高 7%。"],
	"echo_magnet":["回声磁轨","星屑吸取半径扩大 25%。"],
	"calibrated_sight":["校音瞄具","武器暴击率增加 6 个百分点，最高 80%。"],
	"steady_feed":["稳拍供能","当前弹量不超过 60% 时，武器齐射伤害提高 10%。"],
	"perfect_repair":["精准微修","累计 10 次完美判定，恢复 0.5 生命。冷却 6 秒。"],
	"guard_break":["破甲节拍","武器齐射对精英敌机造成的伤害提高 12%。"],
	"supply_cache":["压缩星库","立即获得 38 枚星屑。"],
}
const MYTHICS={
	"reprise_engine":["复奏引擎","六秒得分达到 75%，下一次齐射额外发射 25% 弹体，至少 1 发。每段一次，沿用武器弹量上限。"],
	"breach_wings":["破围机翼","冲刺时冲击前方航线，最多命中 6 架普通敌机。冷却 10 秒。"],
	"stardust_reactor":["星尘反应堆","每拾取 16 枚星屑恢复 1 点生命。冷却 8 秒。"],
	"aegis_core":["守护核心","生命降至 40% 或以下后，可抵挡下一次伤害。每波一次。"],
	"redline_drive":["红线驱动","冲刺的基础冷却缩短 24%，普通飞行速度额外提高 4%。"],
	"relay_crown":["连奏冠冕","连续 8 次完美判定后，6 秒内的下两次齐射伤害提高 12%。冷却 10 秒。"],
	"gravity_spool":["引潮线圈","星屑吸取半径扩大 60%。累计拾取 10 枚星屑，释放命中至多 5 架普通敌机的脉冲。冷却 8 秒。"],
	"phase_lattice":["相位晶格","相邻两次齐射来自不同音轨时，本次齐射伤害提高 18%。冷却 3 秒。"],
}
const RESERVES={
	"reserve_stars":["远航补给","立即获得 60 星屑。仅在剩余增益不足三种时出现。"],
	"reserve_repair":["战地维修","恢复 5 点生命，未用的维修量每点折算 8 星屑。"],
}

var owned: Array[String]=[]
var mythic=""
var offers: Array[String]=[]
var cooldowns: Dictionary={}
var dust_charge=0
var dividend_left=0
var guard_until=-INF
var aegis_ready=false
var perfect_hits=0
var perfect_streak=0
var relay_shots=0
var relay_until=-INF
var last_track=-1
var reprise_window=-1

static func title(id: String) -> String:
	return str(BUFFS.get(id,MYTHICS.get(id,RESERVES.get(id,["",""])))[0])

static func description(id: String) -> String:
	return str(BUFFS.get(id,MYTHICS.get(id,RESERVES.get(id,["",""])))[1])

func reset() -> void:
	owned.clear()
	mythic=""
	offers.clear()
	cooldowns.clear()
	dust_charge=0
	perfect_hits=0
	perfect_streak=0
	relay_shots=0
	relay_until=-INF
	reprise_window=-1
	last_track=-1

func offer_wave(wave: int,rng: RandomNumberGenerator,tracks: int=3) -> void:
	offers.clear()
	if wave<3 or wave%3!=0:return
	var pool: Array=MYTHICS.keys() if wave%6==0 else BUFFS.keys()
	if tracks<2:pool.erase("phase_lattice")
	if wave%6==0 and not mythic.is_empty():
		offers.append(mythic)
		pool.erase(mythic)
	else:
		for id in owned:pool.erase(id)
	for count in range(3-offers.size()):
		if pool.is_empty():break
		var index=rng.randi_range(0,pool.size()-1)
		offers.append(pool[index])
		pool.remove_at(index)
	# Once all twelve are owned, the ordinary three paths take over.
	if not offers.is_empty() and offers.size()<3:
		for id in RESERVES:
			if offers.size()==3:break
			offers.append(id)

func choose(game,index: int) -> bool:
	if not game.endless_run or game.state!="reward" or index<0 or index>=offers.size():return false
	var id=offers[index]
	offers.clear()
	if id=="reserve_stars":game.dust+=60
	elif id=="reserve_repair":
		var restored=minf(5.,maxf(0.,game.stats_snapshot.max_health-game.health))
		_heal(game,restored)
		game.dust+=roundi((5.-restored)*8.)
	elif BUFFS.has(id):
		owned.append(id)
		if id=="supply_cache":game.dust+=38
	elif id!=mythic:
		mythic=id
		dust_charge=0
		perfect_streak=0
		relay_shots=0
		last_track=-1
	return true

func start_wave(game) -> void:
	dividend_left=12
	guard_until=game.music.timeline+8. if "entry_shield" in owned else -INF
	aegis_ready=mythic=="aegis_core"
	last_track=-1
	if "field_medkit" in owned:_heal(game,.9)

func flight_bonus() -> float:
	return (.07 if "quick_thrusters" in owned else 0.)+(.04 if mythic=="redline_drive" else 0.)

func pickup_multiplier() -> float:
	return (1.25 if "echo_magnet" in owned else 1.)*(1.60 if mythic=="gravity_spool" else 1.)

func _ready_at(id: String,now: float) -> bool:
	return now>=float(cooldowns.get(id,-INF))

func _heal(game,amount: float) -> void:
	game.health=minf(float(game.stats_snapshot.max_health),float(game.health)+amount)

func collect(game,amount: int,live: bool) -> void:
	if not live:return
	if "star_dividend" in owned and dividend_left>0:
		game.dust+=1
		dividend_left-=1
	if mythic not in ["stardust_reactor","gravity_spool"]:return
	var cost=16 if mythic=="stardust_reactor" else 10
	dust_charge=mini(cost,dust_charge+amount)
	var now=float(game.music.timeline)
	if dust_charge<cost or not _ready_at(mythic,now):return
	if mythic=="stardust_reactor":
		if game.health>=float(game.stats_snapshot.max_health):return
		_heal(game,1.)
	elif not _pulse(game,game.player,game.player,245.,5,20.,Color("9a86ff")):
		return
	dust_charge=0
	cooldowns[mythic]=now+8.

func dash(game) -> void:
	if mythic=="redline_drive":
		game.dash_cooldown*=.76
	elif mythic=="breach_wings":
		var now=float(game.music.timeline)
		var bounds: Rect2=game.field().grow(-18.)
		var end=(Vector2(game.player)+Vector2(game.dash_dir)*230.).clamp(bounds.position,bounds.end)
		if _ready_at(mythic,now) and _pulse(game,game.player,end,78.,6,34.,Color("ffbc79")):
			cooldowns[mythic]=now+10.

func _pulse(game,origin: Vector2,end: Vector2,radius: float,limit: int,damage: float,ink: Color) -> bool:
	var targets: Array[Dictionary]=[]
	for enemy in game.enemies:
		if float(enemy.hp)<=0. or not game.SWARM.is_ordinary(enemy):continue
		var point=Geometry2D.get_closest_point_to_segment(enemy.at,origin,end) if origin!=end else origin
		if point.distance_to(enemy.at)<=radius:targets.append(enemy)
	if targets.is_empty():return false
	targets.sort_custom(func(a,b):return origin.distance_squared_to(a.at)<origin.distance_squared_to(b.at))
	# Equipment pulses depend on rhythm ammo and grow more slowly than enemy HP.
	var scale=(1.+.036*mini(game.wave-1,24))*clampf(float(game.rhythm.score.ratio),.50,1.2)
	for i in range(mini(limit,targets.size())):
		game.hurt_enemy(targets[i],damage*scale,mythic,{},false,ink,origin)
	if origin!=end:game.fx.beam(origin,end,ink,10.,false,.22)
	game.fx.ring(end,ink,radius,.28)
	return true

func block(game) -> bool:
	var now=float(game.music.timeline)
	if now<=guard_until:
		guard_until=-INF
		return true
	if aegis_ready and game.health<=float(game.stats_snapshot.max_health)*.4:
		aegis_ready=false
		return true
	return false

func damage_taken(amount: float) -> float:
	return amount*.92 if "armor_mesh" in owned else amount

func judge(game,event: Dictionary) -> void:
	var now=float(game.music.timeline)
	var grade=str(event.get("grade",""))
	if grade not in ["perfect","excellent","general","miss"]:return
	if grade!="miss" and str(event.gesture)=="hold_tail" and "long_dash" in owned and game.dash_cooldown>0. and _ready_at("long_dash",now):
		game.dash_cooldown=maxf(0.,game.dash_cooldown-.55)
		cooldowns.long_dash=now+7.
	if grade=="perfect" and "perfect_repair" in owned:
		perfect_hits=mini(10,perfect_hits+1)
		if perfect_hits==10 and _ready_at("perfect_repair",now) and game.health<float(game.stats_snapshot.max_health):
			perfect_hits=0
			_heal(game,.5)
			cooldowns.perfect_repair=now+6.
	if mythic=="relay_crown":
		perfect_streak=perfect_streak+1 if grade=="perfect" else 0
		if perfect_streak>=8 and _ready_at(mythic,now):
			perfect_streak=0
			relay_shots=2
			relay_until=now+6.
			cooldowns[mythic]=now+10.

func adjust_salvo(game,trigger: Dictionary,track: int,count_limit: int) -> void:
	var score=game.rhythm.score
	var now=float(game.music.timeline)
	if "calibrated_sight" in owned:
		var chance=float(trigger.get("crit_chance",.05))
		trigger.crit_chance=maxf(chance,minf(.8,chance+.06))
	if "steady_feed" in owned and float(trigger.rhythm_ratio)<=.60001:trigger.damage*=1.10
	if "guard_break" in owned:trigger.endless_elite_bonus=true
	match mythic:
		"reprise_engine":
			if int(score.window)>0 and int(score.window)!=reprise_window and not bool(score.previous.get("carried",true)) and float(score.previous.get("accuracy",0.))>=.75 and int(trigger.count)<count_limit:
				reprise_window=int(score.window)
				trigger.count=mini(count_limit,int(trigger.count)+maxi(1,floori(float(trigger.count)*.25)))
		"relay_crown":
			if relay_shots>0 and now<=relay_until:
				trigger.damage*=1.12
				relay_shots-=1
		"phase_lattice":
			if last_track>=0 and last_track!=track and _ready_at(mythic,now):
				trigger.damage*=1.18
				cooldowns[mythic]=now+3.
			last_track=track
