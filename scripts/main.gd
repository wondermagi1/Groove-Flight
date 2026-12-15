extends Node2D
## A standalone rhythm shooter. This project never loads a Foldbound save or scene.
const C=preload("res://scripts/arsenal_catalog.gd")
const RHYTHM_SKIN=preload("res://scripts/rhythm_skin.gd")
const LOADOUT=preload("res://scripts/arsenal_loadout.gd")
const FLEET=preload("res://scripts/fleet_catalog.gd")
const TALENTS=preload("res://scripts/flight_talents.gd")
var talent_selection: Array[String]=[]
var talent_return_state="title"
var dash_guard_seconds=.23
var dock_repair=0.
const ART=preload("res://scripts/fleet_art.gd")
const WEAPON_CODEX=preload("res://scripts/weapon_codex.gd")
const MACHINE_ART=preload("res://scripts/planet_machine_art.gd")
const BACKDROP_ASSETS=preload("res://scripts/planet_backdrop_assets.gd")
const PLAN=preload("res://scripts/wave_plan.gd")
const BALANCE=preload("res://scripts/run_balance.gd")
const DOCTRINES=preload("res://scripts/combat_doctrines.gd")
const PLANETS=preload("res://scripts/planet_catalog.gd")
const SCORE=preload("res://scripts/composer_score.gd")
const CLOCK=preload("res://scripts/music_clock.gd")
const AUDIO=preload("res://scripts/audio_controls.gd")
const FORMATION=preload("res://scripts/formation_motion.gd")
const SWARM=preload("res://scripts/contact_swarm.gd")
const BOSS_SCORE=preload("res://scripts/boss_score.gd")
const RECEIPT=preload("res://scripts/combat_receipt.gd")
const EMISSION=preload("res://scripts/weapon_emission.gd")
const VISUALS=preload("res://scripts/weapon_visuals.gd")
const WAVES=preload("res://scripts/wave_weapons.gd")
const PROJECTILE_FIELDS=preload("res://scripts/projectile_fields.gd")
const ENERGY_WEAPONS=preload("res://scripts/energy_arsenal.gd")
const SALVOS=preload("res://scripts/salvo_patterns.gd")
const RHYTHM=preload("res://scripts/rhythm_gate.gd")
const ARRIVAL=preload("res://scripts/enemy_arrival.gd")
const PATHS=preload("res://scripts/build_paths.gd")
const MISSION=preload("res://scripts/planet_mission.gd")
const EXPEDITION=preload("res://scripts/planet_expedition.gd")
const PLANET_MUSIC=preload("res://scripts/planet_music_catalog.gd")
const PLAYLIST=preload("res://scripts/endless_playlist.gd")
const ENDLESS_REWARDS=preload("res://scripts/endless_rewards.gd")
const ENDLESS_ELITE=preload("res://scripts/endless_elite.gd")
const LEVEL_MUSIC_PATH="res://audio/authorized/scott_buckley/filaments.ogg"
const URANUS_MUSIC_PATH=LEVEL_MUSIC_PATH
const RECORDED_WEAPON_GROUPS={
	"recorded_crude":"res://audio/authorized/weapon_crude_fire_group_6s.wav",
	"recorded_crude_rare":"res://audio/authorized/weapon_crude_fire_group_6s.wav",
	"recorded_crude_legend":"res://audio/authorized/weapon_crude_fire_group_6s.wav",
	"recorded_ballistic":"res://audio/authorized/weapon_ballistic_cycle_16s.wav",
	"recorded_ballistic_rare":"res://audio/authorized/weapon_ballistic_cycle_16s.wav",
	"recorded_ballistic_legend":"res://audio/authorized/weapon_ballistic_cycle_16s.wav"
}
const MAX_ENEMIES=1024
const MAX_BULLETS=4096
const MAX_ENEMY_BULLETS=700
const GRID=96.
const MAX_PROJECTILE_RADIUS=13.
var wave_rows: Array[Dictionary]=PLANETS.route("mercury")
var selected_doctrine: String=""
var active_doctrine: String=""
var doctrine_choice: String=""
var doctrine_planet: String="mercury"
var doctrine_return_state: String="solar"
var selected_planet: String="mercury"
var active_planet: String="mercury"
var planet_rules: Dictionary=PLANETS.combat("mercury")
var planet_records: Dictionary={}
var drop_fraction: float=0.
var mercury_drop_remainder: float=0.
var expedition_shop_tier: int=1
var wave_supply: int=0
var run_shop_seconds: float=0.
var run_total_seconds: float=0.
var energy_weapons=ENERGY_WEAPONS.new()
var energy_renderer
var loadout=LOADOUT.new()
var music
var standard_music
var rhythm=RHYTHM.new()
var overdrive=preload("res://scripts/rhythm_overdrive.gd").new()
var overdrive_pulse: float=0.
var mission=MISSION.new()
var expedition=EXPEDITION.new()
var rhythm_voices
var rhythm_key_down=[false,false,false]
var rhythm_song_loops: int=0
var rhythm_song_raw: float=0.
var rhythm_song_absolute: float=0.
var menu_music: AudioStreamPlayer
var planet_music: AudioStreamPlayer
var music_focus_until: float=-1.
var music_duck_db: float=0.
var recorded_weapon_player: AudioStreamPlayer
var recorded_weapon_players: Dictionary={}
var composer_player
var composer_score=SCORE.new()
var composer_status: String="原创示例已载入；也可以新建空白乐谱或导入 MIDI。"
var composer_return_state: String="title"
var composer_pending_battle: bool=false
var composer_holds: Array=[]
var free_music_run: bool=false
var endless_run=false
var endless_order: Array[String]=["mercury"]
var endless_playlist=PLAYLIST.new()
var endless_rewards=ENDLESS_REWARDS.new()
const PROGRESSION=preload("res://scripts/endless_progression.gd")
var boon_redrawn=false
var wave_choice=""
var endless_pursuit=preload("res://scripts/endless_pursuit.gd").new()
var endless_events=preload("res://scripts/endless_events.gd").new()
var endless_director=preload("res://scripts/endless_director.gd").new()
var endless_market=preload("res://scripts/endless_market.gd").new()
var finale_pending=false
var endless_cleared=false
var endless_clears=0
var endless_record={"wave":0,"score":0,"seconds":0.}
var achievements=preload("res://scripts/flight_achievements.gd").new()
var composer_autosave: Timer
var audio_transcriber
var composer_recognition: Dictionary={}
var composer_preview_name: String=""
var fx
var fleet_batch
var weapon_renderer
var ui
var background: ShaderMaterial
var background_layer: CanvasLayer
var post: ColorRect
var selected_ship: String="hex"
var selected_pilot: String="echo"
var move_speed: float=470.
var dash_recharge: float=1.6
var pilot_amp_until: float=-1.
var pilot_heal_progress: int=0
var movement_facing: Vector2=Vector2.UP
var flight_trail: Array=[]; var flight_trail_clock: float=0.
var engine_thrust: float=0.
var pending_splits: Array[Dictionary]=[]
var boss_down: bool=false
var spawn_log: Array=[]
var spawn_telegraphs: Array=[]
var total_spawned: int=0
var state: String="title"
var previous_state: String="combat"
var rng=RandomNumberGenerator.new()
var player: Vector2
var camera: Camera2D
var boss_anchor: Vector2
const WORLD=Rect2(Vector2(-6144,-6144),Vector2(12288,12288))
var facing: Vector2=Vector2.UP
var health: float=10.
var shield_points: float=0.
var shield_until: float=-1.
var salvage_charge: int=0
var salvage_ready_at: float=-1.
var player_guard_until: float=-1.
var player_guard_started: float=-10.
var shield_renderer
var pending_dash_missiles: int=0
var stats_snapshot: Dictionary={}
var event_snapshot: Dictionary={}
var proc_queue: Array=[]
var invulnerable: float=0
var dash_left: float=0
var dash_cooldown: float=0
var dash_dir: Vector2=Vector2.UP
var wave: int=0
var wave_spawn_start: int=0
var wave_picked_start: int=0
var wave_start: float=0
var spawned: int=0
var elite_spawned: bool=false
var kills: int=0
var score: int=0
var dust: int=0
var picked: int=0
var best: int=0
var enemies: Array=[]
var by_id: Dictionary={}
var spatial: Dictionary={}
var bullets: Array=[]
var enemy_bullets: Array=[]
var pickups: Array=[]
var warnings: Array=[]
var fire_log: Array=[]
var weapon_damage: Dictionary={}
var actual_steps: int=0
var next_enemy: int=1
var active_slot: int=-1
var slot_flash: float=0
var weapon_beat_state: Dictionary={}
var rewards: Array=[]
var reward_taken: bool=false
var selected_uid: int=-1
var editing_changed: bool=false
var shop_offers: Array=[]
var shop_reroll_cost: int=8
var editor_return: String="combat"
var notice: String=""
var notice_until: float=0
var settings={"backing":0.,"weapons":.255,"audio_schema":AUDIO.SCHEMA,"rhythm":AUDIO.DEFAULTS.rhythm,"kill":.55,"pickup":.55,"shield":.55,"combat":.55,"ui":.55,"alerts":.55,"music_duck":false,"audio_mix_backup":{},"groove":0.,"background_motion":.55,"text_scale":1.,"low_dynamic":false,"starting_path":0,"combat_doctrine":"","difficulty":0,"aim_mode":0,"input_bindings":{},"rhythm_offset_ms":0.,"tutorial_done":false,"tutorial_skipped":false,"master":.75,"music":.75,"sfx":.55,"reduced_fx":false,"fullscreen":true,"background_quality":2,"background_exposure":.9,"panel_attributes":true,"panel_status":true,"panel_buffs":true,"panel_inventory":true,"panel_sequencer":true,"combat_panel_attributes":false,"combat_panel_status":false,"combat_panel_buffs":false,"combat_panel_inventory":false,"combat_panel_sequencer":true}
var voices: Array[AudioStreamPlayer]=[]
var voice_index: int=0
var sound_times: Dictionary={}
var audio_cache: Dictionary={}
var weapon_codex_overlay
var weapon_codex_return_state: String="title"
var weapon_codex_music_was_held: bool=false
var test_mode: bool=false
var difficulty: int=0
var is_preview: bool=false
var simulation_only: bool=false
var receipt=RECEIPT.new()
var mixer
var lab
var pending_triggers: Array=[]
var pending_projectiles: Array=[]
var root_budgets: Dictionary={}
var preview_show_ranges: bool=false
var results_tail: float=-1.
var run_seed: int=0
var tutorial_stage: int=0
var tutorial_active: bool=false
var tutorial_origin=Vector2.ZERO
var tutorial_retimed: bool=false
var last_damage_reason: String=""
var binding_capture: String=""
var pending_resume: String=""
var kill_combo: int=0
var kill_combo_until: float=0.


func _ready() -> void:
	var test_args=OS.get_cmdline_user_args()
	test_mode=is_preview or "--grooveflight-test" in test_args or "--beatdrift-test" in test_args
	if not is_preview: bind_input()
	loadout.configure_live_rules(); loadout.reset(); load_settings(); apply_input_bindings()
	selected_doctrine="";settings.combat_doctrine=""
	background_layer=CanvasLayer.new(); background_layer.layer=-20; add_child(background_layer)
	var back=ColorRect.new(); back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background=ShaderMaterial.new(); background.shader=load("res://shaders/cyber_battlefield.gdshader"); back.material=background
	BACKDROP_ASSETS.apply(background,active_planet,int(settings.background_quality),float(settings.background_exposure))
	back.mouse_filter=Control.MOUSE_FILTER_IGNORE; background_layer.add_child(back)
	music=load("res://scripts/music.gd").new(); add_child(music); music.step_fired.connect(on_step)
	standard_music=music
	standard_music.prepared.connect(_prepared_resume)
	rhythm_voices=load("res://scripts/rhythm_voices.gd").new();rhythm_voices.game=self;add_child(rhythm_voices)
	composer_player=load("res://scripts/composer_player.gd").new(); add_child(composer_player)
	composer_player.step_fired.connect(on_step)
	composer_player.event_fired.connect(on_composer_note)
	composer_player.playback_started.connect(_composer_started)
	composer_player.failed.connect(_composer_failed)
	menu_music=AudioStreamPlayer.new(); menu_music.name="MenuMusic"
	var menu_stream=_load_audio(LEVEL_MUSIC_PATH) if not is_preview else null
	if menu_stream!=null:
		if menu_stream is AudioStreamOggVorbis: menu_stream.loop=true
		menu_music.stream=menu_stream
	add_child(menu_music)
	planet_music=AudioStreamPlayer.new(); planet_music.name="PlanetMusic"
	planet_music.volume_db=-14.; add_child(planet_music)
	planet_music.finished.connect(_endless_track_finished)
	audio_transcriber=load("res://scripts/audio_transcriber.gd").new(); add_child(audio_transcriber)
	audio_transcriber.completed.connect(_composer_recognized)
	if composer_player.has_signal("exported"): composer_player.exported.connect(_composer_exported)
	composer_autosave=Timer.new(); composer_autosave.one_shot=true; composer_autosave.wait_time=2.; add_child(composer_autosave)
	composer_autosave.timeout.connect(_save_composer_draft)
	if not test_mode and FileAccess.file_exists("user://scores/draft.beat.json"):
		var restored=composer_score.load_json("user://scores/draft.beat.json")
		if restored.ok: composer_status="已恢复上次的作曲草稿。"
	fx=load("res://scripts/fx.gd").new(); fx.z_index=8; add_child(fx)
	fleet_batch=load("res://scripts/fleet_batch.gd").new(); fleet_batch.z_index=-1; add_child(fleet_batch)
	mixer=load("res://scripts/event_mixer.gd").new(); add_child(mixer)
	rhythm.feedback.connect(_play_rhythm_feedback)
	rhythm.score.mark_recorded.connect(endless_events.record)
	for i in range(16):
		var voice=AudioStreamPlayer.new(); add_child(voice); voices.append(voice)
	weapon_renderer=load("res://scripts/weapon_render.gd").new(); weapon_renderer.z_index=2; add_child(weapon_renderer)
	energy_renderer=load("res://scripts/energy_render.gd").new(); energy_renderer.z_index=3; add_child(energy_renderer)
	shield_renderer=load("res://scripts/player_guard_render.gd").new(); shield_renderer.z_index=10; add_child(shield_renderer)
	var finish=CanvasLayer.new(); finish.layer=20; add_child(finish)
	post=ColorRect.new(); post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); post.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var material=ShaderMaterial.new(); material.shader=load("res://shaders/finish.gdshader"); post.material=material; finish.add_child(post)
	ui=load("res://scripts/ui.gd").new(); ui.game=self; add_child(ui)
	player=get_viewport_rect().size*Vector2(.5,.58)
	camera=Camera2D.new(); camera.position_smoothing_enabled=true; camera.position_smoothing_speed=9
	camera.zoom=Vector2.ONE*.65; camera.enabled=false; add_child(camera)
	if is_preview: ui.root_control.hide()
	if not test_mode:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	apply_audio(not is_preview); apply_background_quality(); ui.refresh()

const DEFAULT_KEYS={
	"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"up":[KEY_W,KEY_UP],"down":[KEY_S,KEY_DOWN],
	"dash":[KEY_SPACE],"overdrive":[KEY_SHIFT],"editor":[KEY_TAB],"pause":[KEY_ESCAPE],
	"fullscreen":[KEY_F11],"interact":[KEY_F],"rhythm_a":[KEY_J],"rhythm_b":[KEY_K],"rhythm_c":[KEY_L]
}

func bind_input() -> void:
	for retired in ["rhythm_d","overload"]:
		if InputMap.has_action(retired):InputMap.erase_action(retired)
	for action in DEFAULT_KEYS:
		if not InputMap.has_action(action):InputMap.add_action(action)
		else:InputMap.action_erase_events(action)
		for code in DEFAULT_KEYS[action]:
			var key=InputEventKey.new();key.physical_keycode=code;InputMap.action_add_event(action,key)
func field() -> Rect2:
	return expedition.bounds() if expedition.enabled else WORLD
func visible_world() -> Rect2:
	var size_value=get_viewport_rect().size/camera.zoom
	return Rect2(camera.get_screen_center_position()-size_value*.5,size_value)
func talent_points() -> int:return TALENTS.points(planet_records)
func flight_craft() -> Dictionary:return TALENTS.apply(FLEET.ship(selected_ship),talent_selection,talent_points())
func choose_talent(id: String) -> bool:
	if state not in ["title","hangar","talents"] or id in talent_selection or talent_selection.size()>=talent_points():return false
	var proposal=talent_selection.duplicate();proposal.append(id)
	var valid=TALENTS.clean(proposal,talent_points())
	if id not in valid:return false
	talent_selection=valid;save_settings();return true
func can_refund_talent(id: String) -> bool:
	if state!="talents" or id not in talent_selection:return false
	for row in TALENTS.ROWS:
		if row.requires==id and row.id in talent_selection:return false
	return true
func refund_talent(id: String) -> bool:
	if not can_refund_talent(id):return false
	talent_selection.erase(id)
	save_settings()
	return true
func reset_talents() -> void:
	if state not in ["title","hangar","talents"]:return
	talent_selection.clear();save_settings()
func wave_count() -> int: return wave_rows.size()
func wave_profile() -> Dictionary: return BALANCE.endless_wave(wave) if endless_run else wave_rows[clampi(wave-1,0,wave_rows.size()-1)]
func flagship_wave() -> bool:return not endless_run and wave==wave_count()
func load_settings() -> void:
	if test_mode: return
	var config=ConfigFile.new()
	if config.load("user://settings.cfg")!=OK: return
	for key in settings: settings[key]=config.get_value("settings",key,settings[key])
	AUDIO.restore(settings,config)
	best=int(config.get_value("score","best",0))
	selected_ship=str(FLEET.ship(str(config.get_value("fleet","ship","hex"))).id)
	selected_pilot=str(FLEET.pilot(str(config.get_value("fleet","pilot","echo"))).id)
	restore_planet_progress(config)
	talent_selection=TALENTS.clean(config.get_value("fleet","talents",[]),talent_points())
	endless_order=PLAYLIST.clean(config.get_value("endless","order",["mercury"]))
	restore_endless_record(config)
	achievements.restore(config,self)

func restore_endless_record(config: ConfigFile) -> void:
	var clears=config.get_value("endless","clears",0)
	endless_clears=clampi(clears,0,999999999) if clears is int else 0
	endless_record={"wave":0,"score":0,"seconds":0.}
	for key in endless_record:
		var number=config.get_value("endless",key,0)
		if not (number is int or number is float) or not is_finite(float(number)) or number<0:continue
		if key=="seconds":endless_record[key]=float(number)
		elif number<=999999999 and number==int(number):endless_record[key]=int(number)

func planet_record(id: String) -> Dictionary:
	var result={"attempts":0,"clears":0,"best_score":0,"best_time":0.,"hard_attempts":0,"hard_clears":0,"hard_best_score":0,"hard_best_time":0.,"last_result":""}
	var stored=planet_records.get(id,{})
	if stored is Dictionary:
		for key in result: result[key]=stored.get(key,result[key])
	return result
func is_planet_unlocked(id: String) -> bool:
	# All destinations are selectable; their threat labels guide progression.
	for row in PLANETS.rows():
		if str(row.id)==id: return true
	return false
func restore_planet_progress(config: ConfigFile) -> void:
	selected_planet=str(config.get_value("planets","selected","mercury"))
	if not is_planet_unlocked(selected_planet): selected_planet="mercury"
	planet_records.clear()
	var stored=config.get_value("planets","records",{})
	if not stored is Dictionary: return
	for row in PLANETS.rows():
		var value=stored.get(str(row.id),{})
		if not value is Dictionary: continue
		var clean={"attempts":0,"clears":0,"best_score":0,"best_time":0.,"hard_attempts":0,"hard_clears":0,"hard_best_score":0,"hard_best_time":0.,"last_result":""}
		for key in ["attempts","clears","best_score","hard_attempts","hard_clears","hard_best_score"]:
			var number=value.get(key,0)
			if number is int or number is float: clean[key]=clampi(int(number),0,999999999)
		clean.clears=mini(int(clean.clears),int(clean.attempts))
		clean.hard_clears=mini(int(clean.hard_clears),int(clean.hard_attempts))
		var best_time=value.get("best_time",0.)
		if (best_time is int or best_time is float) and is_finite(float(best_time)): clean.best_time=clampf(float(best_time),0.,86400.)
		var hard_best_time=value.get("hard_best_time",0.)
		if (hard_best_time is int or hard_best_time is float) and is_finite(float(hard_best_time)): clean.hard_best_time=clampf(float(hard_best_time),0.,86400.)
		var last=str(value.get("last_result",""))
		clean.last_result=last if last in ["clear","failed"] else ""
		planet_records[str(row.id)]=clean
func store_planet_progress(config: ConfigFile) -> void:
	config.set_value("planets","selected",selected_planet)
	config.set_value("planets","records",planet_records.duplicate(true))

