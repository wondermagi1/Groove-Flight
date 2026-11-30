extends RefCounted
## Permanent pre-flight choices; no judgement, scoring or rhythm modifiers here.
const ROWS: Array[Dictionary]=[
	{"id":"hull","name":"船体加固","detail":"生命上限 +2","requires":"","stats":{"health":2.}},
	{"id":"armor","name":"复合装甲","detail":"护甲 +0.75","requires":"hull","stats":{"armor":.75}},
	{"id":"drive","name":"矢量推进","detail":"移速 +30／冲刺冷却 -0.1秒","requires":"armor","stats":{"speed":30.,"dash_cooldown":-.1}},
	{"id":"firepower","name":"火控校准","detail":"武器伤害 +5%（加到舰体倍率）","requires":"","stats":{"damage_scale":.05}},
	{"id":"magazine","name":"扩展弹舱","detail":"额外弹丸 +2","requires":"firepower","stats":{"extra_projectiles":2.}},
	{"id":"precision","name":"精密瞄具","detail":"暴击率 +2%","requires":"magazine","stats":{"crit_chance":.02}},
	{"id":"repair","name":"巡航修复","detail":"每秒回复 0.08 生命","requires":"hull","stats":{"regen":.08}},
	{"id":"penetrator","name":"弱点解析","detail":"提高暴击命中时的伤害","requires":"firepower","stats":{"crit_damage":.20}},
	{"id":"thruster","name":"引擎调校","detail":"提高常规航速，便于重新跟上护送艇。","requires":"","stats":{"speed":18.}},
	{"id":"capacitor","name":"脉冲电容","detail":"缩短两次冲刺之间的等待。","requires":"thruster","stats":{"dash_cooldown":-.14}},
	{"id":"cruise","name":"巡航喷口","detail":"进一步提高常规航速，适合长距离转场。","requires":"thruster","stats":{"speed":24.}},
	{"id":"phase_skin","name":"相位蒙皮","detail":"冲刺开始后的保护时间延长，可穿过更宽的敌阵。","requires":"capacitor","stats":{"dash_guard_seconds":.08}},
	{"id":"tractor","name":"牵引线圈","detail":"扩大拾取范围，在护送圈内也能收集更远的星屑。","requires":"","stats":{"magnet":.12}},
	{"id":"survey","name":"补给测绘","detail":"提高幸运，改善商店抽取高品质装备的机会。","requires":"tractor","stats":{"luck":2.5}},
	{"id":"drydock","name":"停靠检修","detail":"每座远征补给站首次进店时修复舰体，最多恢复到当前生命上限。","requires":"tractor","stats":{"dock_repair":2.}},
	{"id":"salvage","name":"深空打捞","detail":"扩大拾取范围并提高幸运，适合依靠购买装备成形的航线。","requires":"survey","stats":{"magnet":.18,"luck":1.5}},
	{"id":"bulkhead","name":"隔舱骨架","detail":"为重型配装补足基础耐久。","requires":"armor","stats":{"health":2.,"armor":.35}},
	{"id":"hardplate","name":"烧蚀外壳","detail":"增加常驻护甲，降低碰撞与弹幕承伤。","requires":"bulkhead","stats":{"armor":.70}},
	{"id":"medbay","name":"自愈管路","detail":"提高持续维修速率，适合长时间交火。","requires":"repair","stats":{"regen":.04}},
	{"id":"sealant","name":"密封隔膜","detail":"加固维生隔层并提高自然恢复。","requires":"medbay","stats":{"health":1.,"regen":.03}},
	{"id":"survival_cell","name":"缓冲内衬","detail":"在护甲加成之外保留额外生命余量。","requires":"bulkhead","stats":{"health":1.,"armor":.35}},
	{"id":"chamber","name":"副供弹口","detail":"为每次有效齐射增加一份基础弹丸额度。","requires":"magazine","stats":{"extra_projectiles":1.}},
	{"id":"bore","name":"炮膛强化","detail":"提高舰体武器倍率。","requires":"chamber","stats":{"damage_scale":.035}},
	{"id":"spotter","name":"目标解算","detail":"进一步提高暴击命中的机会。","requires":"precision","stats":{"crit_chance":.015}},
	{"id":"analysis","name":"应力测量","detail":"提高暴击命中时的伤害。","requires":"penetrator","stats":{"crit_damage":.10}},
	{"id":"predictor","name":"弹道预测","detail":"均衡提高武器倍率和暴击率。","requires":"analysis","stats":{"damage_scale":.03,"crit_chance":.01}},
	{"id":"vernier","name":"微推引擎","detail":"提高常规航速，便于回到护送或共振范围。","requires":"cruise","stats":{"speed":14.}},
	{"id":"sprint","name":"巡航线圈","detail":"进一步提高转场速度。","requires":"vernier","stats":{"speed":16.}},
	{"id":"recovery","name":"回流电容","detail":"缩短冲刺后重新积累能量的时间。","requires":"capacitor","stats":{"dash_cooldown":-.07}},
	{"id":"gyro","name":"惯性稳定器","detail":"延长冲刺护盾，并略增常规航速。","requires":"phase_skin","stats":{"dash_guard_seconds":.045,"speed":8.}},
	{"id":"slip","name":"短程增压","detail":"提升短间隔连续走位的能力。","requires":"recovery","stats":{"dash_guard_seconds":.04,"dash_cooldown":-.05}},
	{"id":"net","name":"回收磁网","detail":"增加自然掉落的拾取范围。","requires":"tractor","stats":{"magnet":.09}},
	{"id":"locator","name":"残骸定位","detail":"进一步扩大拾取范围，并改善补给抽取。","requires":"salvage","stats":{"magnet":.12,"luck":1.}},
	{"id":"quartermaster","name":"货舱调度","detail":"提高商店抽取高品质装备的机会。","requires":"survey","stats":{"luck":1.3}},
	{"id":"refit","name":"机库快修","detail":"补给首次开启时的维修量再加 1。","requires":"drydock","stats":{"dock_repair":1.}},
	{"id":"workshop","name":"应急工坊","detail":"提高航行中的维修速度和回收范围。","requires":"refit","stats":{"regen":.055,"magnet":.06}}
]
const BRANCHES=[
	["舰体工程","hull","armor","repair","drive","bulkhead","hardplate","medbay","sealant","survival_cell"],
	["武器工程","firepower","magazine","penetrator","precision","chamber","bore","spotter","analysis","predictor"],
	["推进工程","thruster","capacitor","cruise","phase_skin","vernier","sprint","recovery","gyro","slip"],
	["远征后勤","tractor","survey","drydock","salvage","net","locator","quartermaster","refit","workshop"],
]
const DEFAULT_STATS={"crit_chance":.05,"crit_damage":1.5,"magnet":1.,"dash_guard_seconds":.23}
const CAPS={"health":6.,"armor":2.40,"regen":.20,"speed":84.,"damage_scale":.12,"extra_projectiles":5.,"crit_chance":.05,"crit_damage":.35,"dash_cooldown":.32,"dash_guard_seconds":.18,"magnet":.62,"luck":7.,"dock_repair":3.}
const MAX_POINTS=10
static func node_spec(id: String) -> Dictionary:
	for row in ROWS:
		if row.id==id:return row
	return {}

static func value(craft: Dictionary,key: String) -> float:
	return float(craft.get(key,DEFAULT_STATS.get(key,0.)))

static func points(records: Dictionary) -> int:
	var clears=0
	for id in records:
		if records[id] is Dictionary and int(records[id].get("clears",0))>0:clears+=1
	return mini(MAX_POINTS,2+clears)
static func clean(value,capacity: int) -> Array[String]:
	var result: Array[String]=[]
	if not (value is Array):return result
	for row in ROWS:
		if str(row.id) in value and result.size()<maxi(0,capacity) and (str(row.requires).is_empty() or str(row.requires) in result):result.append(str(row.id))
	return result
static func apply(craft: Dictionary,selection: Array,capacity: int) -> Dictionary:
	var result=craft.duplicate(true);var valid=clean(selection,capacity)
	var gains: Dictionary={}
	for row in ROWS:
		if str(row.id) not in valid:continue
		for key in row.stats:
			gains[key]=float(gains.get(key,0.))+float(row.stats[key])
	for key in gains:
		var cap=float(CAPS[key])
		result[key]=value(craft,key)+clampf(float(gains[key]),-cap,cap)
	result.health=roundi(float(result.health));result.dash_cooldown=maxf(.35,float(result.dash_cooldown))
	return result
