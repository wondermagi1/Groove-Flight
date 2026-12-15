extends RefCounted
## Checkpoints read the existing combat receipts. Neither viewing the catalogue
## nor saving settings can award anything or modify a loadout.
const DATA=preload("res://scripts/arsenal_catalog.gd")
const PLANETS=preload("res://scripts/planet_catalog.gd")
const GROUPS={"rhythm":"演奏","expedition":"远征","endless":"无尽","weapons":"武器"}
const SECTION="flight_achievements"
const SAVED_STATS=["combo","bursts","perfects","wave","events","arsenal"]

var goals: Array[Dictionary]=[
	{"id":"combo","group":"rhythm","title":"稳住节拍","hint":"单局连续命中 30 个音符","stat":"combo","target":30},
	{"id":"burst","group":"rhythm","title":"高光时刻","hint":"首次开启音乐爆发","stat":"bursts","target":1},
	{"id":"perfect","group":"rhythm","title":"绝佳听感","hint":"累计获得 500 次 Perfect","stat":"perfects","target":500},
	{"id":"first_clear","group":"expedition","title":"首航告捷","hint":"通关任意一颗行星","stat":"planets","target":1},
	{"id":"all_clear","group":"expedition","title":"八星巡航","hint":"通关全部八颗行星","stat":"planets","target":PLANETS.IDS.size()},
	{"id":"prism","group":"expedition","title":"穿越棱镜","hint":"在棱镜灾变难度通关任意行星","stat":"hard","target":1},
	{"id":"wave6","group":"endless","title":"渐入佳境","hint":"无尽演奏抵达第 6 波","stat":"wave","target":6},
	{"id":"events","group":"endless","title":"随机应变","hint":"累计完成 5 次无尽随机事件","stat":"events","target":5},
	{"id":"wave18","group":"endless","title":"漫长旅途","hint":"无尽演奏抵达第 18 波","stat":"wave","target":18},
	{"id":"quartet","group":"weapons","title":"四重奏","hint":"单局用 4 种武器造成伤害","stat":"arsenal","target":4},
	{"id":"collector","group":"weapons","title":"多面手","hint":"累计用 12 种武器造成伤害","stat":"weapons","target":12},
	{"id":"complete","group":"weapons","title":"满载星海","hint":"用每种现役武器造成过伤害","stat":"weapons","target":DATA.playable_weapons().size()}
]
var unlocked: Dictionary={}
var used: Dictionary={}
var recent: Array[String]=[]
var stats: Dictionary={}
var _samples: Dictionary={}
var _active=false

func total_count() -> int:
	return goals.size()

func progress(goal: Dictionary) -> int:
	return mini(int(goal.target),int(stats.get(goal.stat,0)))

func _unlock(announce: bool) -> void:
	for goal in goals:
		if unlocked.has(goal.id) or progress(goal)<goal.target:continue
		unlocked[goal.id]=true
		if announce:recent.append(goal.title)

static func _number(value) -> int:
	if not (value is float or value is int) or not is_finite(float(value)):return 0
	if value<0 or value>999999999 or value!=int(value):return 0
	return int(value)

func _records(game) -> void:
	# Planet records already include hard-mode victories in the general totals.
	var cleared=0
	var hard=0
	for id in PLANETS.IDS:
		var record=game.planet_record(id)
		var hard_clear=_number(record.hard_clears)>0
		if hard_clear:hard+=1
		if hard_clear or _number(record.clears)>0:cleared+=1
	stats.planets=cleared
	stats.hard=hard
	stats.wave=maxi(stats.get("wave",0),_number(game.endless_record.wave))
	stats.weapons=used.size()

func restore(config: ConfigFile,game) -> void:
	_active=false
	recent.clear()
	_samples.clear()
	unlocked.clear()
	used.clear()
	stats.clear()
	for stat in SAVED_STATS:
		stats[stat]=_number(config.get_value(SECTION,stat,0))
	var ids=config.get_value(SECTION,"used",[])
	if ids is Array or ids is PackedStringArray:
		for id in ids:
			if id is String and DATA.is_weapon_audio_ready(id):used[id]=true
	stats.arsenal=mini(stats.arsenal,used.size())
	_records(game)
	# Historical records may prove a clear or a reached wave. Never infer
	# rhythm marks, used equipment, or event completions from a score.
	_unlock(false)

func store(config: ConfigFile) -> void:
	for stat in SAVED_STATS:
		config.set_value(SECTION,stat,stats.get(stat,0))
	config.set_value(SECTION,"used",used.keys())

func begin_run() -> void:
	_active=true
	recent.clear()
	_samples.clear()

func _accumulate(key: String,total: int) -> void:
	var previous=int(_samples.get(key,0))
	if total<=previous:return
	stats[key]=mini(999999999,int(stats.get(key,0))+total-previous)
	_samples[key]=total

func observe(game) -> bool:
	if not _active or game.is_preview or game.free_music_run:return false
	var before=stats.duplicate()
	_records(game)
	stats.combo=maxi(stats.get("combo",0),game.rhythm.best_combo)
	stats.bursts=maxi(stats.get("bursts",0),game.overdrive.activations)
	_accumulate("perfects",game.rhythm.perfects)
	if game.endless_run:
		stats.wave=maxi(stats.wave,game.wave)
		_accumulate("events",game.endless_events.completed)
	var seen={}
	for row in game.receipt.total.values():
		if row.damage<=0. or not DATA.is_weapon_audio_ready(row.kind):continue
		seen[row.kind]=true
		used[row.kind]=true
	stats.weapons=used.size()
	stats.arsenal=maxi(stats.get("arsenal",0),seen.size())
	_unlock(true)
	return before!=stats