func save_settings() -> void:
	if test_mode: return
	var config=ConfigFile.new()
	for key in settings: config.set_value("settings",key,settings[key])
	AUDIO.store(settings,config)
	config.set_value("score","best",best)
	config.set_value("fleet","ship",selected_ship); config.set_value("fleet","pilot",selected_pilot)
	config.set_value("fleet","talents",talent_selection.duplicate())
	config.set_value("endless","order",endless_order.duplicate())
	config.set_value("endless","clears",endless_clears)
	for key in endless_record:config.set_value("endless",key,endless_record[key])
	store_planet_progress(config)
	achievements.store(config)
	config.save("user://settings.cfg")

func _checkpoint_achievements() -> void:
	if state in ["combat","paused","reward","editor","weapon_codex"] and achievements.observe(self):
		save_settings()
func apply_audio(update_levels: bool=true) -> void:
	AUDIO.ensure_buses()
	if update_levels: AUDIO.apply(settings)
	if is_instance_valid(standard_music):
		standard_music.bus=AUDIO.WEAPONS; standard_music.volume_db=-2.
		standard_music.backing_gain=0.; standard_music.weapon_gain=1.; standard_music.groove_gain=0.
	if is_instance_valid(menu_music): menu_music.bus=AUDIO.MUSIC; menu_music.volume_db=-6.
	if is_instance_valid(planet_music):
		planet_music.bus=AUDIO.MUSIC
		planet_music.volume_db=PLANET_MUSIC.playback_gain_db(music_track_id())
	for voice in voices: voice.bus=AUDIO.WEAPONS
	for recorded_player in recorded_weapon_players.values():
		if is_instance_valid(recorded_player): recorded_player.bus=AUDIO.WEAPONS; recorded_player.volume_db=-10.
	if is_instance_valid(composer_player): composer_player.set_audio_bus(AUDIO.WEAPONS); composer_player.volume_db=-2.
	if is_instance_valid(mixer): mixer.gain=1.; mixer.low_dynamic=bool(settings.low_dynamic)
	fx.reduced=bool(settings.reduced_fx)

func set_audio_volume(key: String,value: float) -> void:
	if not AUDIO.DEFAULTS.has(key): return
	settings[key]=AUDIO.clean(value,float(AUDIO.DEFAULTS[key])); apply_audio(); save_settings()
func reset_audio_volumes() -> void:
	for key in AUDIO.DEFAULTS: settings[key]=AUDIO.DEFAULTS[key]
	apply_audio(); save_settings(); ui.refresh()

func apply_combat_mix() -> void:
	if not (settings.get("audio_mix_backup",{}) is Dictionary) or settings.get("audio_mix_backup",{}).is_empty():
		var prior: Dictionary={}
		for key in AUDIO.DEFAULTS: prior[key]=settings[key]
		settings.audio_mix_backup=prior
	for key in AUDIO.COMBAT_PRESET: settings[key]=AUDIO.COMBAT_PRESET[key]
	apply_audio(); save_settings(); ui.refresh()
func restore_previous_mix() -> void:
	var prior=settings.get("audio_mix_backup",{})
	if not (prior is Dictionary) or prior.is_empty(): return
	for key in AUDIO.DEFAULTS:
		if prior.has(key): settings[key]=AUDIO.clean(prior[key],float(AUDIO.DEFAULTS[key]))
	settings.audio_mix_backup={}; apply_audio(); save_settings(); ui.refresh()
func set_music_ducking(value: bool) -> void:
	settings.music_duck=value
	if not value: music_duck_db=0.; apply_audio(false)
	save_settings()
func request_music_space(seconds: float=.24) -> void:
	if is_preview or free_music_run or state!="combat": return
	music_focus_until=maxf(music_focus_until,music.timeline+seconds)
func apply_background_quality() -> void:
	settings.background_quality=clampi(int(settings.get("background_quality",2)),0,2)
	settings.background_exposure=clampf(float(settings.get("background_exposure",.9)),.35,1.25)
	background.set_shader_parameter("quality_level",int(settings.background_quality))
	background.set_shader_parameter("background_exposure",float(settings.background_exposure))
	if is_instance_valid(post) and post.material is ShaderMaterial:
		post.material.set_shader_parameter("strength",.10 if int(settings.background_quality)==2 else .3)
func set_background_quality(value: int) -> void:
	settings.background_quality=value; apply_background_quality(); save_settings()
func set_background_exposure(value: float) -> void:
	settings.background_exposure=value; apply_background_quality(); save_settings()
func sound(id: String,volume: float=-10.,pitch: float=1.) -> void:
	if not is_instance_valid(mixer): return
	var now=Time.get_ticks_msec()*.001
	var repeat_guard=.115 if id=="enemy_hurt" else (.075 if id in ["kill","metal","explosion"] else .035)
	if now-float(sound_times.get(id,-10))<repeat_guard: mixer.counters.limited+=1; return
	sound_times[id]=now
	if free_music_run: volume-=16. if id in ["kill","metal","explosion","pickup"] else 4.
	var sources={
		"kill":"legacy/paper-kill.wav",
		"dash":"authorized/thruster_dash.ogg",
		"metal":"legacy/metal-hit.wav",
		"explosion":"legacy/low-explosion.ogg",
		"hit":"authorized/event_collision.ogg",
		"enemy_hurt":"authorized/event_collision.ogg",
		"shield":"authorized/feedback/shield_impact.wav",
		"pickup":"authorized/feedback/pickup_coin.wav",
		"spawn":"authorized/event_spawn.ogg",
		"crude_shot":"authorized/weapon_crude_shot.ogg"
	}
	var stream=_load_audio("res://audio/"+str(sources.get(id,id+".wav")))
	if stream==null: return
	var group="pickup" if id=="pickup" else "shield" if id in ["hit","enemy_hurt","shield"] else "alert" if id in ["reward","spawn"] else ("hit" if id in ["metal","explosion"] else ("kill" if id in ["kill","ballistic_light","ballistic_medium","ballistic_heavy","crude_shot"] else "ui"))
	mixer.play(stream,group,volume,pitch)

func _load_audio(path: String) -> AudioStream:
	if audio_cache.has(path): return audio_cache[path]
	var stream: AudioStream=null
	var absolute=ProjectSettings.globalize_path(path)
	if path.ends_with(".wav") and FileAccess.file_exists(absolute) and ClassDB.class_has_method("AudioStreamWAV","load_from_file"):
		stream=AudioStreamWAV.load_from_file(absolute)
	elif ResourceLoader.exists(path):
		stream=load(path) as AudioStream
	if stream==null:
		if FileAccess.file_exists(absolute):
			if path.ends_with(".ogg") and ClassDB.class_has_method("AudioStreamOggVorbis","load_from_file"):
				stream=AudioStreamOggVorbis.load_from_file(absolute)
			elif path.ends_with(".wav") and ClassDB.class_has_method("AudioStreamWAV","load_from_file"):
				stream=AudioStreamWAV.load_from_file(absolute)
	if stream!=null: audio_cache[path]=stream
	return stream

func open_endless() -> void:
	if state not in ["title","defeat","victory"]:return
	state="endless_setup";ui.refresh()

func start_endless() -> void:
	if state!="endless_setup" and not (endless_run and state in ["victory","defeat"]):return
	if PLAYLIST.clean(endless_order).is_empty():return
	save_settings()
	start_run(0,"",false,true)

func music_track_id() -> String:
	return endless_playlist.current() if endless_run else active_planet

func _load_endless_track() -> void:
	var id=endless_playlist.current()
	var source=_load_audio(str(PLANET_MUSIC.track(id).runtime))
	if source is AudioStreamOggVorbis:
		source=source.duplicate()
		source.loop=false
	planet_music.stream=source
	planet_music.volume_db=PLANET_MUSIC.playback_gain_db(id)
	rhythm.chart_id=id
	mixer.rhythm_bank=mixer.RHYTHM_SFX.for_planet(id)

func _endless_track_finished() -> void:
	if not endless_run or not endless_playlist.started or state in ["title","defeat","victory","endless_setup"]:return
	endless_playlist.advance()
	rhythm_song_absolute=endless_playlist.absolute(0.)
	_load_endless_track()

func start_run(seed_value: int=0,planet_id: String="",use_composition: bool=false,use_endless: bool=false) -> void:
	if not planet_id.is_empty() and not is_planet_unlocked(planet_id):return
	if use_endless and PLAYLIST.clean(endless_order).is_empty():return
	_checkpoint_achievements()
	achievements.begin_run()
	if expedition.enabled and state in ["combat","paused","reward","editor","weapon_codex"]:
		_record_expedition("abandoned")
	run_shop_seconds=0.; run_total_seconds=0.; wave_supply=0
	overdrive.reset()
	overdrive_pulse=0.
	expedition_shop_tier=1
	rhythm.reset(0.,true);rhythm_key_down=[false,false,false];rhythm_voices.reset()
	planet_music.stop();planet_music.stream=null;planet_music.pitch_scale=1.;rhythm_song_loops=0;rhythm_song_raw=0.;rhythm_song_absolute=0.
	composer_holds.clear(); composer_player.stop_song(); standard_music.stop(); standard_music._running=false
	for recorded_player in recorded_weapon_players.values():
		if is_instance_valid(recorded_player):
			recorded_player.stop()
			recorded_player.stream_paused=false
			recorded_player.queue_free()
	recorded_weapon_players.clear()
	recorded_weapon_player=null
	free_music_run=use_composition; music=composer_player if use_composition else standard_music
	endless_run=use_endless and not use_composition
	endless_rewards.reset()
	boon_redrawn=false
	wave_choice=""
	if endless_run:endless_playlist.reset(endless_order)
	rhythm.playlist=endless_playlist if endless_run else null
	if not planet_id.is_empty():
		selected_planet=planet_id
	active_planet=selected_planet if is_planet_unlocked(selected_planet) else "mercury"
	if endless_run:active_planet="mercury"
	difficulty=clampi(int(settings.get("difficulty",0)),0,1)
	rhythm.forgiving_input=difficulty==0
	planet_rules=PLANETS.combat(active_planet,difficulty); wave_rows=PLANETS.route(active_planet,difficulty)
	if endless_run:planet_rules=_endless_rules(1)
	background.set_shader_parameter("planet_style",int(planet_rules.planet_style))
	background.set_shader_parameter("planet_color",planet_rules.accent)
	background.set_shader_parameter("sky_tint",planet_rules.sky_tint)
	BACKDROP_ASSETS.apply(background,active_planet,int(settings.background_quality),float(settings.background_exposure))
	background.set_shader_parameter("deep_space",endless_run)
	_show_flight_layers()
	receipt.reset(); pending_triggers.clear(); pending_projectiles.clear(); energy_weapons.clear(); root_budgets.clear(); results_tail=-1.; pending_resume=""
	spawn_telegraphs.clear()
	if is_instance_valid(lab): lab.deactivate()
	if seed_value==0: rng.randomize()
	else: rng.seed=seed_value
	run_seed=rng.seed
	endless_events.reset(run_seed)
	endless_director.clear()
	endless_market.reset(run_seed)
	finale_pending=false
	endless_cleared=false
	expedition.reset(active_planet,run_seed,not free_music_run and not is_preview and not endless_run)
	weapon_beat_state.clear()
	mixer.reset_feedback()
	mixer.rhythm_bank=mixer.RHYTHM_SFX.for_planet(music_track_id())
	active_doctrine=""
	standard_music.manual_weapons=rhythm_required()
	rhythm.music_chart=rhythm_required()
	rhythm.chart_id=music_track_id()
	rhythm.offset_seconds=float(settings.get("rhythm_offset_ms",0.))*.001
	loadout.set_doctrine(active_doctrine)
	loadout.reset(); loadout.attribute_grants["ballistic"]=10.; music_focus_until=-1.; music_duck_db=0.; enemies.clear(); by_id.clear(); spatial.clear(); bullets.clear(); enemy_bullets.clear(); pickups.clear(); warnings.clear()
	var craft=flight_craft(); selected_ship=str(craft.id)
	dash_guard_seconds=TALENTS.value(craft,"dash_guard_seconds")
	dock_repair=TALENTS.value(craft,"dock_repair")
	selected_pilot=str(FLEET.pilot(selected_pilot).id)
	rhythm.configure_pilot(selected_pilot)
	var planet_number=int(PLANETS.planet(active_planet).index)
	loadout.recorded_starter_quality=0 if endless_run or planet_number<3 else (1 if planet_number<6 else 2)
	loadout.set_fleet(craft,FLEET.pilot(selected_pilot))
	var starter_layout=loadout.MERCURY_STARTER_LAYOUT if expedition.enabled and active_planet=="mercury" else loadout.LIVE_STARTER_LAYOUT
	loadout.set_starters(craft.start_modules,starter_layout)
	if rhythm_required():rhythm_voices.warm(loadout)
	refresh_loadout_stats()
	move_speed=float(craft.speed); dash_recharge=float(craft.dash_cooldown)
	fx.particles.clear(); fx.marks.clear(); fire_log.clear(); weapon_damage.clear()
	health=loadout.max_health; invulnerable=1.; dash_left=0; dash_cooldown=0
	pilot_amp_until=-1; pilot_heal_progress=0; pending_splits.clear(); boss_down=false; spawn_log.clear(); total_spawned=0
	flight_trail.clear(); flight_trail_clock=0.
	engine_thrust=0.
	shield_points=0; shield_until=-1; player_guard_until=-1; player_guard_started=-10.; shield_renderer.flash_at=-10.; pending_dash_missiles=0; proc_queue.clear(); shop_offers.clear(); shop_reroll_cost=8
	salvage_charge=0; salvage_ready_at=-1.
	wave=0; kills=0; score=0; dust=0; picked=0; next_enemy=1; actual_steps=0; selected_uid=-1; drop_fraction=0.;mercury_drop_remainder=0.
	kill_combo=0; kill_combo_until=0.
	player=Vector2.ZERO; facing=Vector2.UP; movement_facing=facing; camera.enabled=true; camera.position=player; camera.reset_smoothing()
	mission.reset(self,rhythm_required() and not endless_run)
	if endless_run:_load_endless_track()
	apply_audio()
	if free_music_run:
		state="composer_loading"; composer_pending_battle=true; composer_status="正在准备乐谱试飞……"
		if not composer_player.begin(composer_score,true): _composer_failed(str(composer_player.last_error))
		ui.refresh()
	else:
		state="combat"
		if not (test_mode and simulation_only): music.begin(loadout)
		else: music.timeline=0.; music.loop_count=0; music.last_step=-1
		begin_wave(); ui.refresh()
		tutorial_active=not endless_run and not test_mode and not bool(settings.tutorial_done) and not bool(settings.tutorial_skipped) and active_planet=="mercury"; tutorial_stage=0; tutorial_origin=player; tutorial_retimed=false
func _endless_rules(index: int) -> Dictionary:
	var rules=PLANETS.combat("mercury",difficulty)
	var rank=clampi(index-1,0,36)
	var late=clampi(index-6,0,24)
	rules.accent=Color("aa9aea")
	rules.sky_tint=Color("151729")
	# Ordinary hulls already use the campaign's HP table through wave seven.
	# Keep a single, continuous Endless curve instead of multiplying both.
	rules.hp_scale=(1.+.105*rank+.055*late)*(1.18 if difficulty>0 else 1.)
	rules.damage=(1.+.032*rank+.008*late)*(1.14 if difficulty>0 else 1.)
	rules.enemy_speed=(1.+.012*rank+.003*late)*(1.05 if difficulty>0 else 1.)
	var pressure=clampf((index-1.)/6.,0.,1.)
	var extra=clampi(index-BALANCE.ENDLESS_CLEAR,0,60)
	rules.enemy_speed*=1.+.34*pressure+(.21 if extra>0 else 0.)
	rules.damage*=1.+.19*pressure
	rules.bullet_speed=1.+.19*pressure
	if extra>0:
		rules.hp_scale*=1.44+.085*extra
		rules.damage*=1.36+.035*extra
		rules.bullet_speed=1.39
	if BALANCE.endless_gate(index):
		rules.boss_hp=BALANCE.endless_wave(index).boss_hp*(1.18 if difficulty>0 else 1.)
		rules.bullet_speed+=.14
	rules.drop_scale=1.
	return rules
func begin_wave() -> void:
	pending_triggers.clear(); pending_projectiles.clear(); energy_weapons.clear()
	if rhythm_required():
		if wave==0:rhythm.reset(music.timeline,true)
		else:rhythm.resync_loadout(music.timeline)
		if endless_run:rhythm.stage=2
		rhythm.forecast(loadout,music.timeline,rhythm_song_time(music.timeline))
	spawn_telegraphs.clear()
	wave+=1; wave_start=music.timeline; wave_spawn_start=total_spawned; wave_picked_start=picked; spawned=0;
	if endless_run:
		boss_down=false
		endless_rewards.start_wave(self)
		endless_pursuit.start_wave(self)
		endless_events.begin(self)
	kill_combo=0; kill_combo_until=0.
	planet_rules=_endless_rules(wave) if endless_run else PLANETS.wave_rules(active_planet,wave,difficulty)
	elite_spawned=false; reward_taken=false
	enemy_bullets.clear(); warnings.clear()
	if flagship_wave() and not free_music_run:
		boss_anchor=(player+Vector2(0,-390)).clamp(field().position+Vector2.ONE*340,field().end-Vector2.ONE*340)
		spawn_enemy("boss",boss_anchor); sound("metal",-13,.55)
	notice=str(wave_profile().name) if endless_run else ("棱镜灾变 · " if difficulty>0 else "")+PLANETS.planet(active_planet).name+" / "+str(wave_profile().name)
	notice_until=music.timeline+2.
	if free_music_run: notice="乐谱试飞 · 无敌练习 · 不计航线战绩"; notice_until=INF
	if endless_run:endless_director.begin(self)
	mission.on_wave(self)

func open_composer() -> void:
	# The former weapon-voice composer is retired from the music-first game.
	return

func _restore_standard_music() -> void:
	if is_instance_valid(lab): lab.deactivate()
	pending_resume=""
	composer_holds.clear(); composer_pending_battle=false; composer_player.stop_song()
	standard_music.stop(); standard_music._running=false; music=standard_music; free_music_run=false
	endless_run=false;rhythm.playlist=null
func close_composer() -> void:
	if state not in ["composer","composer_loading"]: return
	audio_transcriber.cancel(); composer_recognition.clear()
	_save_composer_draft(); _restore_standard_music()
	return_title()
func return_to_composer() -> void:
	if not free_music_run: return
	_restore_standard_music(); enemies.clear(); by_id.clear(); spatial.clear(); bullets.clear(); enemy_bullets.clear(); pickups.clear(); warnings.clear()
	fx.particles.clear(); fx.marks.clear(); camera.enabled=false; background_layer.visible=false; post.visible=false; fx.visible=false
	state="composer"; composer_status="试飞已结束，乐谱仍保留。"; ui.refresh()
func composer_changed() -> void:
	composer_preview_name=""
	composer_player.stop_song()
	if composer_pending_battle:
		composer_pending_battle=false; free_music_run=false; music=standard_music; state="composer"
	composer_status="已修改 · 可试听或保存。"
	if not test_mode: composer_autosave.start()
func _save_composer_draft() -> void:
	if test_mode: return
	DirAccess.make_dir_recursive_absolute("user://scores")
	var result=composer_score.save_json("user://scores/draft.beat.json")
	if not result.ok: composer_status="草稿自动保存失败，请使用“保存”另选位置："+str(result.get("error","写入失败"))
func composer_play() -> bool:
	if state!="composer": return false
	composer_preview_name=""
	var validation=composer_score.validate()
	if not validation.ok: composer_status="无法试听："+str(validation.errors[0]); return false
	if composer_score.all_events().is_empty(): composer_status="当前没有可播放的音符，请写入音符或检查声部静音。"; return false
	apply_audio(); composer_pending_battle=false; composer_status="正在准备音频……"
	var ok=composer_player.begin(composer_score,true)
	if not ok: _composer_failed(str(composer_player.last_error))
	return ok
func composer_stop() -> void:
	composer_preview_name=""
	composer_player.stop_song()
	if composer_pending_battle:
		composer_pending_battle=false; free_music_run=false; music=standard_music; state="composer"; ui.refresh()
	composer_status="已停止播放。"
func _composer_started() -> void:
	if composer_pending_battle and state=="composer_loading":
		composer_pending_battle=false; state="combat"; begin_wave(); ui.refresh()
	else: composer_status="正在播放："+(composer_preview_name if not composer_preview_name.is_empty() else composer_score.title)
func _composer_failed(reason: String) -> void:
	composer_status="音频准备失败："+reason
	if composer_pending_battle:
		composer_pending_battle=false; free_music_run=false; music=standard_music; state="composer"; ui.refresh()
func composer_seek(beat: float) -> void:
	if composer_player.has_method("seek_beat"): composer_player.seek_beat(beat)
func composer_audition(weapon: String,pitch: int,velocity: int=100,role: String="auto") -> void:
	if composer_player.has_method("audition"): composer_player.audition(weapon,pitch,velocity,role)
func composer_needs_arrangement() -> bool:
	if composer_score.note_count()<8 or composer_score.tracks.size()>2: return false
	var weapon=str(composer_score.tracks[0].weapon)
	for track in composer_score.tracks:
		if str(track.weapon)!=weapon or str(track.get("role","auto"))!="auto": return false
	return true
