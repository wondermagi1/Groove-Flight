extends RefCounted
## Run-only progression. The campaign's two-stack rewards and its shops stay separate.
const C=preload("res://scripts/arsenal_catalog.gd")
const BALANCE=preload("res://scripts/run_balance.gd")
const GROUPS=["火力","生存","机动与补给"]
const COLORS=[Color("ffbc82"),Color("7de1c9"),Color("9cbdff")]
# Title, icon, increments for waves 1/6/12, maximum permanent picks.
const UPGRADES={
	"ballistic":["实弹标定","steady_feed",[3.,4.,5.],8],
	"energy":["能量调谐","reprise_engine",[3.,4.,5.],8],
	"power":["动力增幅","breach_wings",[3.,4.,5.],8],
	"support":["支援协议","relay_crown",[3.,4.,5.],8],
	"bullet_multiplier":["口径校准","guard_break",[.06,.075,.09],8],
	"crit_chance":["精密瞄具","calibrated_sight",[.035,.04,.045],6],
	"crit_damage":["暴击增幅","phase_lattice",[.15,.20,.25],4],
	"max_health":["船体加固","field_medkit",[2.,2.,3.],6],
	"armor":["复合装甲","armor_mesh",[.55,.70,.85],6],
	"regen":["纳米修复","perfect_repair",[.025,.030,.035],4],
	"move_percent":["矢量推进","quick_thrusters",[.045,.055,.065],5],
	"magnet":["回收磁场","echo_magnet",[.16,.20,.24],5],
	"luck":["航路直觉","star_dividend",[3.,4.,5.],5],
	"dust":["即时补给","supply_cache",[18.,24.,30.],0],
}
const LIMITS={"bullet_multiplier":20.,"crit_chance":.95,"crit_damage":10.,"max_health":250.,"armor":100.,"regen":25.,"move_percent":2.,"magnet":8.,"luck":100.}
const STATS={"bullet_multiplier":"单发伤害倍率","crit_chance":"暴击率","crit_damage":"暴击伤害","max_health":"生命上限","armor":"装甲","regen":"每秒再生","move_percent":"移速加成","magnet":"吸取范围","luck":"幸运","dust":"星屑"}
const PERCENT=["bullet_multiplier","crit_chance","crit_damage","move_percent","magnet"]

static func supply(wave: int) -> int:
	return 66+mini(84,6*maxi(0,wave-1))

static func reroll(wave: int) -> int:
	return 12+mini(12,2*floori(maxi(0,wave-1)/3.))

static func price(row: Dictionary,wave: int) -> int:
	# Reach the final price band with the supply cap. Cheap parts still
	# serve as merge material and repairs are priced by their effect.
	var scale=1.80+.06*mini(14,maxi(0,wave-1))
	var cost=float(row.cost)
	match str(row.category):
		"defense":
			cost*=.94
			if row.id in ["d_regenerator","d_rest_cradle","d_hunter_patch","d_medical_converter","d_salvage_pump"]:cost*=1.24
			if row.id=="d_life_battery":cost=9.
			if row.id=="d_ablative":cost=16.
			if row.id=="d_recovery_dynamo":cost=14.
		"core":cost*=1.08
		"mod":cost*=.90
	return maxi(1,roundi(cost*scale))

static func equipment(loadout) -> Dictionary:
	var tags={}
	for slot in loadout.heads():
		var row=C.item(loadout.find(loadout.slots[slot]).kind)
		if row.category!="weapon":continue
		for key in ["attr","family","visual_class"]:tags[row[key]]=true
	return tags

static func usable(row: Dictionary,tags: Dictionary) -> bool:
	if row.category=="weapon":return C.is_item_available(row.id)
	# The current song scheduler disables repeat. Selling its old tradeoffs
	# would charge the player for a damage penalty with no extra shot.
	var applies=false
	var flat=false
	var penalty=false
	for rule in row.get("rules",[]):
		if rule.key=="repeat":return false
		var target=str(rule.get("target",""))
		if not target.is_empty() and not tags.has(target):continue
		if rule.key=="count" and rule.value>0:flat=true
		if rule.key=="damage_percent" and rule.value<0:penalty=true
		if rule.value>0 or rule.key in ["spread_percent","rotate","offset_side","turn_deg"]:applies=true
	# A lone extra projectile with a damage penalty loses total output on
	# high-count builds. Keep those legacy parts out of Endless shops.
	return applies and not (flat and penalty and row.category=="mod")

static func preferred(row: Dictionary,slot: int,wave: int,tags: Dictionary) -> bool:
	match slot:
		0:return tags.has(row.attr) and price(row,wave)<=floori(supply(wave)*.60)
		3:return row.category=="mod" and row.id!="westwind"
		4:return row.category=="defense" and price(row,wave)<=floori(supply(wave)*.40)
		5:return row.category==("core" if wave>=4 and wave%2==0 else "rhythm")
	return false

static func stage(wave: int) -> int:
	return 2 if wave>=12 else (1 if wave>=6 else 0)

