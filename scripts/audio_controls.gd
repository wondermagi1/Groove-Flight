extends RefCounted
## Separate live buses: volume changes never rebuild or stop the scan clock.
const SCHEMA=4
const MASTER="GrooveFlight_Master"
const MUSIC="GrooveFlight_Music"
const WEAPONS="GrooveFlight_Weapons"
const RHYTHM="GrooveFlight_rhythm"
const KILL_CEILING_DB=-2.
const DEFAULTS={"master":.75,"music":.75,"weapons":.255,"kill":.55,"pickup":.55,"shield":.55,"combat":.55,"ui":.55,"alerts":.55,"rhythm":.48}
const COMBAT_PRESET={"music":.75,"weapons":0.,"kill":.35,"pickup":.32,"shield":.50,"combat":.20,"ui":.22,"alerts":.42,"rhythm":.36}
const CONTROLS=[
	["master","总音量","控制所有游戏声音"],
	["music","背景音乐","菜单与关卡背景音乐"],
	["rhythm","音游反馈","击键判定、长按与连击提示"],
	["kill","击杀鼓点","击败敌人后的低沉鼓声与连续鼓点"],
	["pickup","道具与拾取","拾取金币、补给与掉落物的清脆声音"],
	["shield","受击与护盾","我方受击、碰撞和护盾反馈"],
	["combat","命中与爆炸","武器打中敌人、爆炸等战斗声音"],
	["ui","界面声音","菜单、操作和奖励提示"],
	["alerts","敌群与危险警报","敌军入场、精英与Boss警报；独立于按钮音量"]
]
const BUSES={"master":MASTER,"music":MUSIC,"weapons":WEAPONS,"kill":"GrooveFlight_kill","pickup":"GrooveFlight_pickup","shield":"GrooveFlight_shield","combat":"GrooveFlight_hit","ui":"GrooveFlight_ui","alerts":"GrooveFlight_alert","rhythm":RHYTHM}
static func clean(value,fallback: float) -> float:
	if not (value is int or value is float) or not is_finite(float(value)): return fallback
	return clampf(float(value),0.,1.)
static func normalize(settings: Dictionary) -> void:
	for key in DEFAULTS: settings[key]=clean(settings.get(key,DEFAULTS[key]),float(DEFAULTS[key]))
	settings.audio_schema=SCHEMA
static func restore(settings: Dictionary,config: ConfigFile) -> void:
	for key in DEFAULTS: settings[key]=config.get_value("settings",key,DEFAULTS[key])
	if int(config.get_value("settings","audio_schema",1))<2:
		# Previously the music slider multiplied weapons, and sfx covered all feedback.
		settings.weapons=clean(config.get_value("settings","weapons",.34),.34)*clean(settings.music,.75)
		var feedback=clean(config.get_value("settings","sfx",.55),.55)
		for key in ["kill","pickup","shield","combat","ui"]: settings[key]=feedback
	if not config.has_section_key("settings","alerts"):
		# Preserve the old combined control, including a deliberate0% mute.
		settings.alerts=settings.ui
	if not config.has_section_key("settings","rhythm") and clean(settings.ui,.55)<=0.:
		settings.rhythm=0.
	normalize(settings)
static func store(settings: Dictionary,config: ConfigFile) -> void:
	normalize(settings)
	for key in DEFAULTS: config.set_value("settings",key,settings[key])
	config.set_value("settings","audio_schema",SCHEMA)
static func ensure_buses() -> void:
	# Parents must appear before children in Godot's right-to-left bus graph.
	var routing=[[MASTER,"Master"],[MUSIC,MASTER],[WEAPONS,MASTER],["GrooveFlight_ui",MASTER],["GrooveFlight_alert",MASTER],["GrooveFlight_pickup",MASTER],["GrooveFlight_shield",MASTER],["GrooveFlight_hit",MASTER],["GrooveFlight_kill",MASTER],[RHYTHM,MASTER]]
	for pair in routing:
		var index=AudioServer.get_bus_index(pair[0])
		if index<0:
			AudioServer.add_bus(); index=AudioServer.bus_count-1; AudioServer.set_bus_name(index,pair[0])
		if AudioServer.get_bus_send(index)!=pair[1]: AudioServer.set_bus_send(index,pair[1])
	_limit_bus(RHYTHM,-4.5)
	_limit_bus(BUSES.kill,KILL_CEILING_DB)
static func _limit_bus(bus: String,ceiling_db: float) -> void:
	var index=AudioServer.get_bus_index(bus)
	for i in AudioServer.get_bus_effect_count(index):
		if AudioServer.get_bus_effect(index,i) is AudioEffectHardLimiter:return
	var limiter=AudioEffectHardLimiter.new()
	limiter.ceiling_db=ceiling_db
	limiter.release=.06
	AudioServer.add_bus_effect(index,limiter)
static func apply(settings: Dictionary) -> void:
	ensure_buses(); normalize(settings)
	for key in DEFAULTS:
		var index=AudioServer.get_bus_index(BUSES[key]); var gain=float(settings[key])
		AudioServer.set_bus_mute(index,key=="weapons" or gain<=0.)
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(.0001,gain)))