func composer_arrange(accompany: bool=false) -> bool:
	composer_stop()
	var candidate=SCORE.new(); candidate.from_dict(composer_score.to_dict())
	var result=candidate.arrange(accompany)
	if not result.ok: composer_status="编配失败："+str(result.error); return false
	if not test_mode:
		DirAccess.make_dir_recursive_absolute("user://scores")
		var backup=composer_score.save_json("user://scores/before-arrange-%d-%d.beat.json"%[Time.get_unix_time_from_system(),Time.get_ticks_usec()])
		if not backup.ok: composer_status="原稿备份失败，未改动乐谱："+str(backup.error); return false
	composer_score.from_dict(candidate.to_dict()); composer_changed(); _save_composer_draft()
	composer_status="已编配为 %d 个声部，原有 %d 个音符保留。"%[result.parts,result.original_notes]
	if result.added_notes>0: composer_status+="另加 %d 个伴奏音符（标为新增伴奏）。"%result.added_notes
	if not test_mode: composer_status+="原稿已备份到 scores。"
	ui.refresh(); return true
func _composer_file_result(result: Dictionary,message: String) -> bool:
	composer_status=message if result.get("ok",false) else "操作失败："+str(result.get("error","文件内容无法读取"))
	if result.get("ok",false) and not result.get("warnings",[]).is_empty(): composer_status+=" · "+"；".join(result.warnings)
	return bool(result.get("ok",false))
func composer_save(path: String) -> bool:
	return _composer_file_result(composer_score.save_json(path),"已保存："+path.get_file())
func composer_load(path: String) -> bool:
	composer_stop()
	var result=composer_score.load_json(path)
	var ok=_composer_file_result(result,"已打开："+path.get_file())
	if ok: _save_composer_draft(); ui.refresh()
	return ok
func composer_import_midi(path: String) -> bool:
	composer_stop()
	var result=composer_score.import_midi(path)
	var ok=_composer_file_result(result,"已导入 MIDI："+path.get_file())
	if ok: _save_composer_draft(); ui.refresh()
	return ok
func composer_recognize_audio(path: String,options: Dictionary={}) -> bool:
	if state!="composer": return false
	composer_stop(); composer_recognition.clear()
	composer_status="正在分析音频，原曲谱保留。"
	return audio_transcriber.begin(path,options,test_mode)
func _composer_recognized(result: Dictionary) -> void:
	if state!="composer": return
	if not result.get("ok",false): composer_status="音频识别失败："+str(result.get("error","未知错误")); return
	var candidate=SCORE.new(); var validated=candidate.from_dict(result.get("score",{}))
	if not validated.ok: composer_status="识谱结果超出编辑器范围："+str(validated.error); return
	composer_recognition=result.duplicate(true); composer_status="音频识别完成，可试听草稿后选择导入。"
	if is_instance_valid(ui.composer): ui.composer.show_recognition_result()
func composer_preview_recognition() -> bool:
	if composer_recognition.is_empty() or audio_transcriber.running: return false
	var candidate=SCORE.new()
	if not candidate.from_dict(composer_recognition.get("score",{})).ok: return false
	composer_stop(); composer_preview_name=candidate.title; apply_audio()
	return composer_player.begin(candidate,true)
func composer_apply_recognition() -> bool:
	if composer_recognition.is_empty(): return false
	composer_stop()
	var result=composer_score.from_dict(composer_recognition.get("score",{}))
	if not result.ok: composer_status="无法导入识谱草稿："+str(result.error); return false
	composer_recognition.clear(); composer_changed(); _save_composer_draft()
	composer_status="音频识谱草稿已导入；请试听并修正误音、节奏和速度。"; ui.refresh(); return true
func composer_export_midi(path: String) -> bool:
	return _composer_file_result(composer_score.export_midi(path),"已导出 MIDI："+path.get_file())
func composer_export_wav(path: String) -> bool:
	composer_stop(); composer_status="正在导出音频……"
	if composer_player.has_method("export_wav_async"):
		var ok=composer_player.export_wav_async(path,composer_score)
		if not ok: _composer_failed(str(composer_player.last_error))
		return ok
	return _composer_file_result(composer_player.export_wav(path,composer_score),"已导出 WAV："+path.get_file())
func _composer_exported(result: Dictionary) -> void:
	_composer_file_result(result,"已导出 WAV："+str(result.get("path","")).get_file())
func composer_battle() -> bool:
	if state!="composer" or composer_player.compiling: return false
	var validation=composer_score.validate()
	if not validation.ok: composer_status="无法试飞："+str(validation.errors[0]); return false
	var counts: Dictionary={}; var notes=composer_score.all_events()
	for note in notes:
		var step=int(note.serial); counts[step]=int(counts.get(step,0))+1
		if counts[step]>16: composer_status="这一拍超过16个音符。请精简后试飞，或继续试听与导出。"; return false
	if notes.is_empty(): composer_status="先写入一些音符，再开始乐谱试飞。"; return false
	start_run(0,selected_planet,true); return state in ["composer_loading","combat"]

func on_composer_note(note: Dictionary,deadline: float) -> void:
	if not free_music_run or state!="combat": return
	var kind=str(note.get("weapon",note.get("kind",note.get("voice","pulse"))))
	var row=C.item(kind)
	if row.is_empty() or str(row.category)!="weapon": return
	var trigger=row.duplicate(true); trigger.kind=kind; trigger.extra=0; trigger.angle=0.; trigger.chord=false; trigger.events={}
	trigger.chain_count=maxi(1,int(row.get("bounces",3)))
	trigger.damage=float(row.damage)*(.25+.75*float(note.get("velocity",100))/127.)
	trigger.count=mini(int(trigger.get("count",1)),3 if str(note.get("role",""))=="snare" else 6)
	if str(note.get("role","")) in ["kick","hat"]: trigger.count=1
	if str(trigger.get("family",""))=="orbit": trigger.life=clampf(float(note.get("duration",1.)),.15,12.)
	trigger.crit_chance=0.; trigger.crit_damage=1.; trigger.uid=int(note.get("note_id",note.get("id",-1)))
	fire_weapon(trigger)
	if str(trigger.get("family",""))=="beam" and float(note.get("duration",0.))>.3:
		composer_holds.append({"trigger":trigger.duplicate(true),"next":deadline+.125,"end":deadline+float(note.duration)})
	fire_log.append({"role":str(note.get("role","auto")),"duration":float(note.get("duration",0.)),"serial":int(note.get("serial",0)),"deadline":deadline,"actual":music.timeline,"kind":kind,"pitch":int(note.get("pitch",60)),"note_id":trigger.uid})
	if fire_log.size()>480: fire_log.pop_front()

func update_composer_holds() -> void:
	if not free_music_run: return
	for i in range(composer_holds.size()-1,-1,-1):
		var held=composer_holds[i]
		if music.timeline>=float(held.end): composer_holds.remove_at(i); continue
		if music.timeline>=float(held.next):
			var tick=held.trigger.duplicate(true); tick.damage*=.18; fire_weapon(tick)
			# No backlog burst after a dropped frame or seek.
			held.next=music.timeline+.125

func select_planet(id: String) -> bool:
	if not is_planet_unlocked(id) or state not in ["solar","title","victory","defeat"]: return false
	selected_planet=id; save_settings(); return true
func open_solar_map() -> void:
	if state not in ["title","hangar","victory","defeat"]: return
	_restore_standard_music()
	music.stop(); music._running=false; camera.enabled=false
	for voice in voices: voice.stop()
	state="solar"; background_layer.visible=false; post.visible=false; fx.visible=false; ui.refresh()
func close_solar_map() -> void:
	if state!="solar": return
	return_title()
func launch_selected_planet() -> bool:
	if state!="solar" or not is_planet_unlocked(selected_planet): return false
	return open_doctrine_selection(selected_planet)

func open_doctrine_selection(planet_id: String) -> bool:
	# Legacy callers (retry/menu) now launch directly, without a doctrine screen.
	if state not in ["solar","title","hangar","victory","defeat"] or planet_id not in PLANETS.IDS or not is_planet_unlocked(planet_id):return false
	start_run(0,planet_id);return true

func choose_doctrine(_id: String) -> bool:
	return false

func confirm_doctrine() -> bool:
	return false

func cancel_doctrine_selection() -> void:
	if state!="doctrine": return
	state=doctrine_return_state; doctrine_choice=""; ui.refresh()
func next_planet() -> String:
	var index=int(PLANETS.planet(active_planet).index)
	return str(PLANETS.rows()[mini(index+1,PLANETS.rows().size()-1)].id)
func open_next_planet() -> void:
	if state!="victory": return
	selected_planet=next_planet(); open_solar_map(); save_settings()

func _show_flight_layers() -> void:
	background_layer.visible=true; post.visible=true; fx.visible=true

func open_music_codex() -> void:
	if state!="title":return
	state="music_codex"
	_sync_screen_music()
	ui.refresh()

func open_hangar() -> void:
	if state!="title":return
	state="hangar"; ui.refresh()
func open_talents() -> void:
	if state not in ["title","hangar"]:return
	talent_return_state=state
	state="talents"
	ui.refresh()
func close_talents() -> void:
	if state!="talents":return
	state=talent_return_state
	ui.refresh()
func close_hangar() -> void:
	if state=="hangar":return_title()
func open_settings() -> void: show_settings()
func can_edit() -> bool: return state=="editor" or (state=="reward" and not finale_pending and not endless_market.opened)
func refresh_loadout_stats() -> void:
	stats_snapshot=loadout.stats(); event_snapshot=loadout.events()
	if float(event_snapshot.get("salvage_guard",0.))<=0.: salvage_charge=0
	health=minf(health,float(stats_snapshot.max_health))
func panel_visible(key: String,mode: String="editor") -> bool:
	return bool(settings.get(("combat_" if mode=="combat" else "")+key,true))
func toggle_panel(key: String) -> void:
	if not key.begins_with("panel_") or not settings.has(key): return
	var setting_key=("combat_" if state=="combat" else "")+key
	settings[setting_key]=not bool(settings[setting_key]); save_settings(); ui.refresh()
func toggle_all_panels() -> void:
	var keys=["panel_attributes","panel_status","panel_buffs","panel_inventory","panel_sequencer"]
	var prefix="combat_" if state=="combat" else ""
	var show=false
	for key in keys:
		if not bool(settings[prefix+key]): show=true; break
	for key in keys: settings[prefix+key]=show
	save_settings(); ui.refresh()
func open_endless_market() -> bool:
	if state!="reward" or not endless_run or not endless_cleared or not reward_taken or finale_pending or endless_market.opened:return false
	if is_instance_valid(lab):lab.deactivate()
	endless_market.opened=true
	ui.refresh()
	return true

func close_endless_market() -> void:
	if state!="reward" or not endless_market.opened:return
	endless_market.opened=false
	ui.refresh()

func resolve_finale(keep_playing: bool) -> bool:
	if state!="reward" or not finale_pending or not endless_run:return false
	finale_pending=false
	if keep_playing:ui.refresh()
	else:
		state="combat"
		finish_run(true)
	return true

func open_editor() -> void:
	if finale_pending or endless_market.opened:return
	if free_music_run: pause_game(); return
	if state not in ["combat","reward"]: return
	if endless_run and state=="reward" and (not endless_rewards.offers.is_empty() or not rewards.is_empty()):return
	editor_return=state
	if state=="combat": editing_changed=false
	state="editor"; selected_uid=-1; music.hold(true); ui.refresh()
	if editor_return!="reward" or not expedition.enabled: standard_music.prepare(loadout)
func open_weapon_codex() -> void:
	if is_instance_valid(weapon_codex_overlay):
		return
	_checkpoint_achievements()
	weapon_codex_return_state=state
	weapon_codex_music_was_held=music.stream_paused or state in ["editor","reward","paused"]
	state="weapon_codex"
	music.hold(true)
	weapon_codex_overlay=WEAPON_CODEX.new()
	weapon_codex_overlay.name="WeaponCodex"
	weapon_codex_overlay.game=self
	weapon_codex_overlay.tree_exited.connect(_weapon_codex_closed)
	ui.root_control.add_child(weapon_codex_overlay)

func _weapon_codex_closed() -> void:
	weapon_codex_overlay=null
	if state=="weapon_codex":
		state=weapon_codex_return_state
		music.hold(weapon_codex_music_was_held)
		ui.refresh()
func close_editor() -> void:
	if state!="editor" or loadout.equipped_weapons()==0: return
	if editor_return=="combat" and (editing_changed or not standard_music.is_current(loadout)):
		if not standard_music.has_prepared(loadout):
			pending_resume="editor"; standard_music.prepare(loadout)
			if is_instance_valid(lab): lab.deactivate()
			return
		music.rebuild(loadout); resync_pending()
	if is_instance_valid(lab): lab.deactivate()
	state=editor_return; music.hold(state!="combat"); selected_uid=-1; ui.refresh()
func move_module(uid: int,at: int) -> void:
	if not can_edit(): return
	var previous=loadout.equipped_head(uid)
	if loadout.move_module(uid,at):
		_stop_recorded_player_uid(uid)
		if at>=0 and (previous<0 or previous%8!=at%8) and str(loadout.find(uid).get("kind","")) in C.weapons().map(func(row):return str(row.id)): tutorial_retimed=true
		editing_changed=true; selected_uid=-1; refresh_loadout_stats(); prepare_loadout(); sound("pickup",-17); ui.refresh()
func select_module(uid: int) -> void:
	if loadout.find(uid).is_empty(): return
	selected_uid=uid
func unequip_module(uid: int) -> bool:
	if not can_edit() or not loadout.unequip_uid(uid): return false
	_stop_recorded_player_uid(uid)
	weapon_beat_state.erase(str(uid))
	editing_changed=true; selected_uid=uid; refresh_loadout_stats(); prepare_loadout(); sound("pickup",-18); ui.refresh(); return true
func buy_offer(index: int) -> bool:
	if finale_pending or endless_market.opened:return false
	if state!="reward" or index<0 or index>=shop_offers.size(): return false
	var transaction=loadout.buy(shop_offers[index],dust)
	if not transaction.ok: return false
	dust-=int(transaction.cost); shop_offers[index].sold=true; selected_uid=int(transaction.uid)
	editing_changed=true; refresh_loadout_stats(); prepare_loadout(); sound("reward",-15); ui.refresh(); return true
func shop_reroll() -> bool:
	if finale_pending or endless_market.opened:return false
	if state!="reward" or dust<shop_reroll_cost: return false
	var locked: Array=[]
	var open_slots: Array=[]
	for i in shop_offers.size():
		var offer=shop_offers[i]
		if bool(offer.get("locked",false)) and not bool(offer.get("sold",false)): locked.append(offer.duplicate(true))
		else:open_slots.append(i)
	if locked.size()==shop_offers.size(): return false
	var excluded: Array=[]
	for offer in locked: excluded.append(str(offer.id))
	var locked_weapons=0
	for offer in locked:
		if str(C.item(str(offer.id)).category)=="weapon": locked_weapons+=1
	var planet_index=int(PLANETS.planet(active_planet).index)
	var tier=expedition_shop_tier if expedition.enabled else wave
	var price=BALANCE.price_scale(planet_index)
	var pool=loadout.make_shop(rng,tier,excluded,maxi(0,3-locked_weapons),maxi(0,3-(locked.size()-locked_weapons)),price,"",planet_index if expedition.enabled else -1,endless_run,open_slots)
	var replacement: Array=[]
	for i in range(6):
		var offer: Dictionary=shop_offers[i] if i<shop_offers.size() else {}
		if bool(offer.get("locked",false)) and not bool(offer.get("sold",false)): replacement.append(offer)
		else:
			var next=-1
			for candidate in range(pool.size()):
				if (str(C.item(str(pool[candidate].id)).category)=="weapon")== (i<3): next=candidate; break
			if next<0: return false
			replacement.append(pool[next]); pool.remove_at(next)
	dust-=shop_reroll_cost
	if endless_run:shop_reroll_cost=mini(48,shop_reroll_cost+6)
	else:shop_reroll_cost+=BALANCE.expedition_reroll(planet_index) if expedition.enabled else BALANCE.reroll_increment(planet_index)
	shop_offers=replacement
	sound("pickup",-15); ui.refresh(); return true

func can_salvage(uid: int) -> bool:
	var chosen=loadout.find(uid)
	if not can_edit() or chosen.is_empty(): return false
	if str(C.item(str(chosen.kind)).get("category",""))!="weapon": return true
	var owned=0
	for item in loadout.modules:
		if str(C.item(str(item.kind)).get("category",""))=="weapon": owned+=1
	return owned>1
func salvage_module(uid: int) -> bool:
	# A player may unequip the final weapon, but cannot sell the only means of
	# recovering from an empty sequence while paused outside a shop.
	if not can_salvage(uid): return false
	var refund=loadout.salvage(uid)
	if refund<=0: return false
	_stop_recorded_player_uid(uid)
	weapon_beat_state.erase(str(uid))
	dust+=refund; selected_uid=-1; editing_changed=true; refresh_loadout_stats(); prepare_loadout(); sound("pickup",-15); ui.refresh(); return true
func merge_module(uid: int) -> bool:
	if not can_edit() or not loadout.merge(uid): return false
	selected_uid=uid; editing_changed=true; refresh_loadout_stats(); prepare_loadout(); sound("reward",-14); ui.refresh(); return true
func continue_wave() -> bool:
	if finale_pending or endless_market.opened:return false
	if state!="reward" or loadout.equipped_weapons()==0: return false
	if endless_run and not endless_rewards.offers.is_empty():return false
	if not expedition.enabled and not reward_taken and not rewards.is_empty(): return false
	if is_instance_valid(lab): lab.deactivate()
	if expedition.enabled:
		refresh_loadout_stats()
		# The expedition's PCM is a silent clock. Only future salvos depend on the loadout.
		if editing_changed: resync_pending()
		rewards.clear()
		editing_changed=false;selected_uid=-1;state="combat";music.hold(false);ui.refresh()
		expedition.timing.mark(music.timeline,expedition_shop_tier,"dock_exit",{"shop_seconds":run_shop_seconds,"wallet":dust})
		return true
	if test_mode and simulation_only:
		refresh_loadout_stats(); editing_changed=false; selected_uid=-1; state="combat"; begin_wave(); return true
	if not standard_music.has_prepared(loadout): pending_resume="wave"; standard_music.prepare(loadout); return true
	refresh_loadout_stats(); music.rebuild(loadout); editing_changed=false
	selected_uid=-1; state="combat"; music.hold(false); begin_wave(); ui.refresh(); return true
func select_slot(at: int) -> void:
	if not can_edit(): open_editor(); return
	if selected_uid>=0: move_module(selected_uid,at)
	elif loadout.slots[at]>=0: selected_uid=loadout.slots[at]; ui.refresh()
func choose_reward(index: int) -> bool:
	if endless_run:return choose_boon(index)
	if state!="reward" or reward_taken or index<0 or index>=rewards.size(): return false
	var reward=rewards[index]
	if not loadout.take(reward): return false
	reward_taken=true
	if expedition.enabled:
		refresh_loadout_stats();prepare_loadout();editing_changed=true
		sound("reward",-7);ui.refresh();return true
	if reward.type=="power": health=minf(loadout.max_health,health+2)
	music.rebuild(loadout); sound("reward",-7)
	state="combat"; music.hold(false); begin_wave(); ui.refresh(); return true

func redraw_endless_boons() -> bool:
	if finale_pending or endless_market.opened:return false
	if not endless_run or state!="reward" or reward_taken or boon_redrawn or rewards.size()!=3 or not endless_rewards.offers.is_empty():return false
	rewards=PROGRESSION.choices(self,rewards)
	boon_redrawn=true
	ui.refresh()
	return true

func choose_boon(index: int) -> bool:
	if finale_pending or endless_market.opened:return false
	if state!="reward" or reward_taken or index<0 or index>=rewards.size(): return false
	if endless_run and not endless_rewards.offers.is_empty():return false
	var boon=rewards[index]
	if str(boon.get("type",""))!="boon":return false
	if endless_run:
		PROGRESSION.grant(self,boon)
		wave_choice=boon.detail
		rewards.clear()
	elif not loadout.take(boon):return false
	reward_taken=true
	refresh_loadout_stats()
	if str(boon.get("key",""))=="max_health": health=minf(float(stats_snapshot.max_health),health+float(boon.get("value",1.)))
	if expedition.enabled:editing_changed=true
	prepare_loadout(); notice="基础强化 · "+str(boon.get("title",boon.get("name",""))); notice_until=music.timeline+2.5
	sound("reward",-7); ui.refresh(); return true

func choose_endless_reward(index: int) -> bool:
	if finale_pending or endless_market.opened:return false
	if index<0 or index>=endless_rewards.offers.size():return false
	var title=ENDLESS_REWARDS.title(endless_rewards.offers[index])
	if not endless_rewards.choose(self,index):return false
	wave_choice=title
	reward_taken=true
	sound("reward",-7)
	ui.refresh()
	return true
func reroll() -> bool:
	return shop_reroll()
func pause_game() -> void:
	if state=="combat": state="paused"; music.hold(true); ui.refresh()
	elif state=="paused": state="combat"; music.hold(false); ui.refresh()
func show_settings() -> void:
	previous_state=state
	if state=="combat": music.hold(true)
	state="settings"; ui.refresh()