static func arrival_kind(wave: int,group: int,seed_value: int) -> String:
	# Limit consecutive heavy arrivals instead of letting a single lucky
	# roll decide the entire second wave. Only the launch order is seeded.
	if wave==1:return "mote"
	var heavy=["armor","splitter","sentinel","lance","mirror"]
	var slot=posmod(group+seed_value%8+wave,8)
	var order=[0,4,2,6,1,5]
	var quota=clampi(wave-1,1,6)
	var rank=order.find(slot)
	if rank>=0 and rank<quota:
		return heavy[posmod(rank+seed_value%19+wave+group/8,mini(wave-1,heavy.size()))]
	return "dart" if posmod(group+wave,3)==0 else "mote"

static func _format(key: String,value: float) -> String:
	if key in PERCENT:return String.num(value*100.,1).trim_suffix(".0")+"%"
	return String.num(value,3).trim_suffix(".0")

static func _card(game,key: String,group: int,tier: int,temporary: bool=false) -> Dictionary:
	var spec: Array=UPGRADES[key]
	var grant=game.loadout.endless_grants.get(key,{})
	var count=int(grant.get("count",0))
	var stats: Dictionary=game.stats_snapshot
	var current=float(game.dust if key=="dust" else stats[key])
	var amount=float(spec[2][tier])
	if temporary:amount=.20 if group==0 else .12
	elif key!="dust" and count>=int(spec[3]):return {}
	amount=minf(amount,float(LIMITS.get(key,1000.))-current) if key!="dust" else amount
	if amount<.0001:return {}
	var label=str(STATS.get(key,C.GROWTH.ATTR_NAMES.get(key,"")))
	var after=current+amount
	if key=="bullet_multiplier":
		after=BALANCE.bonus_damage(after-1.)
		current=BALANCE.bonus_damage(current-1.)
	var effect="%s  +%s"%[label,_format(key,after-current)]
	var note="本局生效"
	if key=="max_health":note="同时恢复 %d 点生命"%int(amount)
	elif key=="luck":note="提高高品质补给的出现概率"
	elif key=="dust":note="立即到账，可在本站使用"
	elif key=="armor":note="承伤减免  %.1f%% → %.1f%%"%[100.-100./(1.+.12*current),100.-100./(1.+.12*(current+amount))]
	elif key=="regen":note="每 30 秒额外恢复 %s 生命"%String.num(amount*30.,2)
	elif C.GROWTH.ATTR_NAMES.has(key):note="强化已装备的%s系武器"%label
	if temporary:note="本组永久强化已满，下一波生效"
	return {"type":"boon","id":"endless_"+key,"key":key,"group":group,"color":COLORS[group],
		"tag":GROUPS[group],"title":str(spec[0]),"icon":spec[1],"value":amount,"detail":effect,
		"before":_format(key,current),"after":_format(key,after),"note":note,
		"temporary":temporary,"count":count,"limit":int(spec[3])}

static func choices(game,previous: Array=[]) -> Array[Dictionary]:
	var groups=[["bullet_multiplier","crit_chance"],["max_health","armor","regen"],["move_percent","magnet","luck","dust"]]
	var tags=equipment(game.loadout)
	for attr in C.GROWTH.ATTR_NAMES:
		if tags.has(attr):groups[0].append(attr)
	if float(game.stats_snapshot.crit_chance)>=.15:groups[0].append("crit_damage")
	# Refreshing this one decision must not roll the shop, enemies or event bag.
	var rng=RandomNumberGenerator.new()
	rng.seed=game.run_seed^(game.wave*131071)^(0x626F6F6E if previous.is_empty() else 0x726F6C6C)
	var result: Array[Dictionary]=[]
	var tier=stage(game.wave)
	for i in groups.size():
		var pool=[]
		for key in groups[i]:
			var card=_card(game,key,i,tier)
			if not card.is_empty():pool.append(card)
		if pool.is_empty():
			# Long runs never lose an entire column when a group fills up.
			var temporary=_card(game,"bullet_multiplier" if i==0 else "regen",i,tier,true)
			if temporary.is_empty():
				temporary=_card(game,"dust",i,tier)
				temporary.id="reserve_%d"%i
			pool.append(temporary)
		if pool.size()>1 and not previous.is_empty():
			pool=pool.filter(func(option):return option.id!=previous[i].id)
		result.append(pool[rng.randi_range(0,pool.size()-1)])
	return result

static func grant(game,card: Dictionary) -> void:
	var key=str(card.key)
	if key=="dust":
		game.dust+=int(card.value)
		return
	var grants: Dictionary=game.loadout.endless_grants
	if not grants.has(key):grants[key]={"name":card.title,"count":0,"value":0.,"temporary":0.}
	if card.temporary:grants[key].temporary=float(card.value)
	else:
		grants[key].count+=1
		grants[key].value+=float(card.value)

static func expire(loadout) -> void:
	for grant in loadout.endless_grants.values():grant.temporary=0.