func close_settings() -> void:
	binding_capture=""
	save_settings(); state=previous_state
	if music==standard_music and state in ["combat","paused"] and not standard_music.is_current(loadout):
		music.rebuild(loadout); resync_pending()
	music.hold(state in ["paused","reward","editor","weapon_codex"]); ui.refresh()
func return_title() -> void:
	_checkpoint_achievements()
	if expedition.enabled and state in ["combat","paused","reward","editor","weapon_codex"]:
		_record_expedition("abandoned")
	pending_resume=""
	if is_instance_valid(lab): lab.deactivate()
	if state in ["composer","composer_loading"]: _save_composer_draft()
	_restore_standard_music()
	_show_flight_layers()
	energy_weapons.clear()
	music.stop(); music._running=false; camera.enabled=false; state="title"
	for voice in voices: voice.stop()
	enemies.clear(); by_id.clear(); spatial.clear(); pending_splits.clear(); bullets.clear(); enemy_bullets.clear(); warnings.clear(); pickups.clear()
	fx.particles.clear(); fx.marks.clear(); ui.refresh()
func rhythm_required() -> bool:
	return not is_preview and not free_music_run
func rhythm_song_time(now: float) -> float:
	if endless_run:
		if not planet_music.has_stream_playback():return now if test_mode and simulation_only else maxf(rhythm_song_absolute,endless_playlist.absolute(0.))
		if planet_music.stream_paused:return rhythm_song_absolute
		var position=planet_music.get_playback_position()
		var correction=(AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()) if position>0. else 0.
		rhythm_song_absolute=maxf(rhythm_song_absolute,endless_playlist.absolute(position+correction))
		return rhythm_song_absolute
	if not is_instance_valid(planet_music) or not planet_music.has_stream_playback():return now
	if planet_music.stream_paused:return rhythm_song_absolute
	var raw=planet_music.get_playback_position()
	if raw+.5<rhythm_song_raw:rhythm_song_loops+=1
	rhythm_song_raw=raw
	var correction=(AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())*rhythm.song_rate if raw>0. else 0.
	rhythm_song_absolute=maxf(rhythm_song_absolute,rhythm_song_loops*float(PLANET_MUSIC.track(active_planet).duration)+maxf(0.,raw+correction))
	return rhythm_song_absolute
func rhythm_tick(now: float=-1.) -> void:
	if state!="combat" or not rhythm_required():return
	if now<0.:now=music.timeline
	rhythm.forecast(loadout,now,rhythm_song_time(now))
	resolve_rhythm(now)
func resolve_rhythm(now: float) -> void:
	for event in rhythm.advance(now):dispatch_trigger(event)
func _play_rhythm_feedback(event: Dictionary) -> void:
	if state=="combat" and rhythm_required():overdrive.judge(event,rhythm.rewards.perfect_chain)
	if state=="combat" and endless_run:
		endless_rewards.judge(self,event)
		endless_director.judge(self,event)
	if state=="combat" and rhythm_required() and not standard_music.stream_paused and not standard_music._begin_pending:
		mixer.rhythm_feedback(event)
func set_rhythm_offset(value: float) -> void:
	settings.rhythm_offset_ms=clampf(value,-150.,150.);rhythm.offset_seconds=float(settings.rhythm_offset_ms)*.001
	if rhythm_required():resync_pending()
	save_settings()
func overdrive_bonus_percent() -> int:
	return 65 if endless_run and endless_market.owned.has("overdrive") else overdrive.BONUS_PERCENT

func activate_overdrive() -> bool:
	if state!="combat" or not rhythm_required() or standard_music._begin_pending or standard_music.stream_paused:return false
	return overdrive.activate(standard_music.input_time())
func rhythm_press(track: int,source: String="") -> bool:
	if state!="combat" or not rhythm_required() or standard_music._begin_pending or standard_music.stream_paused:return false
	var now=standard_music.input_time()
	rhythm_tick(now)
	var accepted=rhythm.press(track,now,source)
	resolve_rhythm(now)
	return accepted
func rhythm_release(source: String) -> void:
	if not rhythm.down.has(source):return
	var now=standard_music.input_time()
	rhythm.release(int(rhythm.down[source]),now,source,state=="combat")
	if state=="combat":rhythm_tick(now)
func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT and rhythm!=null:
		for source in rhythm.down.keys():rhythm.release(int(rhythm.down[source]),music.timeline,str(source),false)
		rhythm_key_down=[false,false,false]
func _input(event: InputEvent) -> void:
	if not binding_capture.is_empty() and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.physical_keycode!=KEY_ESCAPE:
			if _overdrive_key_conflict(binding_capture,event.physical_keycode):
				ui.update_binding_labels("按键已占用，请换一个键")
				return
			settings.input_bindings[binding_capture]=event.physical_keycode
			apply_input_bindings();save_settings()
		binding_capture=""
		ui.update_binding_labels()
		return
	# Releases are global: dragging outside a key or opening a menu cannot leave a hold stuck.
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:rhythm_release("mouse")
	if event is InputEventScreenTouch and not event.pressed:rhythm_release("touch:%d"%event.index)
	for track in range(RHYTHM.LANES):
		var action=["rhythm_a","rhythm_b","rhythm_c"][track]
		if not InputMap.has_action(action):continue
		var source="key:%d"%track
		if event.is_action_released(action):rhythm_key_down[track]=false;rhythm_release(source)
		if not event.is_action_pressed(action) or state!="combat" or not rhythm_required():continue
		if event is InputEventKey and event.echo:return
		if rhythm_key_down[track]:return
		rhythm_key_down[track]=true;rhythm_press(track,source);get_viewport().set_input_as_handled();return
func _unhandled_input(event: InputEvent) -> void:
	if is_preview: return
	if event is InputEventKey and event.echo: return
	if event.is_action_pressed("fullscreen"):
		settings.fullscreen=DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED); save_settings()
	elif event.is_action_pressed("overdrive") and activate_overdrive():
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and expedition.enabled:
		if state=="combat" and open_expedition_dock(): get_viewport().set_input_as_handled()
		elif state=="reward" and continue_wave(): get_viewport().set_input_as_handled()
	elif event.is_action_pressed("editor"):
		if state=="editor": close_editor()
		elif state in ["combat","reward"]: open_editor()
	elif event.is_action_pressed("pause"):
		if state=="reward" and endless_market.opened:close_endless_market()
		elif state in ["composer","composer_loading"]: close_composer()
		elif state=="solar": close_solar_map()
		elif state=="doctrine": cancel_doctrine_selection()
		elif state=="editor": close_editor()
		elif state=="settings": close_settings()
		elif state=="hangar": close_hangar()
		elif state=="talents": close_talents()
		elif state=="endless_setup": return_title()
		else: pause_game()
	elif event is InputEventKey and event.pressed and event.physical_keycode==KEY_R and state in ["defeat","victory"]:
		if endless_run:start_endless()
		else:open_doctrine_selection(active_planet)

func _physics_process(delta: float) -> void:
	if is_preview or state!="combat": return
	var previous_player=player
	invulnerable=maxf(0,invulnerable-delta); dash_cooldown=maxf(0,dash_cooldown-delta)
	var input=Input.get_vector("left","right","up","down")
	if input.length_squared()>.01: movement_facing=input.normalized()
	if Input.is_action_just_pressed("dash"): dash(input)
	if dash_left>0:
		dash_left-=delta; player+=dash_dir*1450*delta
		fx.burst(player,Color("d5f9ff"),2,30)
	else:
		var boost=mission.STORM.BOOST if expedition.enabled and active_planet=="jupiter" and music.timeline<mission.storm.boost_until else 1.
		var bonus=endless_rewards.flight_bonus() if endless_run else 0.
		player+=input*move_speed*(1.+float(stats_snapshot.get("move_percent",0))+bonus)*boost*delta
		if endless_run:player+=endless_events.drift(player,music.timeline)*delta
	player=player.clamp(field().position+Vector2.ONE*18,field().end-Vector2.ONE*18)
	var movement=clampf(Vector2(player).distance_to(previous_player)/maxf(1.,move_speed*delta),0.,1.)
	engine_thrust=move_toward(engine_thrust,movement,delta*8.)
	flight_trail_clock=maxf(0.,flight_trail_clock-delta)
	if player.distance_squared_to(previous_player)>1. and flight_trail_clock<=0.:
		record_flight_trail(player)
		flight_trail_clock=.022
	camera.position=player
func record_flight_trail(at: Vector2) -> void:
	flight_trail.append({"at":at,"life":.42,"max":.42})
	while flight_trail.size()>26: flight_trail.pop_front()
func dash(direction: Vector2=Vector2.ZERO) -> bool:
	if state!="combat" or dash_cooldown>0: return false
	dash_dir=direction.normalized() if direction.length()>.1 else facing
	dash_left=.17; dash_cooldown=dash_recharge; invulnerable=maxf(invulnerable,dash_guard_seconds)
	shield_points=minf(8.,maxf(shield_points,float(event_snapshot.get("shield_dash",0)))); shield_until=music.timeline+4.
	pending_dash_missiles+=int(event_snapshot.get("missiles_dash",0))
	if endless_run:endless_rewards.dash(self)
	fx.ring(player,Color("b8faff"),60,.22)
	fx.dash_wake(player,dash_dir,FLEET.ship(selected_ship).color)
	if shield_points>0: fx.shield(player,Color("ffc45e"),82.); sound("shield",-19.,.9)
	sound("dash",-12); return true
func run_elapsed_seconds() -> float:
	return run_total_seconds if state in ["victory","defeat"] else music.timeline+run_shop_seconds

func _sample_expedition() -> void:
	if not expedition.enabled:return
	var phase="flagship" if wave==wave_count() else ("objective" if mission.engaged(self) else "transit")
	var sector=mini(mission.done+1,int(mission.spec().goal))
	var timing=expedition.timing
	timing.sample(music.timeline,phase)
	if phase=="objective":timing.note_objective(music.timeline,sector)
	timing.note_score(music.timeline,sector,rhythm.score.window,rhythm.score.previous)

func _record_expedition(outcome: String) -> void:
	if not expedition.enabled or not expedition.timing.outcome.is_empty():return
	_sample_expedition()
	var timing=expedition.timing
	timing.mark(music.timeline,mini(mission.done+1,int(mission.spec().goal)),outcome,{"reason":receipt.death_reason if outcome=="defeat" else ""})
	timing.outcome=outcome
	if test_mode or is_preview or simulation_only:return
	var directory="user://expedition_reports"
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:return
	var file=FileAccess.open("%s/%s.json"%[directory,active_planet],FileAccess.WRITE)
	if file==null:return
	var loadout_items=loadout.modules.map(func(module):return {"id":module.kind,"level":int(module.get("level",1)),"quality":int(module.get("quality",0))})
	file.store_string(JSON.stringify({"version":ProjectSettings.get_setting("application/config/version"),"planet":active_planet,"seed":run_seed,"difficulty":difficulty,"ship":selected_ship,"pilot":selected_pilot,"talents":talent_selection,"loadout":loadout_items,"earned_loot":picked,"damage_received":receipt.received,"timing":timing.summary(run_shop_seconds),"encounter":receipt.requests},"\t"))

func _process(delta: float) -> void:
	var shopping=state=="reward" or (state=="editor" and editor_return=="reward") or (state=="weapon_codex" and (weapon_codex_return_state=="reward" or (weapon_codex_return_state=="editor" and editor_return=="reward")))
	if shopping and not is_preview: run_shop_seconds+=delta
	_sync_screen_music()
	background.set_shader_parameter("title_scene",state=="title")
	background.set_shader_parameter("travel",music.timeline*.15 if state in ["combat","editor","reward","paused"] else float(Time.get_ticks_msec())*.00015)
	background.set_shader_parameter("music_pulse",music.pulse()*float(settings.background_motion) if state=="combat" else 0.)
	var boosted=state=="combat" and overdrive.active(music.timeline)
	overdrive_pulse=overdrive.pulse(rhythm.notes,music.timeline) if boosted and not settings.reduced_fx else 0.
	background.set_shader_parameter("overdrive",(.38+.62*overdrive_pulse)*float(settings.background_motion) if boosted else 0.)
	if results_tail>0. and Time.get_ticks_msec()*.001>results_tail:
		music.volume_db=move_toward(music.volume_db,-55.,delta*24.)
		if music.volume_db<=-54.: music.stop(); music._running=false; results_tail=-1.
	update_tutorial()

	background.set_shader_parameter("world_position",camera.position if camera.enabled else Vector2.ZERO)
	if state=="combat":
		var dt=minf(delta,.06)
		if endless_run and BALANCE.endless_gate(wave) and (boss_down or music.timeline-wave_start>=wave_profile().seconds):
			check_wave()
			return
		_sample_expedition()
		rhythm_tick()
		mission.step(self)
		if state!="combat":return
		for i in range(flight_trail.size()-1,-1,-1):
			flight_trail[i].life-=delta
			if flight_trail[i].life<=0: flight_trail.remove_at(i)
		_passive_repair(float(stats_snapshot.regen)*dt)
		if music.timeline>=shield_until: shield_points=0
		flush_triggers(); update_composer_holds(); update_spawn_telegraphs()
		if endless_run:
			endless_events.step(self,dt)
			if state=="combat":endless_director.step(self)
		if state!="combat":return
		update_enemies(dt)
		if state!="combat": return
		rebuild_spatial(); energy_weapons.step(self,music.timeline); update_bullets(dt); update_enemy_bullets(dt)
		if state!="combat": return
		update_warnings()
		if state!="combat": return
		update_pickups(dt)
		# Kill explosions are queued so large chains never recurse through a
		# partially iterated enemy list. Secondary explosions cannot self-proc.
		var proc_budget=0
		while not proc_queue.is_empty() and proc_budget<128:
			var proc=proc_queue.pop_front(); proc_budget+=1
			fx.ring(proc.at,proc.color,proc.radius,.27)
			for target in enemies:
				if target.hp>0 and target.at.distance_to(proc.at)<float(proc.radius): hurt_enemy(target,float(proc.damage),str(proc.kind),proc.context,false,Color.TRANSPARENT,proc.at)
		for i in range(enemies.size()-1,-1,-1):
			if enemies[i].hp<=0: by_id.erase(enemies[i].uid); enemies.remove_at(i)
		# Resolve births after all damage loops; a splitter cannot mutate a spatial
		# query or the same enemy iteration which killed it.
		if not pending_splits.is_empty():
			var birth_grid=ARRIVAL.birth_grid(enemies)
			for batch_index in range(mini(16,pending_splits.size())):
				var birth: Dictionary=pending_splits.pop_front()
				while int(birth.count)>0 and enemies.size()<MAX_ENEMIES:
					var point=ARRIVAL.birth_position(birth_grid,birth.at,"mote")
					if point==Vector2.INF: break
					var child=spawn_enemy("mote",point,true); child.warned_entry=true
					if not birth.maneuver.is_empty(): child.maneuver=birth.maneuver.duplicate(true)
					ARRIVAL.reserve_birth(birth_grid,child); birth.count=int(birth.count)-1
				if int(birth.count)>0: pending_splits.append(birth)
		check_wave()
		fx.set_process(true)
	else: fx.set_process(state in ["title","victory","defeat"])
	slot_flash=maxf(0,slot_flash-delta); ui.update_hud(); queue_redraw()

func _sync_screen_music() -> void:
	if is_instance_valid(rhythm_voices):rhythm_voices.transport(state)
	var candidate=state
	if state=="settings": candidate=previous_state
	if is_instance_valid(mixer): mixer.set_combat_state("settings" if state=="settings" else candidate)
	if is_instance_valid(menu_music) and menu_music.stream!=null:
		var wants=candidate in ["title","hangar","solar","doctrine","talents","endless_setup"] and not is_preview and not free_music_run
		if wants and not menu_music.has_stream_playback(): menu_music.play()
		elif not wants and menu_music.has_stream_playback(): menu_music.stop()
	for recorded_player in recorded_weapon_players.values():
		if not is_instance_valid(recorded_player) or not recorded_player.playing: continue
		if candidate not in ["combat","reward","paused","editor"]:
			recorded_player.stop()
			recorded_player.stream_paused=false
		else:
			recorded_player.stream_paused=candidate in ["paused","editor"]
	if not is_instance_valid(planet_music): return
	var codex_in_run=candidate=="weapon_codex" and weapon_codex_return_state in ["combat","reward","paused","editor"]
	var planet_wants=(candidate in ["combat","reward","paused","editor"] or codex_in_run) and not is_preview and not free_music_run
	if planet_wants:
		planet_music.pitch_scale=rhythm.song_rate
		if planet_music.stream==null:
			var planet_stream=_load_audio(str(PLANET_MUSIC.track(active_planet).runtime))
			if planet_stream is AudioStreamOggVorbis: planet_stream.loop=true
			planet_music.stream=planet_stream
		# Paused streams report playing=false but retain their playback/position.
		# Restart only when no playback exists; sliders must not rewind the song.
		if endless_run:
			if state=="combat" and not endless_playlist.started and planet_music.stream!=null and standard_music.has_stream_playback() and not standard_music._begin_pending:
				endless_playlist.started=true
				planet_music.play()
		elif planet_music.stream!=null and not planet_music.has_stream_playback() and (not rhythm_required() or (standard_music.has_stream_playback() and not standard_music._begin_pending)): planet_music.play()
		planet_music.stream_paused=(state!="combat" if rhythm_required() else candidate in ["paused","editor"])
	elif planet_music.has_stream_playback():
		planet_music.stop()
		planet_music.stream_paused=false
func on_step(index: int,serial: int,deadline: float) -> void:
	if state!="combat": return
	actual_steps+=1; active_slot=index; slot_flash=.12
	spawn_for_step(serial)
	for enemy in enemies:
		if enemy.hp<=0: continue
		if enemy.kind=="elite" and not enemy.has("mars_role") and not enemy.has("rapid_elite") and posmod(serial+int(enemy.uid)*2,32)==0: enemy_fire(enemy)
		if enemy.kind=="boss" and not endless_run: boss_step(enemy,serial)
	if free_music_run: return
	if posmod(serial,16)==0:
		_passive_repair(float(event_snapshot.get("heal_bar",0)))
	if rhythm_required():rhythm_tick()
	else:
		for trigger in loadout.advance_step(index,serial):
			if str(trigger.family)=="support": continue
			if bool(trigger.get("recorded_audio",false)): _play_recorded_weapon_group(trigger)
			if bool(trigger.get("cadence_light",false)): continue
			if float(trigger.get("offset_seconds",0.))<=0.: dispatch_trigger(trigger)
			else: pending_triggers.append(trigger)

	if pending_dash_missiles>0:
		var full=mini(12,pending_dash_missiles);pending_dash_missiles=0
		var missiles=rhythm.score.projectile_count(-2,0,full,12) if rhythm_required() else full
		if missiles>0:
			var event=C.item("missile").duplicate(true); event.kind="missile"; event.extra=0; event.count=missiles; event.angle=0.; event.chord=false; event.events=event_snapshot; event.uid=-1;event.rhythm_count_scaled=true
			event.damage*=BALANCE.volume_damage(1,full)
			event.crit_chance=stats_snapshot.crit_chance; event.crit_damage=stats_snapshot.crit_damage; fire_weapon(event)

func play_note(_voice_id: String,_pitch: int,_volume: float=-18.) -> void:
	pass

func spawn_for_step(serial: int) -> void:
	if is_preview: return
	if free_music_run:
		if serial%16!=0 or enemies.size()>=120: return
		spawn_wave_group(16,"battalion_grid")
		return
	# Crossing absolute-time buckets avoids drift when a scan cell is not an
	# integer fraction of0.5s (for example a1.5s loop has187.5ms cells).
	if floori(serial*LOADOUT.SEQUENCE_STEP_SECONDS/.5)==floori((serial-1)*LOADOUT.SEQUENCE_STEP_SECONDS/.5): return
	if flagship_wave():
		if not boss_down and floori(serial*LOADOUT.SEQUENCE_STEP_SECONDS/2.)!=floori((serial-1)*LOADOUT.SEQUENCE_STEP_SECONDS/2.):
			spawn_wave_group(9,"battalion_grid",true)
		return
	if expedition.enabled:
		expedition.advance_incursion(self)
		return
	var config=wave_profile(); var elapsed=music.timeline-wave_start
	receipt.count("spawn_checks")
	var batch=int(config.batch) if endless_run else ARRIVAL.batch_size(wave,int(config.budget),str(config.formation))
	var dispatch_seconds=maxf(1.,float(config.seconds)-ARRIVAL.WARNING_SECONDS-(2.8 if endless_run and wave>=3 else (.8 if endless_run else .5)))
	var desired=mini(int(config.budget),batch+int(maxf(0.,elapsed)/dispatch_seconds*(int(config.budget)-batch)))
	var reserved=0
	for plan in spawn_telegraphs:
		if bool(plan.get("wave_budget",false)): reserved+=int(plan.count)
	var amount=mini(batch,desired-spawned-reserved)
	if endless_run and config.elite and not elite_spawned and elapsed>float(config.seconds)*.40 and enemies.size()+reserved<MAX_ENEMIES:
		elite_spawned=not spawn_enemy("elite").is_empty()
	if amount<batch and desired<int(config.budget): return
	if amount>0: spawn_wave_group(amount,str(config.formation))
	if not endless_run and config.elite and not elite_spawned and elapsed>float(config.seconds)*.40 and enemies.size()<MAX_ENEMIES:
		elite_spawned=not spawn_enemy("elite").is_empty()

func spawn_wave_group(amount: int,style: String,boss_support: bool=false,landing: float=-1.,beacon_crest: bool=false,opening_gap: float=0.) -> void:
	var reserved=0
	for plan in spawn_telegraphs: reserved+=int(plan.count)
	amount=mini(amount,MAX_ENEMIES-enemies.size()-reserved)
	if amount<=0: return
	# One model per arrival. The grid is a birth arrangement, never an AI group.
	var kind="mote"
	if endless_run:
		var group=floori(float(spawned+reserved)/wave_profile().batch)
		style=endless_director.formation(self,group,style)
		kind=PROGRESSION.arrival_kind(wave,group,run_seed)
	elif boss_support:kind="dart" if rng.randf()<.25 else "mote"
	elif wave>1:kind=PLANETS.kind(active_planet,wave-1,rng.randi_range(0,19),difficulty)
	var plan=endless_pursuit.choose(self,amount,kind,style) if endless_run else ARRIVAL.choose(self,amount,kind,style,beacon_crest,opening_gap)
	if plan.is_empty(): return
	plan.kind=kind; plan.count=amount; plan.born=music.timeline
	plan.deadline=maxf(landing,music.timeline+ARRIVAL.WARNING_SECONDS)
	if landing>=0.:
		plan.beacon_beat=true
		plan.beacon_crest=beacon_crest
	plan.wave=wave; plan.wave_budget=not free_music_run and not boss_support
	spawn_telegraphs.append(plan)

func update_spawn_telegraphs() -> void:
	if state!="combat": return
	for i in range(spawn_telegraphs.size()-1,-1,-1):
		var plan: Dictionary=spawn_telegraphs[i]
		if int(plan.wave)!=wave: spawn_telegraphs.remove_at(i); continue
		if music.timeline<float(plan.deadline): continue
		if not endless_run:
			var deployment=SWARM.MANEUVER.deployment_space(plan.center,plan.points,player,str(plan.get("shape","battalion_grid")))
			if not deployment.is_empty(): plan.deployment=deployment
		if not ARRIVAL.is_clear(self,plan):
			# A live pursuer may enter a warning during its lead-in. Re-warn a
			# clear location or wait; never materialize a matrix on occupied hulls.
			spawn_telegraphs.remove_at(i)
			var replacement=endless_pursuit.choose(self,int(plan.count),str(plan.kind),str(plan.shape)) if endless_run else ARRIVAL.choose(self,int(plan.count),str(plan.kind),str(plan.get("shape","battalion_grid")),bool(plan.get("beacon_crest",false)),float(plan.get("opening_gap",0.)))
			if replacement.is_empty(): continue
			for key in replacement: plan[key]=replacement[key]
			plan.born=music.timeline; plan.deadline=music.timeline+ARRIVAL.WARNING_SECONDS
			if bool(plan.get("beacon_beat",false)):
				plan.deadline=expedition.next_beacon_warning(music.timeline,rhythm_song_time(music.timeline),rhythm.song_rate)
			spawn_telegraphs.append(plan); continue
		var members: Array=[]
		for point in plan.points:
			var enemy=spawn_enemy(str(plan.kind),point,bool(plan.wave_budget))
			if enemy.is_empty(): break
			enemy.warned_entry=true; enemy.spawn_grid={"center":plan.center,"columns":plan.columns,"rows":plan.rows,"kind":plan.kind,"style":str(plan.get("shape","battalion_grid"))}
			enemy.individual_speed_scale=.9+float(posmod(int(enemy.uid)*37,17))*.0125
			enemy.angle=(Vector2(enemy.at)-Vector2(plan.center)).angle() if str(plan.get("shape",""))=="radial_bloom" else (player-Vector2(enemy.at)).angle()
			members.append(enemy)
			if bool(plan.wave_budget): spawned+=1
		if endless_run:endless_director.deploy(self,members,plan.shape)
		else:SWARM.MANEUVER.assign_batch(members,plan.center,player,visible_world(),music.timeline,str(plan.get("shape","battalion_grid")),plan.deployment)
		spawn_telegraphs.remove_at(i)
		if not members.is_empty() and bool(plan.get("beacon_crest",false)):
			expedition.beacon_crest_at=music.timeline
			fx.ring(mission.beacon,Color("f8cd86"),245.,.45)
			sound("spawn",-15.)
		else:sound("spawn",-21.)

func spawn_origin(outward: Vector2) -> Vector2:
	var rect=visible_world(); var half=rect.size*.5
	var edge=1./maxf(absf(outward.x)/half.x,absf(outward.y)/half.y)
	return rect.get_center()+outward*(edge+105.)
func safe_spawn_position(point: Vector2,outward: Vector2) -> Vector2:
	var safe=visible_world().grow(90.)
	var bounds=field().grow(-45.)
	var candidate=point.clamp(bounds.position,bounds.end)
	if not safe.has_point(candidate): return candidate
	# At the world edge, clipping a formation would spawn it on the player.
	# Rotate the approach instead and retain the outside-screen safety margin.
	for i in range(12):
		candidate=spawn_origin(outward.rotated(float(i+1)*TAU/12.)).clamp(bounds.position,bounds.end)
		if not safe.has_point(candidate): return candidate
	return bounds.position if bounds.position.distance_squared_to(player)>bounds.end.distance_squared_to(player) else bounds.end
func spawn_enemy(kind: String,position: Vector2=Vector2.INF,regular_reinforcement: bool=false) -> Dictionary:
	if enemies.size()>=MAX_ENEMIES: receipt.count("spawn_deferred"); return {}
	if position==Vector2.INF:
		var outward=movement_facing.rotated(rng.randf_range(-1.,1.)) if rng.randf()<.72 else Vector2.from_angle(rng.randf()*TAU)
		position=safe_spawn_position(spawn_origin(outward),outward)
	var hp=BALANCE.base_hp(kind,wave)
	if endless_run:hp=BALANCE.base_hp(kind,mini(wave,24) if kind=="elite" else 1)
	hp=float(planet_rules.boss_hp) if kind=="boss" else hp*float(planet_rules.hp_scale)
	if regular_reinforcement and expedition.enabled and wave<wave_count():
		var rank=BALANCE.reinforcement_rank(int(planet_rules.planet_style),mini(mission.done,expedition.route.points.size()-1))
		hp*=1.+.08*rank
	if kind=="boss" and expedition.enabled and active_planet=="mercury":hp*=BALANCE.MERCURY_FLAGSHIP_HP_SCALE
	var enemy={"uid":next_enemy,"kind":kind,"at":position,"hp":hp,"max_hp":hp,"radius":{"mote":11.,"armor":18.,"shooter":15.,"dart":9.,"splitter":17.,"sentinel":19.,"lance":20.,"mirror":18.,"elite":42.,"boss":82.}[kind],"speed":{"mote":142.,"armor":85.,"shooter":100.,"dart":238.,"splitter":124.,"sentinel":85.,"lance":76.,"mirror":126.,"elite":96.,"boss":0.}[kind],"flash":0.,"phase":1,"angle":0.,"born":music.timeline}
	if kind=="boss":
		enemy.radius=float(PLANETS.planet(active_planet).boss_radius); enemy.machine_style=int(PLANETS.planet(active_planet).index)
		enemy.entry_until=music.timeline+2.4; enemy.machine_name=PLANETS.planet(active_planet).bossname
	enemy.speed=float(enemy.speed)*float(planet_rules.enemy_speed); enemy.damage=float(planet_rules.damage)
	if kind=="elite":ENDLESS_ELITE.install(self,enemy)
	if kind not in ["elite","boss"]: enemy.radius=ARRIVAL.hull_radius(kind)
	if kind not in ["elite","boss"]: enemy.armed_after=music.timeline+1.
	if kind=="lance": enemy.damage*=1.18
	elif kind=="mirror": enemy.damage*=1.10
	next_enemy+=1; enemies.append(enemy); by_id[enemy.uid]=enemy
	total_spawned+=1
	if kind=="boss":
		if endless_run:endless_director.install(self,enemy)
		else:BOSS_SCORE.install(self,enemy)
	spawn_log.append({"wave":wave,"kind":kind,"at":position,"time":music.timeline})
	if spawn_log.size()>1500: spawn_log.pop_front()
	if kind in ["elite","boss"]: fx.ring(position,Color("e68cad"),85,.5)
	return enemy
func update_enemies(delta: float) -> void:
	if endless_run:endless_pursuit.track(self)
	SWARM.plan_individuals(enemies,music.timeline,player)
	for enemy in enemies:
		if enemy.hp<=0: continue
		var previous_at: Vector2=enemy.at
		enemy.flash=maxf(0,enemy.flash-delta)
		var to_player: Vector2=player-enemy.at
		enemy.angle=to_player.angle()
		if enemy.has("boss_owner"):
			var owner: Dictionary=by_id.get(int(enemy.boss_owner),{})
			if owner.is_empty() or owner.hp<=0: enemy.hp=0.; continue
			enemy.at=owner.at+Vector2.from_angle(float(enemy.node_angle)+music.timeline*.12)*(float(owner.radius)+48.)
		elif enemy.kind=="boss" and endless_run:
			endless_director.flagship(self,enemy,delta)
		elif enemy.kind=="boss":
			var age=maxf(0.,music.timeline-float(enemy.born))
			var approach=pow(1.-clampf(age/2.4,0.,1.),2.)
			if expedition.enabled and active_planet=="jupiter":approach=0.
			if enemy.has("ram_start") and music.timeline>=float(enemy.ram_start)-1. and music.timeline<float(enemy.ram_start):
				enemy.at=enemy.ram_from
			elif music.timeline>=float(enemy.get("ram_start",INF)) and music.timeline<float(enemy.get("ram_end",-1.)):
				enemy.at=enemy.ram_from.lerp(enemy.ram_to,clampf((music.timeline-float(enemy.ram_start))/maxf(.001,float(enemy.ram_end)-float(enemy.ram_start)),0.,1.))
			elif music.timeline>=float(enemy.get("ram_end",INF)) and music.timeline<float(enemy.get("ram_end",-10.))+2.:
				enemy.at=enemy.ram_to.lerp(boss_anchor,smoothstep(float(enemy.ram_end),float(enemy.ram_end)+2.,music.timeline))
			else: enemy.at=(boss_anchor+Vector2(sin(age*.21)*130,-approach*260)).clamp(field().position+Vector2.ONE*220,field().end-Vector2.ONE*220)
			var next_phase=2 if enemy.hp<enemy.max_hp*.5 else 1
			if next_phase!=enemy.phase:
				fx.burst(enemy.at,planet_rules.accent,56,480); fx.ring(enemy.at,planet_rules.accent,float(enemy.radius)*1.6,.7)
				sound("metal",-12,.66); notice=PLANETS.planet(active_planet).bossname+" · 核心暴露"; notice_until=music.timeline+2.
			enemy.phase=next_phase
		elif enemy.has("mars_role"):
			MISSION.MARS.update_fighter(self,enemy,music.timeline,delta)
		elif enemy.has("rapid_elite"):
			ENDLESS_ELITE.update(self,enemy,delta)
		elif SWARM.is_ordinary(enemy):
			SWARM.update(enemy,music.timeline,player)
			if endless_run and enemy.has("ranged_at"):endless_director.aim(self,enemy)
		elif not FORMATION.update(enemy,music.timeline,delta,player):
			enemy.at+=to_player.normalized()*float(enemy.speed)*delta
		mission.enemy_contact(self,enemy,previous_at)
		if enemy.hp<=0.:continue
		if float(enemy.damage)>0. and Geometry2D.get_closest_point_to_segment(player,previous_at,enemy.at).distance_to(player)<float(enemy.radius)+13 and music.timeline>=float(enemy.get("armed_after",0.)):
			last_damage_reason="火星精英碰撞" if enemy.has("mars_role") else str(enemy.kind)+"接触"
			hurt_player(float(enemy.damage))
		enemy.trail_delta=enemy.at-previous_at
func enemy_fire(enemy: Dictionary) -> void:
	if SWARM.is_ordinary(enemy): return
	if enemy.at.distance_to(player)>1500: return
	var direction=(player-enemy.at).normalized()
	var count=5 if enemy.kind=="sentinel" else (3 if enemy.kind in ["elite","mirror"] else 1)
	count+=floori(float(PLANETS.planet(active_planet).index)/3.)
	if difficulty>0 and enemy.kind in ["lance","mirror","sentinel","elite"]: count+=1
	for i in range(count):
		var axis=direction.rotated((i-(count-1)*.5)*.22)
		if enemy.kind=="boss": boss_shot(enemy,axis,230.)
		else: enemy_shot(enemy.at,axis,390 if enemy.kind=="lance" else (205 if enemy.kind=="shooter" else 230))
func enemy_shot(at: Vector2,direction: Vector2,speed: float,boss_attack: bool=false,source: String="") -> void:
	if enemy_bullets.size()<MAX_ENEMY_BULLETS: enemy_bullets.append({"at":at,"v":direction*speed*float(planet_rules.bullet_speed),"life":BOSS_SCORE.SHOT_LIFE if boss_attack else 9.,"radius":BOSS_SCORE.SHOT_RADIUS if boss_attack else 7.,"damage":float(planet_rules.damage),"boss_attack":boss_attack,"source":source,"age":0.})
func boss_shot(enemy: Dictionary,direction: Vector2,speed: float) -> void:
	# Fire at the armor's perimeter so giant hulls cannot hide bullets for a
	# full second after their musical onset.
	enemy_shot(enemy.at+direction*(float(enemy.radius)+10.),direction,speed,true)
func boss_step(enemy: Dictionary,serial: int) -> void:
	BOSS_SCORE.step(self,enemy,serial)

func rebuild_spatial() -> void:
	spatial.clear()
	for enemy in enemies:
		if enemy.hp<=0: continue
		# Occupied AABBs include projectile radius. Swept bullets only query cells
		# which their actual segment crosses, rather than nine large neighbour cells.
		var radius=float(enemy.radius)+MAX_PROJECTILE_RADIUS
		var low=Vector2i(floor((enemy.at.x-radius)/GRID),floor((enemy.at.y-radius)/GRID))
		var high=Vector2i(floor((enemy.at.x+radius)/GRID),floor((enemy.at.y+radius)/GRID))
		for x in range(low.x,high.x+1):
			for y in range(low.y,high.y+1):
				var cell=Vector2i(x,y)
				if not spatial.has(cell): spatial[cell]=[]
				spatial[cell].append(enemy)
func nearest(at: Vector2,exclude: Array=[]) -> Dictionary:
	var selected: Dictionary={}; var distance=INF
	for enemy in enemies:
		if enemy.hp<=0 or exclude.has(enemy.uid): continue
		var d=at.distance_squared_to(enemy.at)
		if d<distance: distance=d; selected=enemy
	return selected

func full_salvo_count(trigger: Dictionary) -> int:
	var count=int(trigger.get("count",1))
	return clampi(count,1,C.GROWTH.count_limit(C.item(str(trigger.kind))))
func _weapon_target(trigger: Dictionary,fallback: Dictionary) -> Dictionary:
	# Exposed cores are an explicit auto-aim priority, not an accuracy penalty.
	if int(settings.aim_mode)==0:
		var reach_hint=EMISSION.weapon_reach(float(trigger.get("speed",700)),float(trigger.get("life",2)))
		var family=str(trigger.get("family",trigger.get("kind","pulse")))
		for boss in enemies:
			if boss.kind!="boss" or boss.hp<=0. or player.distance_to(boss.at)>=reach_hint+float(boss.radius): continue
			if music.timeline<float(boss.get("core_until",-1.)) or family in ["pulse","scatter","beam","missile","chain","rail","boomerang","flame","drone"]: return boss
	return fallback

func _weapon_direction(target: Dictionary,mounted: bool) -> Vector2:
	if int(settings.aim_mode)==1: return movement_facing
	if int(settings.aim_mode)==2: return Vector2.UP
	var direction=(target.at-player).normalized() if not target.is_empty() else facing
	if mounted: direction=facing
	return direction if direction.length_squared()>=.1 else Vector2.UP

func fire_weapon(trigger: Dictionary) -> void:
	var trigger_family=str(trigger.get("family",trigger.get("kind","pulse")))
	var pattern=str(C.item(str(trigger.kind)).get("emission",""))
	var prism_cross=pattern==EMISSION.PRISM_CROSS
	var mounted=EMISSION.mounted(pattern)
	var target=_weapon_target(trigger,nearest(player))
	var direction=_weapon_direction(target,mounted)
	if not prism_cross: facing=direction
	direction=direction.rotated(float(trigger.get("angle",0)))
	var motion: Dictionary=trigger.get("trajectory",{})
	var track=clampi(int(trigger.get("track",floori(float(trigger.get("source_slot",trigger.get("slot",8)))/8.))),0,loadout.track_count()-1)
	var origin=player+direction.orthogonal()*(LOADOUT.TRACK_OFFSETS[track]+float(motion.get("offset_side",0.)))+direction*float(motion.get("offset_forward",0.))
	var color=C.color(str(trigger.kind)); var damage=float(trigger.damage)
	var count=int(trigger.count) if bool(trigger.get("rhythm_count_scaled",false)) else full_salvo_count(trigger)
	var kind=str(trigger.kind); var family=trigger_family
	if prism_cross: origin=EMISSION.prism_origin(player,motion)
	count=clampi(count,1,C.GROWTH.count_limit(C.item(kind)))
	var context=trigger.duplicate(true)
	context.root_uid=int(context.get("root_uid",context.get("uid",-1)))
	context.root_event=str(context.get("root_event",str(Time.get_ticks_usec())))
	if not root_budgets.has(context.root_event): root_budgets[context.root_event]=128
	while root_budgets.size()>2048: root_budgets.erase(root_budgets.keys()[0])
	receipt.shot(context,count)
	request_music_space(.24)
	context.critical=rng.randf()<float(trigger.get("crit_chance",.05))
	if context.critical: damage*=float(trigger.get("crit_damage",1.5))
	var speed=float(trigger.get("speed",700)); var lifetime=float(trigger.get("life",2))
	var spread=float(trigger.get("spread",.1)); var pierce=int(trigger.get("pierce",0))
	var reach=EMISSION.weapon_reach(speed,lifetime)
	if family=="beam" and kind not in VISUALS.MOVING_IDS: rebuild_spatial()
	var wave=kind in WAVES.IDS
	if not wave:fx.volley(origin,direction,color,family,count)
	if wave:
		var ring_size=40. if kind=="tide_wave" else (52. if kind=="silk_wave" else 76.)
		fx.ring(origin,Color(color,.68),ring_size,.27)
	elif prism_cross:
		fx.ring(origin,Color("f0f6ff"),22.,.16)
		for arm in range(4):
			fx.muzzle(origin,EMISSION.prism_axis(arm,4,0.,float(trigger.get("angle",0.))),EMISSION.PRISM_COLORS[arm],.75)
	elif mounted:
		for axis in [Vector2(-direction.y,direction.x),Vector2(direction.y,-direction.x)] if pattern==EMISSION.BROADSIDE else ([direction] if pattern in EMISSION.FORWARD_PATTERNS else [-direction]):
			fx.muzzle(origin+axis*32.,axis,color,.8)
	else:
		fx.muzzle(origin+direction*25,direction,color,1.25 if family in ["rail","beam","missile"] else 1.)
	_play_weapon_reference(trigger,family)
	if ENERGY_WEAPONS.handles(kind) or family=="chain" or (kind=="beam" and int(trigger.get("refractions",0))>0):
		rebuild_spatial(); energy_weapons.fire(self,trigger,context,origin,direction,reach,damage,count,color)
	elif family=="chain":
		var roots=enemies.filter(func(e): return e.hp>0. and player.distance_to(e.at)<reach)
		roots.sort_custom(func(a,b): return player.distance_squared_to(a.at)<player.distance_squared_to(b.at))
		for branch in range(count):
			var start=EMISSION.beam_origin(origin,direction,branch,count); var hit: Array=[]
			for bounce in range(int(trigger.get("chain_count",3))):
				var enemy=roots[branch%roots.size()] if bounce==0 and not roots.is_empty() else nearest(start,hit)
				if enemy.is_empty() or start.distance_to(enemy.at)>(reach if bounce==0 else reach*.55): break
				var optical=EMISSION.optical_profile(branch+bounce*17,int(context.get("uid",0)),int(context.get("serial",0)),EMISSION.beam_width(count))
				fx.beam(start,enemy.at,EMISSION.volley_color(color,branch,int(trigger.get("quality",0))),optical.width,true,optical.duration,optical); hit.append(enemy.uid); hurt_enemy(enemy,damage,kind,context,true,Color.TRANSPARENT,start)
				if float(trigger.get("explosion",0))>0: explosion(enemy.at,float(trigger.explosion),damage*.5,color,kind,context,enemy.uid)
				start=enemy.at
	elif family=="beam" and kind not in VISUALS.MOVING_IDS:
		for i in range(count):
			var axis=direction.rotated((float(i)/maxf(1,count-1)-.5)*spread if count>1 else 0.)
			var optical=EMISSION.optical_profile(i,int(context.get("uid",0)),int(context.get("serial",0)),EMISSION.beam_width(count))
			axis=axis.rotated(float(optical.axis_jitter))
			var start=EMISSION.beam_origin(origin,direction,i,count)
			var tint=EMISSION.volley_color(color,i,int(trigger.get("quality",0)))
			var width=float(optical.width)
			var end=start+axis*reach; fx.beam(start,end,tint,width,false,optical.duration,optical,kind=="beam")
			# Sort contacts so a finite penetration budget stops at the proper
			# target, not whichever dictionary happened to be inserted first.
			var contacts=_ray_contacts(start,end,width*.5)
			for j in range(mini(contacts.size(),pierce+1)):
				var enemy=contacts[j]; hurt_enemy(enemy,damage,kind,context,true,Color.TRANSPARENT,start)
				if float(trigger.get("explosion",0))>0: explosion(enemy.at,float(trigger.explosion),damage*.5,color,kind,context,enemy.uid)
	else:
		for i in range(count):
			var angle=(float(i)/maxf(1,count-1)-.5)*spread if count>1 else 0.
			if family in ["nova","orbit"]: angle=i*TAU/count
			var radial=family in ["nova","orbit"] or kind=="weave_cross"
			var axis=direction.rotated(angle) if radial else EMISSION.projectile_axis(direction,i,count,spread)
			var muzzle=origin+axis*(50 if family=="orbit" else 24) if radial else EMISSION.projectile_origin(origin,direction,i,count,family)
			var mount: Dictionary={}
			if prism_cross:
				mount=EMISSION.prism_shot(i,count,spread,float(trigger.get("angle",0.)))
				axis=mount.axis; muzzle=origin+Vector2(mount.offset)
			elif mounted:
				mount=EMISSION.forward_shot(pattern,direction,i,count,spread,music.timeline) if pattern in EMISSION.FORWARD_PATTERNS else EMISSION.mounted_shot(pattern,direction,i,count,spread,int(trigger.get("serial",0)))
				axis=mount.axis; muzzle=origin+Vector2(mount.offset)
			var bullet=shot(muzzle,axis,speed,damage,color,kind,lifetime,pierce)
			if bullet.is_empty(): break
			bullet.acceleration=axis*float(motion.get("accel_forward",0.))+axis.orthogonal()*float(motion.get("accel_side",0.))
			bullet.turn_at=float(motion.get("turn_after",0.)); bullet.turn_deg=float(motion.get("turn_deg",0.)); bullet.turned=false
			bullet.family=family; bullet.context=context; bullet.total_life=lifetime; bullet.age=0.
			bullet.target=int(target.get("uid",-1)); bullet.explosion=float(trigger.get("explosion",0))
			bullet.homing=float(trigger.get("homing",0)); bullet.bounces=int(trigger.get("bounces",0))
			bullet.original_speed=speed; bullet.orbit_angle=axis.angle(); bullet.radius=10. if family in ["boomerang","orbit","drone"] else (13. if family=="mine" else (8. if family=="flame" else 5.))
			bullet.volley_count=count
			if kind in VISUALS.MOVING_IDS: bullet.range_limit=reach
			VISUALS.setup(bullet,kind,i,count,player,music.timeline)
			if not radial: bullet.launch_delay=EMISSION.projectile_delay(i,count)
			if mounted or prism_cross:
				bullet.launch_delay=mount.delay
				if mount.has("tint"): bullet.color=mount.tint
				if mount.has("rear_axis"):
					bullet.stern_axis=mount.rear_axis; bullet.stern_launch_axis=axis
					bullet.stern_speed_scale=mount.speed_scale
					if mount.has("guide_phase"):
						bullet.plume_phase=mount.guide_phase; bullet.guide_amplitude=mount.guide_amplitude; bullet.guide_frequency=mount.guide_frequency
					var rear_axis=Vector2(mount.rear_axis); var rear_side=rear_axis.orthogonal()
					bullet.v=rear_axis*Vector2(bullet.v).dot(rear_axis)*float(mount.speed_scale)+rear_side*Vector2(bullet.v).dot(rear_side)
			VISUALS.individualize(bullet,i,music.timeline,int(trigger.get("uid",0)),int(trigger.get("serial",0)))
			SALVOS.apply(bullet,kind,i,count,direction,origin,music.timeline)
			if wave:WAVES.setup(bullet,i,count,direction,origin,music.timeline)
			if kind in VISUALS.MOVING_IDS and family!="orbit": PROJECTILE_FIELDS.setup(bullet,motion,i,count,player,music.timeline,track)
			# Anchor each physical salvo on the music cue; remaining particles
			# retain independent delays, mass, speed, forces and curved trajectories.
			if i==0: bullet.launch_delay=0.
			if wave:bullet.wave_heading=Vector2(bullet.v).angle()
			bullet.muzzle_offset=Vector2(bullet.at)-player
	if bool(trigger.get("chord",false)) and not target.is_empty():
		var strength=float(trigger.get("chord_power",.22))
		explosion(target.at,105.,damage*strength,color,kind,context)

func _ray_contacts(start: Vector2,finish: Vector2,half_width: float) -> Array:
	var contacts: Array=[]; var checked: Dictionary={}
	# Spatial AABBs already include hull radius plus13units; every current beam
	# half-width is within that margin. Traverse only cells crossed by the ray.
	for cell in EMISSION.ray_cells(start,finish,GRID):
		for enemy in spatial.get(cell,[]):
			if checked.has(enemy.uid): continue
			checked[enemy.uid]=true
			if enemy.hp>0. and Geometry2D.get_closest_point_to_segment(enemy.at,start,finish).distance_to(enemy.at)<float(enemy.radius)+half_width: contacts.append(enemy)
	contacts.sort_custom(func(a,b): return start.distance_squared_to(a.at)<start.distance_squared_to(b.at))
	return contacts

func _play_weapon_reference(trigger: Dictionary,_family: String) -> void:
	# Electronic voices are already mixed once per UID/scan into the native
	# score. An extra reference shot here doubles audio and bypasses muting.
	if bool(trigger.get("recorded_audio",false)) and C.is_weapon_audio_ready(str(trigger.get("kind",""))):
		_play_recorded_weapon_group(trigger)

func _create_recorded_weapon_player(uid: int) -> AudioStreamPlayer:
	var key=str(uid)
	if recorded_weapon_players.has(key) and is_instance_valid(recorded_weapon_players[key]):
		return recorded_weapon_players[key]
	var player=AudioStreamPlayer.new()
	player.name="RecordedWeaponGroup_%d"%uid
	player.bus=AUDIO.WEAPONS; player.volume_db=-10.
	player.max_polyphony=1
	add_child(player)
	recorded_weapon_players[key]=player
	recorded_weapon_player=player
	return player

func _play_recorded_weapon_group(_trigger: Dictionary) -> void:
	pass

func _stop_recorded_player_uid(uid: int) -> void:
	var key=str(uid)
	if not recorded_weapon_players.has(key): return
	var player=recorded_weapon_players[key]
	if is_instance_valid(player):
		player.stop()
		player.stream_paused=false
	recorded_weapon_players.erase(key)

func explosion(at: Vector2,radius: float,damage: float,color: Color,kind: String,context: Dictionary={},exclude_uid: int=-1) -> void:
	fx.blast(at,color,radius); sound("explosion",-20)
	for other in enemies:
		if other.hp>0 and int(other.uid)!=exclude_uid and other.at.distance_to(at)<radius: hurt_enemy(other,damage,kind,context,true,Color.TRANSPARENT,at)
func shot(at: Vector2,direction: Vector2,speed: float,damage: float,color: Color,kind: String,life: float,pierce: int) -> Dictionary:
	receipt.count("projectile_requested")
	var bullet={"at":at,"v":direction*speed,"original_speed":speed,"damage":damage,"color":color,"kind":kind,"life":life,"total_life":life,"age":0.,"pierce":pierce,"hit":{},"radius":5.,"target":-1,"explosion":0.,"range_tracked":kind in VISUALS.MOVING_IDS,"travelled":0.,"range_limit":EMISSION.weapon_reach(speed,life),"retiring":false,"fade_age":0.}
	if kind in VISUALS.MOVING_IDS:
		bullet.trail_points=[at]; bullet.trail_clock=0.
	if bullets.size()<MAX_BULLETS: bullets.append(bullet); receipt.count("projectile_spawned")
	else: pending_projectiles.append(bullet); receipt.count("projectile_deferred")
	return bullet

func _wave_hits(bullet: Dictionary,before: PackedVector2Array,source: Vector2) -> bool:
	var after: PackedVector2Array=bullet.wave_front
	var bounds=WAVES.sweep_bounds(before,after)
	var low=Vector2i(floori(bounds.position.x/GRID),floori(bounds.position.y/GRID))
	var high=Vector2i(floori(bounds.end.x/GRID),floori(bounds.end.y/GRID))
	var seen: Dictionary={}
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			for enemy in spatial.get(Vector2i(x,y),[]):
				var uid=int(enemy.uid)
				if enemy.hp<=0. or seen.has(uid) or bullet.hit.has(uid):continue
				seen[uid]=true
				if WAVES.swept_hit(enemy.at,float(enemy.radius)+float(bullet.radius),before,after) and _projectile_contact(bullet,enemy,source): return true
	return false

func _projectile_contact(bullet: Dictionary,enemy: Dictionary,previous: Vector2) -> bool:
	split_projectile(bullet,enemy)
	bullet.hit[enemy.uid]=true
	hurt_enemy(enemy,bullet.damage,bullet.kind,bullet.get("context",{}),true,bullet.color,previous)
	if bullet.explosion>0:
		explosion(bullet.at,bullet.explosion,bullet.damage*.7,bullet.color,bullet.kind,bullet.get("context",{}),enemy.uid)
	if int(bullet.get("bounces",0))>0:
		var next=nearest(bullet.at,bullet.hit.keys())
		if not next.is_empty():
			bullet.v=(next.at-bullet.at).normalized()*maxf(200.,bullet.v.length()); bullet.bounces-=1; bullet.pierce=maxi(1,int(bullet.pierce))
			if bullet.has("flight_axis"): bullet.flight_axis=Vector2(bullet.v).normalized(); bullet.flight_lateral=0.
	if bullet.pierce<=0:return true
	bullet.pierce-=1
	return false

func update_bullets(frame_delta: float) -> void:
	var bounds=visible_world().grow(500)
	while not pending_projectiles.is_empty() and bullets.size()<MAX_BULLETS:
		bullets.append(pending_projectiles.pop_front()); receipt.count("projectile_spawned")
	for i in range(bullets.size()-1,-1,-1):
		var delta=frame_delta
		var bullet=bullets[i]
		if float(bullet.get("launch_delay",0.))>0.:
			var waited=float(bullet.launch_delay)
			bullet.launch_delay=maxf(0.,waited-delta)
			if bullet.has("muzzle_offset") and str(bullet.kind)!="crown_orbit": bullet.at=player+Vector2(bullet.muzzle_offset)
			if str(bullet.kind)=="orbit_shear": bullet.orbit_center=player
			if bullet.has("kaleido_center") and bullet.has("muzzle_offset"): bullet.kaleido_center=player
			if bullet.has("trail_points"): bullet.trail_points=[Vector2(bullet.at)]
			if waited>=delta: continue
			delta-=waited
		var wave=bullet.has("wave_heading")
		var wave_before=PackedVector2Array()
		if wave:wave_before=bullet.wave_front if bullet.has("wave_front") else WAVES.front(bullet,bullet.at)
		var standard=bool(bullet.get("range_tracked",false))
		if standard and bool(bullet.get("retiring",false)):
			bullet.fade_age+=delta; bullet.life=VISUALS.RANGE_FADE_SECONDS-float(bullet.fade_age)
			if bullet.life<=0.: bullets.remove_at(i); continue
			bullet.age+=delta; VISUALS.travel_offset(bullet,delta)
			var fade_from: Vector2=bullet.at
			bullet.v*=exp(-delta*VISUALS.RANGE_FADE_DRAG); bullet.at+=bullet.v*delta
			if wave:WAVES.record(bullet,wave_before,delta,VISUALS.life_scale(bullet))
			else:VISUALS.record_path(bullet,fade_from,delta)
			# This is visual retirement past the weapon's actual range, with no
			# extra damage, homing acquisition, splits, or explosion procs.
			continue
		bullet.life=maxf(.01,float(bullet.life)-delta) if standard else float(bullet.life)-delta
		if not standard and (bullet.life<=0 or not bounds.has_point(bullet.at)): bullets.remove_at(i); continue
		bullet.age=float(bullet.get("age",0))+delta
		bullet.v+=bullet.get("acceleration",Vector2.ZERO)*delta
		var travel_offset=VISUALS.travel_offset(bullet,delta)
		if not bool(bullet.get("turned",true)) and float(bullet.get("turn_at",0.))>0. and bullet.age>=float(bullet.turn_at):
			bullet.v=bullet.v.rotated(deg_to_rad(float(bullet.turn_deg))); bullet.turned=true
		var family=str(bullet.get("family",bullet.kind))
		if family=="orbit":
			var at: Vector2
			if str(bullet.kind) in VISUALS.ORBIT_IDS: at=VISUALS.orbit_target(bullet,player,delta)
			else:
				var orbit_speed=float(bullet.get("original_speed",245))
				bullet.orbit_angle+=delta*orbit_speed*.012
				at=player+Vector2.from_angle(float(bullet.orbit_angle))*(70.+orbit_speed*.2)
			bullet.v=(at-bullet.at)/maxf(.001,delta)
		elif family=="boomerang":
			if bullet.has("return_at"):
				travel_offset+=SALVOS.steer_return(bullet,player,delta)
			elif bullet.age>float(bullet.get("total_life",2))*.48:
				bullet.v=bullet.v.lerp((player-bullet.at).normalized()*float(bullet.get("original_speed",640))*1.4,minf(1.,delta*7.))
		elif family=="mine": bullet.v*=exp(-delta*2.8)
		if float(bullet.get("homing",0))>0 and not bullet.has("wind_burst_start") and float(bullet.age)>=float(bullet.get("homing_after",0.)):
			var target: Dictionary=by_id.get(int(bullet.target),{})
			if target.is_empty() or target.hp<=0: target=nearest(bullet.at); bullet.target=target.get("uid",-1)
			if not target.is_empty(): bullet.v=(bullet.v.normalized().lerp((target.at-bullet.at).normalized(),minf(1,delta*float(bullet.homing)))).normalized()*maxf(.01,bullet.v.length())
		var previous: Vector2=bullet.at; var proposed: Vector2=previous+bullet.v*delta+travel_offset
		var range_ended=false
		if bool(bullet.get("returning",false)) and not bullet.has("wind_burst_start"):
			var catch_point=Geometry2D.get_closest_point_to_segment(player,previous,proposed)
			if catch_point.distance_squared_to(player)<=34.*34.:
				proposed=catch_point
				range_ended=true
		if standard:
			if family=="orbit":
				range_ended=float(bullet.age)>=float(bullet.total_life)
			else:
				var distance=previous.distance_to(proposed)
				var remaining=maxf(0.,float(bullet.range_limit)-float(bullet.travelled))
				if distance>=remaining and distance>.00001:
					proposed=previous.lerp(proposed,remaining/distance); range_ended=true
				bullet.travelled+=minf(distance,remaining)
				if float(bullet.age)>minf(30.,float(bullet.total_life)*4.): range_ended=true
		bullet.at=proposed
		if wave:
			WAVES.record(bullet,wave_before,delta)
			if _wave_hits(bullet,wave_before,previous):bullets.remove_at(i)
			elif range_ended:
				bullet.retiring=true; bullet.fade_age=0.; bullet.life=VISUALS.RANGE_FADE_SECONDS
			continue
		if standard:VISUALS.record_path(bullet,previous,delta)
		var low=Vector2i(floor(minf(previous.x,bullet.at.x)/GRID),floor(minf(previous.y,bullet.at.y)/GRID))
		var high=Vector2i(floor(maxf(previous.x,bullet.at.x)/GRID),floor(maxf(previous.y,bullet.at.y)/GRID))
		var dead=false
		for x in range(low.x,high.x+1):
			for y in range(low.y,high.y+1):
				if dead: break
				for enemy in spatial.get(Vector2i(x,y),[]):
					if enemy.hp<=0 or bullet.hit.has(enemy.uid): continue
					if Geometry2D.get_closest_point_to_segment(enemy.at,previous,bullet.at).distance_to(enemy.at)>float(enemy.radius)+float(bullet.radius): continue
					if _projectile_contact(bullet,enemy,previous): dead=true; break
		if dead: bullets.remove_at(i)
		elif range_ended:
			bullet.retiring=true; bullet.fade_age=0.; bullet.life=VISUALS.RANGE_FADE_SECONDS
func hurt_enemy(enemy: Dictionary,damage: float,kind: String,context: Dictionary={},allow_procs: bool=true,visual_color: Color=Color.TRANSPARENT,_source_point: Vector2=Vector2.INF) -> void:
	if damage<=0 or enemy.hp<=0 or state!="combat": return
	if endless_run and enemy.kind=="boss" and music.timeline-wave_start>=wave_profile().seconds:return
	if endless_run and enemy.kind=="elite" and allow_procs and bool(context.get("endless_elite_bonus",false)):damage*=1.12
	if MISSION.MARS.exposed(enemy,music.timeline):
		damage*=1.25
		enemy.patrol_exposed_damage=float(enemy.get("patrol_exposed_damage",0.))+minf(float(enemy.hp),damage)
		receipt.count("mars_exposed_hits")
	if enemy.kind=="boss" and not bool(context.get("structural",false)) and enemy.has("core_until") and music.timeline<float(enemy.core_until): damage*=1.5
	var actual=minf(enemy.hp,damage); enemy.hp-=damage; enemy.flash=.09
	receipt.hit(kind,context,actual,damage,enemy.hp<=0.)
	var motion: Dictionary=context.get("trajectory",{})
	if float(motion.get("conduct",0.))>0.:
		if str(context.get("family",""))=="chain" and music.timeline<float(enemy.get("conduct_until",-1.)) and allow_procs:
			var discharge=context.duplicate(true); discharge.depth=int(discharge.get("depth",0))+1
			proc_queue.append({"at":enemy.at,"radius":140.,"damage":damage*float(motion.conduct),"color":Color("9ccfff"),"kind":kind,"context":discharge})
		enemy.conduct_until=music.timeline+3.

	if visible_world().has_point(enemy.at):
		fx.number(enemy.at,actual,Color("e1ebff"))
		# Rate-limit repeated sustained damage on one target, purely visually.
		if music.timeline>=float(enemy.get("impact_after",-1.)):
			fx.impact(enemy.at,visual_color if visual_color.a>0. else C.color(kind),damage>=40. or bool(context.get("critical",false)))
			enemy.impact_after=music.timeline+.055
	weapon_damage[kind]=float(weapon_damage.get(kind,0))+actual
	if enemy.hp>0: sound("metal",-28); return
	kills+=1; score+=100 if enemy.kind=="boss" else (12 if enemy.kind=="elite" else 1)
	mission.enemy_defeated(self,enemy)
	if endless_run and enemy.has("bounty"):endless_events.on_kill(self,enemy)
	kill_combo=(kill_combo+1 if music.timeline<=kill_combo_until else 1)
	kill_combo_until=music.timeline+.55
	if FORMATION.break_rank(enemy,music.timeline):
		receipt.count("formation_command_breaks")
		fx.ring(enemy.at,Color("ffb56f"),92.,.38)
	var effects: Dictionary=context.get("events",event_snapshot)
	_passive_repair(float(effects.get("heal_kill",0)))
	var color=C.color(kind) if not C.item(kind).is_empty() else Color("ffcf88")
	if allow_procs and float(effects.get("explode_kill",0))>0 and proc_queue.size()<128:
		var value=float(effects.explode_kill)
		proc_queue.append({"at":enemy.at,"radius":minf(220.,80.+value*3.),"damage":value,"color":color,"kind":kind,"context":context})
	fx.death(enemy.at,color,str(enemy.kind),(enemy.at-player).normalized(),kill_combo)
	if enemy.kind in ["boss","elite"]: fx.blast(enemy.at,color,210. if enemy.kind=="boss" else 95.)
	mixer.death(str(enemy.kind),kill_combo)
	request_music_space(.32)
	if enemy.has("boss_owner"):
		var owner: Dictionary=by_id.get(int(enemy.boss_owner),{})
		if not owner.is_empty() and owner.hp>0.:
			var structural=context.duplicate(true); structural.structural=true; structural.depth=1
			hurt_enemy(owner,float(owner.max_hp)*.08,kind,structural,false)
	if enemy.kind=="boss":
		boss_down=true
		if endless_run:
			enemy_bullets.clear()
			warnings.clear()
			endless_director.clear()
	if enemy.kind=="splitter": pending_splits.append({"at":enemy.at,"count":3,"maneuver":enemy.get("maneuver",{}).duplicate(true)})
	# Preserve the small early-planet bonuses:1.08x yields an occasional extra
	# star rather than rounding every normal enemy back down to1 forever.
	var loot_scale=BALANCE.expedition_loot(mission.done,mission.is_beacon_defense()) if expedition.enabled else BALANCE.LOOT_MULTIPLIER
	if endless_run:loot_scale=1.5-.025*clampi(wave-3,0,14)
	drop_fraction+=(12 if enemy.kind=="boss" else (5 if enemy.kind=="elite" else 1))*float(planet_rules.drop_scale)*loot_scale
	# Binary float sums such as100*1.18 may land just below118. The tiny
	# tolerance prevents losing a whole earned star at an integer boundary.
	var amount=maxi(1,floori(drop_fraction+.00000001)); drop_fraction=maxf(0.,drop_fraction-float(amount))
	var item={"at":enemy.at,"amount":amount,"heal":rng.randf()<minf(.3,.055+float(stats_snapshot.get("luck",0))*.001),"life":75. if mission.is_beacon_defense() else 36.}
	if endless_run:
		if item.heal and music.timeline>=endless_director.next_heal_drop:
			endless_director.next_heal_drop=music.timeline+(8. if wave>20 else 5.)
		else:item.heal=false
	if expedition.enabled and active_planet=="mercury":
		mercury_drop_remainder+=amount*BALANCE.MERCURY_KILL_LOOT_BONUS
		var bonus=floori(mercury_drop_remainder+.00000001)
		mercury_drop_remainder=maxf(0.,mercury_drop_remainder-bonus)
		item.heal_units=amount
		item.amount+=bonus
	if pickups.size()<300: pickups.append(item)
	else:
		# Bounded visuals, preserved earned currency. The pile nearest the kill
		# receives the new quantity rather than silently deleting a drop.
		var closest=0; var distance=INF
		for i in range(pickups.size()):
			var d=pickups[i].at.distance_squared_to(enemy.at)
			if d<distance: closest=i; distance=d
		if item.has("heal_units"):
			pickups[closest].heal_units=int(pickups[closest].get("heal_units",pickups[closest].amount))+amount
			pickups[closest].amount+=item.amount; pickups[closest].heal=pickups[closest].heal or item.heal; pickups[closest].life=item.life
func update_enemy_bullets(delta: float) -> void:
	var bounds=visible_world().grow(350)
	var boss_bounds=visible_world().grow(BOSS_SCORE.SHOT_CULL_MARGIN)
	for i in range(enemy_bullets.size()-1,-1,-1):
		var bullet=enemy_bullets[i]; var previous: Vector2=bullet.at
		bullet.at+=bullet.v*delta; bullet.life-=delta; bullet.age=float(bullet.get("age",0.))+delta
		var boss_round=bool(bullet.get("boss_attack",false))
		var source=str(bullet.get("source",""))
		if bullet.life<=0 or not (boss_bounds if boss_round else bounds).has_point(bullet.at): enemy_bullets.remove_at(i); continue
		var swept=boss_round or not source.is_empty()
		var distance=Geometry2D.get_closest_point_to_segment(player,previous,bullet.at).distance_to(player) if swept else bullet.at.distance_to(player)
		if distance<(13.+float(bullet.radius) if swept else 19.):
			enemy_bullets.remove_at(i); last_damage_reason="敌舰弹幕" if source.is_empty() else source; hurt_player(float(bullet.get("damage",1.)))
			if state!="combat": return
func update_warnings() -> void:
	for i in range(warnings.size()-1,-1,-1):
		var warning=warnings[i]
		if music.timeline<float(warning.target): continue
		warnings.remove_at(i)
		var width=float(warning.get("width",24.))
		fx.beam(warning.at,warning.to,Color("ff7c9c"),width,false,.26)
		fx.muzzle(warning.at,(Vector2(warning.to)-Vector2(warning.at)).normalized(),Color("ffc19a"),1.8)
		if Geometry2D.get_closest_point_to_segment(player,warning.at,warning.to).distance_to(player)<float(warning.get("width",24.))*.5+13.: last_damage_reason="机械巨物射线"; hurt_player(float(warning.get("damage",2.)))
		if state!="combat": return
func update_pickups(delta: float) -> void:
	var reach=175.*float(stats_snapshot.get("magnet",1.))
	if endless_run:reach*=endless_rewards.pickup_multiplier()
	for i in range(pickups.size()-1,-1,-1):
		var item=pickups[i]; item.life-=delta
		if item.life<=0: pickups.remove_at(i); continue
		var distance=item.at.distance_to(player)
		if distance<reach: item.at=item.at.move_toward(player,(280+distance*3)*delta)
		if distance<24:
			collect_pickup(item); pickups.remove_at(i)
func collect_pickup(item: Dictionary,with_sound: bool=true) -> void:
	var amount=int(item.get("amount",1)); dust+=amount
	picked+=amount
	if endless_run:endless_rewards.collect(self,amount,with_sound)
	if not endless_run or with_sound:
		if item.get("heal",false):health=minf(health+1,loadout.max_health)
		_passive_repair(float(event_snapshot.get("heal_pickup",0))*int(item.get("heal_units",amount)))
	if with_sound: sound("pickup",-15,1.+(picked%3)*.025)
	if state=="combat" and (with_sound or not endless_run) and amount>0 and float(event_snapshot.get("salvage_guard",0.))>0.:
		charge_salvage_guard(amount)
func charge_salvage_guard(amount: int) -> void:
	const COST=8
	salvage_charge=mini(COST,salvage_charge+amount)
	var now: float=music.timeline
	if salvage_charge<COST or now<salvage_ready_at: return
	salvage_charge=0
	salvage_ready_at=now+8.
	if now>=shield_until: shield_points=0.
	shield_points=maxf(shield_points,1.)
	shield_until=maxf(shield_until,now+3.)
	shield_renderer.impact(now)
	fx.shield(player,Color("95edbb"),96.)
	sound("shield",-16)
func _grant_player_guard(duration: float) -> void:
	var was_active=music.timeline<player_guard_until
	player_guard_until=maxf(player_guard_until,music.timeline+maxf(.1,duration))
	if was_active: return
	player_guard_started=music.timeline; shield_renderer.impact(music.timeline)
	fx.shield(player,Color("73e9ff"),112.)
	sound("shield",-8.,1.)
	request_music_space(.32)
func _passive_repair(amount: float) -> void:
	if amount<=0. or (endless_run and music.timeline<endless_director.repair_after):return
	health=minf(float(stats_snapshot.max_health),health+amount)

func hurt_player(amount: float) -> void:
	if free_music_run: return
	if state!="combat" or invulnerable>0 or dash_left>0 or music.timeline<player_guard_until or (endless_run and boss_down): return
	if shield_points>0 and music.timeline<shield_until:
		shield_points=maxf(0,shield_points-1); invulnerable=.25
		shield_renderer.impact(music.timeline)
		fx.shield(player,Color("ffc45e"),96.); sound("shield",-8); request_music_space(.32); return
	var received=float(amount)/(1.+.12*float(stats_snapshot.get("armor",0)))
	if endless_run:
		if endless_rewards.block(self):
			_grant_player_guard(.3)
			return
		received=endless_rewards.damage_taken(received)
		# A fresh hull hit briefly interrupts passive recovery. Dodging restores
		# the full build; actual medkits and performance rewards remain immediate.
		if received>0.:endless_director.repair_after=music.timeline+1.2
	receipt.received+=received; receipt.death_reason=last_damage_reason
	health=maxf(0,health-received); invulnerable=.8
	var guard=BALANCE.endless_guard(wave) if endless_run else 3.
	invulnerable=minf(invulnerable,guard)
	if health>0: _grant_player_guard(guard)
	fx.burst(player,Color("ff779d"),16,220)
	if health<=0: sound("hit",-6); finish_run(false)
func featured_shop_item() -> String:
	var tier=expedition_shop_tier if expedition.enabled else wave
	var unowned=func(id):return not loadout.modules.any(func(module):return str(module.kind)==id)
	if loadout.doctrine_id in ["","ballistic"] and tier in [3,4] and unowned.call("westwind"): return "westwind"
	if expedition.enabled and tier in [1,2]:
		var eligible: Array=C.EXPEDITION_NEW_ITEMS.filter(func(id):return unowned.call(id) and int(C.item(id).rarity)==tier)
		if not eligible.is_empty():return str(eligible[rng.randi_range(0,eligible.size()-1)])
	return ""

func close_expedition_sector(completed: int) -> void:
	_checkpoint_achievements()
	wave_supply=BALANCE.expedition_supply(int(PLANETS.planet(active_planet).index),completed)
	dust+=wave_supply
	expedition.docks[-1].supply=wave_supply
	receipt.end_wave(wave,music.timeline-wave_start,picked-wave_picked_start,total_spawned-wave_spawn_start,0,wave_supply)
	wave=mini(wave_count()-1,1+floori(float(completed)*(wave_count()-2)/float(mission.spec().goal)))
	wave_start=music.timeline;wave_spawn_start=total_spawned;wave_picked_start=picked;spawned=0;elite_spawned=false
	planet_rules=PLANETS.wave_rules(active_planet,wave,difficulty)
	rhythm.set_stage(completed)
	planet_music.pitch_scale=rhythm.song_rate
	for plan in spawn_telegraphs:plan.wave=wave
	notice="区域完成 · 补给 +%d · 曲速 ×%.2f"%[wave_supply,rhythm.song_rate];notice_until=music.timeline+2.

func open_expedition_dock() -> bool:
	if state!="combat" or not expedition.enabled:return false
	var index=expedition.dock_at(player)
	if index<0:return false
	var depot=expedition.docks[index]
	depot.used=true
	health=minf(float(loadout.max_health),health+dock_repair)
	var planet_index=int(PLANETS.planet(active_planet).index)
	wave_supply=int(depot.supply)
	expedition_shop_tier=int(depot.sector)
	expedition.timing.mark(music.timeline,expedition_shop_tier,"dock_enter",{"shop_seconds":run_shop_seconds,"wallet":dust})
	shop_offers=loadout.make_shop(rng,expedition_shop_tier,[],3,3,1.,featured_shop_item(),planet_index)
	shop_reroll_cost=BALANCE.expedition_reroll(planet_index);selected_uid=-1;editing_changed=false
	rewards=loadout.wave_boon_choices(rng,true);reward_taken=false
	state="reward";music.hold(true);sound("reward",-9);ui.refresh()
	return true

func check_wave() -> void:
	if free_music_run or is_preview: return
	if state!="combat": return
	if flagship_wave():
		if boss_down and (not mission.enabled or mission.complete()): finish_run(true)
		return
	if expedition.enabled:
		if expedition.boss_site==Vector2.INF or player.distance_to(expedition.boss_site)>EXPEDITION.BOSS_APPROACH:return
		var target: Vector2=expedition.boss_site
		if player.distance_to(target)<440.:
			target=(player+Vector2(0,-440.)).clamp(field().position+Vector2.ONE*340.,field().end-Vector2.ONE*340.)
		if enemies.size()>=MAX_ENEMIES:return
		wave=wave_count();wave_start=music.timeline;wave_spawn_start=total_spawned;wave_picked_start=picked
		planet_rules=PLANETS.wave_rules(active_planet,wave,difficulty)
		for plan in spawn_telegraphs:plan.wave=wave
		boss_anchor=target
		expedition.timing.sample(music.timeline,"flagship")
		expedition.timing.mark(music.timeline,mission.done,"flagship_enter")
		spawn_enemy("boss",boss_anchor);sound("metal",-13,.55)
		notice=str(PLANETS.planet(active_planet).bossname);notice_until=music.timeline+2.
		return
	var config=wave_profile()
	if endless_run and config.gate:
		if not boss_down:
			if music.timeline-wave_start>=float(config.seconds):
				receipt.death_reason="旗舰未在 %d 秒内击破"%int(config.seconds)
				finish_run(false)
			return
	elif music.timeline-wave_start<float(config.seconds):return
	if endless_run:
		endless_director.clear()
		if music.timeline>=endless_events.ends:endless_events.expire(self)
		endless_events.clear()
	spawn_telegraphs.clear()
	mission.wave_cleared(self)
	# Ordinary waves are survival passages. Remaining enemies withdraw without
	# fake kills or loot, rather than making a large arena a tedious cleanup hunt.
	for enemy in enemies:
		if enemy.hp>0: fx.ring(enemy.at,Color("7585ac"),55,.22)
	var retreat_count=enemies.filter(func(ship):return ship.hp>0.).size()
	enemies.clear(); by_id.clear(); spatial.clear()
	# Collect earned drops on transition so the shop never strands rewards.
	for item in pickups: collect_pickup(item,false)
	wave_supply=PROGRESSION.supply(wave) if endless_run else BALANCE.clear_supply(wave,int(PLANETS.planet(active_planet).index))
	dust+=wave_supply
	if endless_run:health=minf(float(loadout.max_health),health+dock_repair)
	receipt.end_wave(wave,music.timeline-wave_start,picked-wave_picked_start,total_spawned-wave_spawn_start,retreat_count,wave_supply)
	_checkpoint_achievements()
	pending_splits.clear()
	pickups.clear(); enemy_bullets.clear(); bullets.clear(); warnings.clear(); pending_triggers.clear(); pending_projectiles.clear(); energy_weapons.clear()
	if not (test_mode and simulation_only): standard_music.prepare(loadout)
	var price=BALANCE.price_scale(int(PLANETS.planet(active_planet).index))
	shop_offers=loadout.make_shop(rng,wave,[],3,3,price,featured_shop_item(),-1,endless_run)
	shop_reroll_cost=PROGRESSION.reroll(wave) if endless_run else BALANCE.reroll_cost(int(PLANETS.planet(active_planet).index))
	editing_changed=false;selected_uid=-1;reward_taken=false
	if endless_run:
		PROGRESSION.expire(loadout)
		refresh_loadout_stats()
		if wave==BALANCE.ENDLESS_CLEAR and not endless_cleared:
			endless_cleared=true
			finale_pending=true
			endless_clears+=1
			_record_endless_result()
		if endless_cleared:endless_market.refresh(self,true)
		boon_redrawn=false
		wave_choice=""
		var tracks={}
		for at in loadout.heads():
			if C.item(loadout.find(loadout.slots[at]).kind).category=="weapon":tracks[at/8]=true
		endless_rewards.offer_wave(wave,rng,tracks.size())
		rewards=PROGRESSION.choices(self) if endless_rewards.offers.is_empty() else []
	else:rewards=loadout.wave_boon_choices(rng)
	state="reward"; music.hold(true); sound("reward",-9); ui.refresh()
func _record_endless_result() -> void:
	endless_record.wave=maxi(int(endless_record.wave),wave)
	endless_record.score=maxi(int(endless_record.score),score)
	endless_record.seconds=maxf(float(endless_record.seconds),music.timeline)
	achievements.observe(self)
	save_settings()

func finish_run(won: bool) -> void:
	if state!="combat" or is_preview: return
	if free_music_run: return_to_composer(); return
	# A key released over the results must not turn an unfinished hold into a miss.
	if endless_run:
		endless_events.clear()
		endless_director.clear()
	rhythm.down.clear()
	if won:
		for item in pickups: collect_pickup(item,false)
		pickups.clear()
	# Wave 20 was already banked before the pilot chose to end the run.
	if not (endless_run and won and endless_cleared):
		receipt.end_wave(wave,music.timeline-wave_start,picked-wave_picked_start,total_spawned-wave_spawn_start,0)
	pending_triggers.clear(); pending_projectiles.clear(); energy_weapons.clear(); results_tail=Time.get_ticks_msec()*.001+1.
	run_total_seconds=music.timeline+run_shop_seconds
	_record_expedition("victory" if won else "defeat")
	if endless_run:
		state="victory" if won else "defeat"
		enemy_bullets.clear();warnings.clear();music.hold(false)
		_record_endless_result()
		ui.refresh()
		return
	state="victory" if won else "defeat"; best=maxi(best,score)
	var record=planet_record(active_planet); record.attempts+=1
	record.best_score=maxi(int(record.best_score),score); record.last_result="clear" if won else "failed"
	if difficulty>0:
		record.hard_attempts+=1
		record.hard_best_score=maxi(int(record.hard_best_score),score)
	if won:
		record.clears+=1
		if float(record.best_time)<=0 or music.timeline<float(record.best_time): record.best_time=music.timeline
		if difficulty>0:
			record.hard_clears+=1
			if float(record.hard_best_time)<=0 or music.timeline<float(record.hard_best_time): record.hard_best_time=music.timeline
	planet_records[active_planet]=record
	achievements.observe(self)
	enemy_bullets.clear(); warnings.clear(); music.hold(false); save_settings(); ui.refresh()
	if won: enemies.clear(); by_id.clear(); spatial.clear(); pending_splits.clear()
	if won: fx.burst(player,Color("bafaff"),70,500); sound("reward",-4)

static func polygon(at: Vector2,radius: float,sides: int,angle: float=0.) -> PackedVector2Array:
	var points=PackedVector2Array()
	for i in range(sides): points.append(at+Vector2.from_angle(angle+i*TAU/sides)*radius)
	return points
func _draw() -> void:
	if state in ["title","music_codex"] or not background_layer.visible:
		fleet_batch.visible=false; weapon_renderer.visible=false; shield_renderer.visible=false; energy_renderer.visible=false; return
	var visible_rect=visible_world().grow(140.)
	energy_renderer.visible=true; energy_renderer.update_packets(energy_weapons.visuals,music.timeline,visible_rect)
	var pulse=music.pulse()
	var batch=not enemies.is_empty()
	fleet_batch.visible=batch
	if batch: fleet_batch.update_fleet(enemies,visible_rect)
	draw_rect(field(),Color(.10,.29,.49,.40),false,5.)
	mission.draw_world(self)
	expedition.draw_world(self)
	if endless_run and state=="combat":
		preload("res://scripts/endless_event_view.gd").draw_world(self)
		endless_director.draw(self)
	for plan in spawn_telegraphs: ARRIVAL.draw_warning(self,plan,music.timeline,visible_world())
	if is_preview and preview_show_ranges: draw_preview_ranges()
	for item in pickups:
		var color=Color("80efb1") if item.heal else Color("f4d88b")
		if not visible_rect.has_point(item.at):continue
		if item.heal:
			draw_circle(item.at,13.,Color(color,.14))
			draw_circle(item.at,10.,Color("102839"))
			draw_arc(item.at,9.,0.,TAU,16,color,1.6,true)
			for axis in [Vector2.RIGHT,Vector2.DOWN]:draw_line(item.at-axis*5.,item.at+axis*5.,color,3.,true)
		else:
			draw_colored_polygon(polygon(item.at,6.,4,0.),Color("cf8959"))
			draw_colored_polygon(polygon(item.at+Vector2.UP,3.8,4,0.),Color("fff2b4"))
	for warning in warnings:
		var remaining=maxf(0,float(warning.target)-music.timeline)
		var progress=clampf(1.-remaining/maxf(.001,float(warning.target)-float(warning.get("born",music.timeline))),0.,1.)
		var color=Color(1.,.42,.57,.30+.45*progress); var width=float(warning.get("width",24.))
		var side=(Vector2(warning.to)-Vector2(warning.at)).normalized().orthogonal()*width*.5
		draw_line(warning.at,warning.to,Color(color,.04),width+28.,true)
		draw_line(warning.at,warning.to,Color(color,.10+.10*progress),width,true)
		draw_line(warning.at+side,warning.to+side,color,1.5,true);draw_line(warning.at-side,warning.to-side,color,1.5,true)
		draw_dashed_line(warning.at,warning.to,color,2.+progress,16.,true)
	for enemy in enemies:
		if enemy.hp<=0: continue
		if bool(enemy.get("mission_node",false)):continue
		if enemy.has("mars_role"):MISSION.MARS.draw_attack(self,enemy,music.timeline)
		var draw_bounds=visible_rect.grow(maxf(0.,float(enemy.radius)*1.8-140.)) if enemy.kind=="boss" else visible_rect
		if not draw_bounds.has_point(enemy.at): continue
		if enemy.has("boss_owner"):
			var owner: Dictionary=by_id.get(int(enemy.boss_owner),{})
			if not owner.is_empty(): draw_line(owner.at,enemy.at,Color(.3,.6,.8,.3),2.,true)
		if music.timeline<float(enemy.get("conduct_until",-1.)): draw_arc(enemy.at,float(enemy.radius)+5.,0,TAU,16,Color("a8e6ff"),2.,true)
		if batch and enemy.kind not in ["elite","boss"]:
			if bool(enemy.get("formation_leader",false)) or str(enemy.get("formation_phase","")) in ["失序","重整"]:
				_draw_formation_status(enemy,pulse)
			continue
		if enemy.kind!="boss" and enemy.has("trail_delta"):
			var delta: Vector2=enemy.trail_delta
			if delta.length_squared()>.10:
				var axis=delta.normalized(); var tail=axis*minf(42.,maxf(7.,delta.length()*5.))
				var side=axis.orthogonal()*2.2
				draw_line(enemy.at-tail+side,enemy.at+side,Color("ff789f",.16),4.5,true)
				draw_line(enemy.at-tail-side,enemy.at-side,Color("ff789f",.16),4.5,true)
				draw_line(enemy.at-tail,enemy.at,Color("ffd6df",.55),1.2,true)
		var entry_age=music.timeline-float(enemy.get("born",-10.))
		if entry_age>=0. and entry_age<1.05 and visible_rect.has_point(enemy.at) and not bool(enemy.get("warned_entry",false)):
			var entry_fade=1.-entry_age/1.05
			var entry_radius=float(enemy.radius)*(1.9+entry_age*1.8)
			draw_arc(enemy.at,entry_radius,0,TAU,18,Color("6bf4ff",entry_fade*.62),1.5+entry_fade,true)
			draw_arc(enemy.at,entry_radius*1.28,music.timeline*2.,music.timeline*2.+PI*1.32,14,Color("ff79c8",entry_fade*.42),1.2,true)
			for spoke in range(4):
				var axis=Vector2.from_angle(spoke*TAU/4.+enemy.uid*.31)
				draw_line(enemy.at+axis*float(enemy.radius)*.82,enemy.at+axis*entry_radius,Color("d8fbff",entry_fade*.50),1.2,true)
		if enemy.kind=="boss":
			BOSS_SCORE.draw_charge(self,enemy,music.timeline)
			if expedition.enabled and active_planet=="jupiter":
				MISSION.STORM.ART.flagship(self,enemy.at,float(enemy.angle),float(enemy.radius)/92.,music.timeline,false,false,music.timeline<float(enemy.core_until))
			else:MACHINE_ART.draw(self,enemy,int(enemy.get("machine_style",0)),music.timeline,pulse)
		else: ART.draw_enemy(self,enemy.at,enemy.radius,enemy.angle,enemy.kind,enemy.flash,pulse)
		_draw_formation_status(enemy,pulse)
		if enemy.has("mars_role"):
			MISSION.MARS.draw_fighter(self,enemy,music.timeline)
		elif enemy.kind=="elite":
			if enemy.has("rapid_elite"):ENDLESS_ELITE.draw_attack(self,enemy,music.timeline,bool(settings.reduced_fx))
			draw_arc(enemy.at,enemy.radius*1.5,0,TAU*enemy.hp/enemy.max_hp,48,Color("ff9ab2"),3,true)
	weapon_renderer.visible=true
	weapon_renderer.update_projectiles(bullets,visible_rect,bool(settings.reduced_fx))
	weapon_renderer.hazards.update_hazards(enemy_bullets,visible_rect)
	_draw_flight_trail()
	var opacity=.45 if invulnerable>0 and invulnerable<=.8 and int(invulnerable*20)%2==0 else 1.
	if state=="combat" and rhythm_required():
		if overdrive.active(music.timeline):
			RHYTHM_SKIN.overdrive_wings(self,player,facing.angle(),overdrive_pulse,bool(settings.reduced_fx))
		RHYTHM_SKIN.volley_glint(self,player,facing.angle(),music.timeline-rhythm.last_volley_at,rhythm.score.ratio>1.,bool(settings.reduced_fx))
	if state=="combat" and not is_preview:
		# Keep the pilot legible in a crowd without covering any projectile.
		var beacon=Color("86f5ff") if health>stats_snapshot.max_health*.28 else Color("ffb482")
		for side in [0.,PI]:
			var orbit=facing.angle()+side
			draw_arc(player,34.,orbit+1.07,orbit+2.07,12,Color("03091c",.86),5.,true)
			draw_arc(player,34.,orbit+1.07,orbit+2.07,12,Color(beacon,.84),1.8,true)
	ART.draw_ship(self,player,16.,facing.angle(),selected_ship,pulse,opacity,engine_thrust)
	shield_renderer.update_state(player,music.timeline,player_guard_until-music.timeline,player_guard_started,shield_points>0 and music.timeline<shield_until,bool(settings.reduced_fx))
	for i in range(loadout.slots.size()):
		if not loadout.is_head(i): continue
		var module=loadout.find(loadout.slots[i])
		if module.is_empty(): continue
		var at=player+Vector2.from_angle(-PI*.5+i*TAU/loadout.slots.size())*55
		draw_circle(at,4 if active_slot!=i%8 or slot_flash<=0 else 7,C.color(module.kind))

func _draw_flight_trail() -> void:
	if flight_trail.size()<2: return
	var accent=FLEET.ship(selected_ship).color.lerp(planet_rules.accent,.22)
	if expedition.enabled and active_planet=="jupiter" and music.timeline<mission.storm.boost_until:
		accent=MISSION.STORM.ART.JET
		if not fx.reduced:
			for side in [-1.,1.]:
				var port=player+movement_facing.orthogonal()*side*9.-movement_facing*8.
				draw_line(port-movement_facing*39.,port,Color(accent,.40),2.5,true)
	for index in range(1,flight_trail.size()):
		var a=flight_trail[index-1]; var b=flight_trail[index]
		var start: Vector2=a.at; var finish: Vector2=b.at
		if start.distance_squared_to(finish)<1.: continue
		var axis=(finish-start).normalized(); var side=axis.orthogonal()
		var fade=float(b.life)/float(b.max)
		for lane in [-1.,1.]:
			var shift=side*lane*(5.5+float(index)/maxf(1.,flight_trail.size())*2.)
			# A broad ion wake, two feather wisps and a hot core echo the
			# reference's long curved exhaust while following the real path.
			draw_line(start+shift,finish+shift,Color(accent,fade*.075),11.,true)
			draw_line(start+shift-side*lane*2.0,finish+shift-side*lane*2.0,Color(accent,fade*.20),4.8,true)
			draw_line(start+shift,finish+shift,Color(accent,fade*.46),2.8,true)
			draw_line(start+shift,finish+shift,Color(Color.WHITE.lerp(accent,.40),fade*.66),.9,true)
			if index%4==0:
				draw_circle(finish+shift,1.25+fade*1.35,Color(Color.WHITE.lerp(accent,.25),fade*.54))

func _draw_formation_status(enemy: Dictionary,pulse: float) -> void:
	var leader=bool(enemy.get("formation_leader",false))
	var broken=str(enemy.get("formation_phase","")) in ["失序","重整"]
	if not leader and not broken: return
	var radius=float(enemy.radius)+8.+pulse*3.
	var color=Color("ffb56f") if leader else Color("8db6d0")
	if leader:
		draw_arc(enemy.at,radius,0,TAU,20,Color(color,.62),1.8,true)
		# A compact command chevron remains legible when fleets switch to batch art.
		var top=enemy.at+Vector2(0,-radius-9.)
		draw_polyline(PackedVector2Array([top+Vector2(-7,4),top,top+Vector2(7,4)]),Color("ffd9a1"),2.2,true)
	else:
		# Broken members use two short brackets, avoiding fourteen false target
		# rings while still making the one-second disorder state readable.
		draw_arc(enemy.at,radius,-.20,.20,6,Color(color,.46),1.5,true)
		draw_arc(enemy.at,radius,PI-.20,PI+.20,6,Color(color,.46),1.5,true)

func draw_preview_ranges() -> void:
	var target=nearest(player)
	var colors=[Color("68e8dc"),Color("f1c36e"),Color("b69bf2"),Color("ff98bb")]
	for head in loadout.heads():
		var uid=int(loadout.slots[head])
		var row=loadout.find(uid)
		if row.is_empty() or int(row.uid)<0: continue
		var actual=loadout.item_stats(uid,head%8)
		var family=str(actual.get("family",actual.get("kind","")))
		if family in ["support","defense"]: continue
		var reach=EMISSION.weapon_reach(float(actual.get("speed",600.)),float(actual.get("life",2.)))
		var track=clampi(floori(float(head)/8.),0,loadout.track_count()-1)
		var color=Color(colors[track],.34)
		var pattern=str(C.item(str(row.kind)).get("emission",""))
		var direction=_weapon_direction(_weapon_target(actual,target),EMISSION.mounted(pattern)).rotated(float(actual.get("angle",0.)))
		var motion: Dictionary=actual.get("trajectory",{})
		var origin=player+direction.orthogonal()*(LOADOUT.TRACK_OFFSETS[track]+float(motion.get("offset_side",0.)))+direction*float(motion.get("offset_forward",0.))
		if ENERGY_WEAPONS.handles(str(row.kind)):
			if family=="beam":
				for ray in ENERGY_WEAPONS.rays(str(row.kind),origin,direction,int(actual.count),float(actual.spread),music.timeline): draw_dashed_line(ray.a,Vector2(ray.a)+Vector2(ray.axis)*reach,Color(color,.48),1.4,14.,true)
			else: draw_arc(origin,reach,0.,TAU,96,Color(color,.40),1.5,true)
			continue
		if float(actual.get("trajectory",{}).get("kaleidoscope",0.))>0. and str(row.kind) in VISUALS.MOVING_IDS and family!="orbit":
			draw_arc(player,reach,0.,TAU,96,Color(color,.40),1.5,true)
			continue
		if str(row.kind) in WAVES.IDS:
			var half=float(WAVES.PROFILES[str(row.kind)].half)
			var angle=direction.angle()
			draw_arc(origin,reach,angle-half,angle+half,80,Color(color,.48),1.8,true)
			if half<PI:
				for sign_value in [-1.,1.]:draw_dashed_line(origin,origin+direction.rotated(sign_value*half)*reach,Color(color,.45),1.6,14.,true)
			continue
		if SALVOS.PROFILES.has(str(row.kind)):
			for envelope in SALVOS.coverage(str(row.kind),direction,int(actual.count),reach):
				var radius=float(envelope.radius)
				if envelope.circle:draw_arc(origin,radius,0.,TAU,96,Color(color,.40),1.5,true)
				else:
					var angle=Vector2(envelope.axis).angle();var half=float(envelope.half)
					draw_dashed_line(origin,origin+Vector2.from_angle(angle-half)*radius,Color(color,.48),1.4,14.,true)
					draw_dashed_line(origin,origin+Vector2.from_angle(angle+half)*radius,Color(color,.48),1.4,14.,true)
					draw_arc(origin,radius,angle-half,angle+half,40,Color(color,.40),1.4,true)
			continue
		if EMISSION.mounted(pattern):
			for i in range(int(actual.get("count",1))):
				var mount=EMISSION.forward_shot(pattern,direction,i,int(actual.count),float(actual.spread),music.timeline) if pattern in EMISSION.FORWARD_PATTERNS else EMISSION.mounted_shot(pattern,direction,i,int(actual.count),float(actual.spread))
				var start=origin+Vector2(mount.offset)
				draw_dashed_line(start,start+Vector2(mount.axis)*minf(reach,1100.),Color(mount.get("tint",color),.42),1.3,12.,true)
		elif pattern==EMISSION.PRISM_CROSS:
			origin=EMISSION.prism_origin(player,actual.get("trajectory",{}))
			var radius=reach
			var count=int(actual.get("count",12)); var spread=float(actual.get("spread",.24)); var rotation=float(actual.get("angle",0.))
			for i in range(count):
				var plume=EMISSION.prism_shot(i,count,spread,rotation)
				var axis=Vector2(plume.axis)
				var start=origin+Vector2(plume.offset)
				draw_dashed_line(start,start+axis*radius,Color(EMISSION.prism_color(i),.36),1.5,10.,true)
			draw_arc(origin,10.,0.,TAU,16,Color("e2eaff",.5),1.5,true)
		elif family in ["orbit","nova","mine"]:
			draw_arc(origin,reach,0,TAU,64,Color(color,.62),2.1,true)
		elif family=="beam":
			var count=int(actual.get("count",1))
			for i in range(count):
				var start=EMISSION.beam_origin(origin,direction,i,count)
				var axis=direction.rotated((float(i)/maxf(1,count-1)-.5)*float(actual.get("spread",0.)))
				draw_dashed_line(start,start+axis*reach,Color(color,.45),1.3,12,true)
		else:
			var half=clampf(float(actual.get("spread",.1))*.5,.025,.48)
			var radius=minf(reach,760.)
			draw_dashed_line(origin,origin+direction.rotated(-half)*radius,Color(color,.68),1.9,10,true)
			draw_dashed_line(origin,origin+direction.rotated(half)*radius,Color(color,.68),1.9,10,true)
			draw_arc(origin,radius,direction.angle()-half,direction.angle()+half,18,Color(color,.62),1.9,true)

func dispatch_trigger(trigger: Dictionary) -> void:
	if state!="combat": return
	if rhythm_required() and not bool(trigger.get("rhythm_authorized",false)):return
	if rhythm_required() and bool(trigger.get("rhythm_scored_auto",false)):
		var track=clampi(int(trigger.rhythm_track),0,loadout.track_count()-1)
		var full=full_salvo_count(trigger)
		var ratio=float(trigger.get("rhythm_ratio",rhythm.score.ratio))
		var scaled=rhythm.score.projectile_count(int(trigger.uid),track,full,C.GROWTH.count_limit(C.item(str(trigger.kind))),ratio)
		if scaled<=0:return
		rhythm.last_volley_at=float(trigger.get("performed_at",music.timeline))
		trigger=trigger.duplicate(true);trigger.count=scaled;trigger.rhythm_count_scaled=true
		trigger.rhythm_full_count=full;trigger.rhythm_ratio=ratio
		if endless_run:endless_rewards.adjust_salvo(self,trigger,track,C.GROWTH.count_limit(C.item(str(trigger.kind))))
		# Apply once at the scheduled song landing. Projectiles keep their launch
		# damage across expiry and secondary hits never apply this multiplier again.
		if overdrive.active(float(trigger.deadline)):
			trigger.damage*=1.+overdrive_bonus_percent()*.01
	fire_log.append({"step":posmod(int(trigger.serial),8),"track":trigger.get("track",0),"uid":trigger.uid,"serial":trigger.serial,"deadline":trigger.deadline,"actual":music.timeline,"kind":trigger.kind,"voice":trigger.voice,"pitch":trigger.get("pitch",0),"cadence_step":trigger.get("cadence_step",0),"cadence_scale":trigger.get("cadence_scale",1.),"pilot":trigger.get("pilot",""),"repeat_index":trigger.get("repeat_index",0),"event_id":trigger.event_id})
	fire_log.back().count=int(trigger.get("count",0));fire_log.back().full_count=int(trigger.get("rhythm_full_count",trigger.get("count",0)))
	fire_log.back().rhythm_ratio=float(trigger.get("rhythm_ratio",1.))
	if fire_log.size()>480: fire_log.pop_front()
	fire_weapon(trigger)
func flush_triggers() -> void:
	for i in range(pending_triggers.size()-1,-1,-1):
		var trigger: Dictionary=pending_triggers[i]
		if music.timeline+0.0001>=float(trigger.deadline): dispatch_trigger(trigger); pending_triggers.remove_at(i)
func split_projectile(bullet: Dictionary,enemy: Dictionary) -> void:
	if bullet.has("wave_heading"):return
	if bool(bullet.get("split_done",false)): return
	var context: Dictionary=bullet.get("context",{}); var motion: Dictionary=context.get("trajectory",{})
	var count=clampi(int(motion.get("split_count",0)),0,4); var depth=int(context.get("depth",0))
	var key=str(context.get("root_event",""))
	if count==0 or depth>=2 or int(root_budgets.get(key,0))<count: return
	bullet.split_done=true; root_budgets[key]-=count
	for i in range(count):
		var axis=Vector2.from_angle(i*TAU/count)
		var child=shot(bullet.at,axis,maxf(350.,bullet.v.length()*.8),float(bullet.damage)*.26,bullet.color,bullet.kind,1.1,0)
		child.family=bullet.get("family","pulse"); child.context=context.duplicate(true); child.context.depth=depth+1
		child.context.trajectory={}; child.hit[enemy.uid]=true
		VISUALS.individualize(child,i,music.timeline,int(bullet.get("flight_seed",context.get("root_uid",0))),int(context.get("serial",0)),true)
		if str(child.kind) in VISUALS.MOVING_IDS and str(child.family)!="orbit": PROJECTILE_FIELDS.setup(child,motion,i,count,Vector2(bullet.at),music.timeline,clampi(floori(float(context.get("slot",0))/8.),0,loadout.track_count()-1))
		child.at=Vector2(bullet.at); child.trail_points=[Vector2(child.at)]
		receipt.count("derived_projectiles")
func toggle_offer_lock(index: int) -> bool:
	if finale_pending or endless_market.opened:return false
	if state!="reward" or index<0 or index>=shop_offers.size() or bool(shop_offers[index].sold): return false
	shop_offers[index].locked=not bool(shop_offers[index].get("locked",false)); ui.refresh(); return true
func replay_tutorial() -> void:
	settings.tutorial_done=false; settings.tutorial_skipped=false; save_settings()
	tutorial_active=true; tutorial_stage=0; tutorial_origin=player; tutorial_retimed=false
func skip_tutorial() -> void:
	tutorial_active=false; settings.tutorial_skipped=true; notice="教学已跳过 · 设置中可补看"; notice_until=music.timeline+3.; save_settings()
func update_tutorial() -> void:
	if not tutorial_active or free_music_run or is_preview: return
	if tutorial_stage==0 and player.distance_to(tutorial_origin)>100.: tutorial_stage=1
	if tutorial_stage==1 and actual_steps>8: tutorial_stage=2
	if tutorial_stage==2 and tutorial_retimed: tutorial_stage=3
	if tutorial_stage==3 and dash_cooldown>0.: tutorial_stage=4
	if tutorial_stage>=4:
		tutorial_active=false; settings.tutorial_done=true; save_settings(); return
	var movement=" / ".join([binding_name("up"),binding_name("left"),binding_name("down"),binding_name("right")])
	var tips=[movement+" 移动 · "+binding_name("rhythm_a")+" / "+binding_name("rhythm_b")+" / "+binding_name("rhythm_c")+" 跟随背景音乐谱面","Perfect100／优秀80／一般40／Miss0 · 每6秒总成绩决定下一段弹量",binding_name("editor")+" 打开音序工坊 · 武器保留充能与音乐点自动齐射",binding_name("dash")+" 冲刺穿过缺口"]
	if tutorial_stage==3:tips[3]+=" · Perfect 蓄满后按 "+binding_name("overdrive")+" 开启音乐爆发"
	notice=tips[tutorial_stage]; notice_until=INF

func apply_input_bindings() -> void:
	settings.input_bindings.erase("overload")
	if is_preview: return
	for action in settings.input_bindings:
		if not InputMap.has_action(str(action)): continue
		var code=int(settings.input_bindings[action])
		if code<=0: continue
		_bind_key(str(action),code)
	# A V92.5 player may already use Shift for dash or a piano lane.
	var current=InputMap.action_get_events("overdrive")[0].physical_keycode
	if _overdrive_key_conflict("overdrive",current):
		for code in [KEY_SHIFT,KEY_E,KEY_Q]+range(KEY_A,KEY_Z+1):
			if not _overdrive_key_conflict("overdrive",code):
				_bind_key("overdrive",code)
				settings.input_bindings.overdrive=code
				break
func _bind_key(action: String,code: int) -> void:
	InputMap.action_erase_events(action)
	var key=InputEventKey.new();key.physical_keycode=code;InputMap.action_add_event(action,key)
func _overdrive_key_conflict(action: String,code: int) -> bool:
	for other in DEFAULT_KEYS:
		if other==action or (action!="overdrive" and other!="overdrive"):continue
		for event in InputMap.action_get_events(other):
			if event is InputEventKey and event.physical_keycode==code:return true
	return false
func binding_name(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey: return OS.get_keycode_string(event.physical_keycode)
	return "未绑定"
func capture_binding(action: String) -> void:
	binding_capture=action;ui.update_binding_labels()

func resync_pending() -> void:
	pending_triggers.clear()
	if rhythm_required():
		rhythm.resync_loadout(music.timeline);rhythm.forecast(loadout,music.timeline,rhythm_song_time(music.timeline));return
	var serial=floori(music.timeline/LOADOUT.SEQUENCE_STEP_SECONDS)
	for event in loadout.schedule(serial):
		if str(event.family)!="support" and float(event.deadline)>music.timeline+.001: pending_triggers.append(event)

func _prepared_resume(key: String) -> void:
	if pending_resume.is_empty() or not can_edit() or key!=standard_music.key_for(loadout): return
	var mode=pending_resume; pending_resume=""
	if mode=="wave": continue_wave()
	else: close_editor()

func ensure_lab() -> void:
	if not is_instance_valid(lab):
		lab=load("res://scripts/arsenal_lab.gd").new(); lab.source_game=self; add_child(lab)

func prepare_loadout() -> void:
	# Phrase materials remain archived; current electronic weapons have no
	# local phrase, melody counter or slot-based transposition.
	weapon_beat_state.clear(); loadout.phrase_offsets.clear()
	if rhythm_required():rhythm_voices.warm(loadout)
	if expedition.enabled and (state=="reward" or (state=="editor" and editor_return=="reward")): return
	if not (test_mode and simulation_only): standard_music.prepare(loadout)

func formation_spawn_frame(outward: Vector2,count: int,style: String) -> Dictionary:
	var bounds=field().grow(-45.); var safe=visible_world().grow(90.)
	for rotation_index in range(12):
		var axis=outward.rotated(rotation_index*TAU/12.); var origin=spawn_origin(axis); var valid=true
		if style.begins_with("battalion_"): origin+=axis*180.
		for i in range(count):
			var point=PLAN.formation(origin,axis,i,count,style)
			if not bounds.has_point(point) or safe.has_point(point): valid=false; break
		if valid: return {"axis":axis,"origin":origin}
	receipt.count("formation_edge_fallback")
	return {"axis":outward,"origin":spawn_origin(outward)}
