extends CanvasLayer
const UI=preload("res://scripts/ui_materials.gd")
const CLEAR_HUD=preload("res://scripts/combat_hud_style.gd")
const DATA=preload("res://scripts/arsenal_catalog.gd")
const ARSENAL=preload("res://scripts/arsenal_screen.gd")
const FLEET=preload("res://scripts/fleet_catalog.gd")
const IDENTITY=preload("res://scripts/flight_identity.gd")
var instruments: Control
const TITLE=preload("res://scripts/interactive_title.gd")
const PICKER=preload("res://scripts/fleet_picker.gd")
const SOLAR=preload("res://scripts/solar_map.gd")
const PLANETS=preload("res://scripts/planet_catalog.gd")
const COMPOSER=preload("res://scripts/composer_screen.gd")
var game
var root_control: Control
var font: SystemFont
var wave_label: Label
var timer_label: Label
var health_label: Label
var score_label: Label
var notice_label: Label
var tutorial_skip: Button
var music_codex: Control
var boss_bar: ProgressBar
var boss_title: Label
var boss_caption: Label
var boss_panel: Panel
var slots: Array=[]
var title_flight: Node2D
var arsenal: Control
var solar: Control
var piano_tiles: Control
var talent_screen: Control
var composer: Control
var binding_buttons: Dictionary={}
func _ready() -> void:
	layer=30
	font=UI.font()
	root_control=Control.new(); root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(root_control)
	root_control.theme=UI.theme(20)
	get_viewport().size_changed.connect(refresh)
func box(color: Color,border: Color=Color.TRANSPARENT,radius: int=10) -> StyleBoxFlat:
	return UI.surface(color,border,radius,18)

func label(text_value: String,size: int=20,color: Color=UI.TEXT) -> Label:
	var node=Label.new(); node.text=text_value; node.add_theme_font_size_override("font_size",roundi(size*float(game.settings.get("text_scale",1.))))
	UI.typography(node,size);node.add_theme_color_override("font_color",color); node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return node
func button(text_value: String,callback: Callable,color: Color=Color("71e8dc"),height: float=54) -> Button:
	var node=Button.new(); node.text=text_value; node.custom_minimum_size=Vector2(180,height); node.focus_mode=Control.FOCUS_NONE
	style_button(node,color); node.pressed.connect(callback); return node
func style_button(node: Button,color: Color) -> void:
	UI.button(node,color,12)

func refresh() -> void:
	if not is_inside_tree():return
	# Window resize refreshes the underlying screen. A live codex owns its
	# responsive layout and auditions until it closes; never destroy it here.
	if game.state=="weapon_codex" and is_instance_valid(game.weapon_codex_overlay):
		game.weapon_codex_overlay._layout()
		return
	if game.state=="music_codex" and is_instance_valid(music_codex) and not music_codex.is_queued_for_deletion():return
	if game.state=="talents" and is_instance_valid(talent_screen) and not talent_screen.is_queued_for_deletion():return
	if game.test_mode and game.simulation_only: return
	if not is_instance_valid(root_control): return
	# Buttons can request a new screen from inside their own pressed signal.
	# Hide immediately, release after signal dispatch instead of freeing a lock.
	for child in root_control.get_children(): child.hide(); child.queue_free()
	binding_buttons.clear()
	slots.clear(); wave_label=null; timer_label=null; health_label=null; score_label=null; notice_label=null; boss_bar=null; boss_title=null; boss_caption=null; boss_panel=null; title_flight=null; arsenal=null; solar=null; composer=null;piano_tiles=null
	match game.state:
		"title": title_screen()
		"music_codex": music_codex=preload("res://scripts/music_codex.gd").build(self,game)
		"hangar": hangar_screen()
		"talents":
			talent_screen=preload("res://scripts/talent_tree.gd").new()
			talent_screen.game=game
			root_control.add_child(talent_screen)
		"solar": solar_screen()
		"endless_setup":
			var menu=preload("res://scripts/endless_setup.gd").new()
			menu.build(self)
		"composer","composer_loading": composer_screen()
		"combat": hud()
		"reward": reward_screen()
		"editor": editor_screen()
		"paused": hud(false); pause_screen()
		"settings": settings_screen()
		"victory","defeat": hud(false); results_screen()
	update_hud()
func panel(width: float,height: float) -> VBoxContainer:
	var dim=ColorRect.new(); dim.color=Color(.015,.022,.037,.82); dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root_control.add_child(dim)
	var view=get_viewport().get_visible_rect().size
	var panel_node=PanelContainer.new(); panel_node.position=(view-Vector2(width,height))*.5; panel_node.size=Vector2(width,height)
	var style=box(Color("0b1727"),Color("344a60"),10)
	style.border_width_top=2
	panel_node.add_theme_stylebox_override("panel",style)
	root_control.add_child(panel_node)
	var accent=ColorRect.new()
	accent.mouse_filter=Control.MOUSE_FILTER_IGNORE
	accent.position=panel_node.position+Vector2(12.,0.)
	accent.size=Vector2(88.,2.)
	accent.color=UI.CYAN
	root_control.add_child(accent)
	var content=VBoxContainer.new(); content.add_theme_constant_override("separation",18); panel_node.add_child(content); return content
func title_screen() -> void:
	var view=get_viewport().get_visible_rect().size
	var compact=view.x<1500 or view.y<850
	title_flight=TITLE.new(); title_flight.game=game; title_flight.name="InteractiveTitle"; root_control.add_child(title_flight)
	var content=VBoxContainer.new()
	content.position=view*Vector2(.085,.088 if compact else .107)
	content.custom_minimum_size.x=minf(622.,view.x*.386)
	content.add_theme_constant_override("separation",8 if compact else 12)
	root_control.add_child(content)
	var title=IDENTITY.new()
	title.icon="brand"
	title.custom_minimum_size.y=88. if compact else 113.
	content.add_child(title)
	var spacer=Control.new()
	spacer.custom_minimum_size.y=10 if compact else 22
	content.add_child(spacer)
	var entries=[
		["solar","星球航图"],["endless","无尽演奏"],
		["hangar","机库与驾驶员"],["talents","舰装天赋   ·   %d 点可用"%(game.talent_points()-game.talent_selection.size())],
		["codex","武器图鉴与成就   ·   %d / %d"%[game.achievements.unlocked.size(),game.achievements.total_count()]],
		["music_codex","音乐图鉴"],["settings","设置"],["quit","退出"]]
	for entry in entries:
		var id: String=entry[0]
		var row=Button.new(); row.name="TitleEntry"+id.capitalize(); row.text=entry[1]
		row.alignment=HORIZONTAL_ALIGNMENT_LEFT; row.focus_mode=Control.FOCUS_NONE
		row.custom_minimum_size=Vector2(0,46 if compact else 55); row.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		row.add_theme_font_size_override("font_size",19 if compact else 22)
		row.add_theme_font_override("font",UI.font(500))
		for state_name in ["normal","hover","pressed"]:
			var style=StyleBoxFlat.new(); style.bg_color=Color(UI.CYAN,.105 if state_name=="hover" else (.16 if state_name=="pressed" else .018))
			style.content_margin_left=61; style.content_margin_right=16; style.content_margin_top=8; style.content_margin_bottom=8
			style.border_width_bottom=1; style.border_color=Color(UI.CYAN,.67) if state_name=="hover" else Color(UI.LINE,.5)
			row.add_theme_stylebox_override(state_name,style)
		row.add_theme_color_override("font_color",UI.TEXT); row.add_theme_color_override("font_hover_color",Color.WHITE)
		if id=="solar":
			UI.primary_button(row,UI.GOLD,8)
			for face in ["normal","pressed","hover"]:row.get_theme_stylebox(face).content_margin_left=61
			var arrow=label("→",22,UI.INK)
			arrow.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			arrow.offset_left=-39; arrow.offset_right=-10; arrow.offset_top=-16; arrow.offset_bottom=16
			row.add_child(arrow)
		var icon=IDENTITY.new()
		icon.icon=id
		icon.ink=UI.INK if id=="solar" else (UI.MUTED if id=="quit" else UI.CYAN)
		icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		icon.offset_left=18;icon.offset_right=42;icon.offset_top=-12;icon.offset_bottom=12
		row.add_child(icon)
		row.pressed.connect(title_flight.shoot_target.bind(id)); content.add_child(row); title_flight.register_target(id,row)
	var footer=label("WASD · ENTER 出发",15 if compact else 18,UI.QUIET)
	footer.position=Vector2(content.position.x,view.y-57); root_control.add_child(footer)
	var selected=label(FLEET.ship(game.selected_ship).name+"  /  "+FLEET.pilot(game.selected_pilot).name,15,Color("7fa5b9"))
	selected.position=Vector2(view.x*.60,view.y*.80); selected.size=Vector2(view.x*.27,30); selected.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; root_control.add_child(selected)
func hangar_screen() -> void:
	var picker=PICKER.new(); picker.game=game; picker.name="FleetPicker"; root_control.add_child(picker)
func solar_screen() -> void:
	solar=SOLAR.new(); solar.game=game; solar.name="SolarMap"; root_control.add_child(solar)
func composer_screen() -> void:
	composer=COMPOSER.new(); composer.game=game; composer.name="ComposerScreen"; root_control.add_child(composer)
func thin_bar(width: float,color: Color) -> ProgressBar:
	var bar=ProgressBar.new(); bar.custom_minimum_size=Vector2(width,5); bar.show_percentage=false; bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var background_style=StyleBoxFlat.new(); background_style.bg_color=Color(UI.LINE,.7); background_style.set_corner_radius_all(2)
	var fill_style=StyleBoxFlat.new(); fill_style.bg_color=color; fill_style.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background",background_style); bar.add_theme_stylebox_override("fill",fill_style)
	return bar
func arsenal_screen(mode_value: String) -> void:
	arsenal=ARSENAL.new(); arsenal.game=game; arsenal.mode=mode_value
	arsenal.name="ArsenalScreen"; root_control.add_child(arsenal)
func hud(include_arsenal: bool=true) -> void:
	var view=get_viewport().get_visible_rect().size
	wave_label=label("",15,UI.TEXT); wave_label.position=Vector2(24,27); wave_label.size=Vector2(152,26); wave_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS; root_control.add_child(wave_label)
	timer_label=label("",56,Color.WHITE); timer_label.position=Vector2(192,5); root_control.add_child(timer_label)
	# Keep clock/BOSS text inside its reserved column at larger UI text scales.
	timer_label.add_theme_font_size_override("font_size",mini(56,timer_label.get_theme_font_size("font_size")))
	UI.typography(timer_label,56,"number")
	health_label=label("",18); health_label.position=Vector2(370,26); root_control.add_child(health_label)
	instruments=IDENTITY.new()
	instruments.icon="instruments"
	instruments.game=game
	instruments.position=Vector2(370.,58.)
	root_control.add_child(instruments)
	score_label=label("",18); score_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT; score_label.position=Vector2(view.x-630,27); score_label.size=Vector2(275,32); root_control.add_child(score_label)
	var pause=button("Ⅱ",game.pause_game,Color("8597af"),38); pause.custom_minimum_size=Vector2(44,38); pause.position=Vector2(view.x-75,23); root_control.add_child(pause)
	pause.name="CombatPause";CLEAR_HUD.button(pause)
	var edit=button("返回作曲工坊" if game.free_music_run else game.binding_name("editor")+"  音序工坊",game.return_to_composer if game.free_music_run else game.open_editor,Color("9db4c8"),38); edit.position=Vector2(view.x-285,23); root_control.add_child(edit)
	edit.name="CombatEditor";CLEAR_HUD.button(edit)
	notice_label=label("",16); notice_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; notice_label.position=Vector2(view.x*.42,26); notice_label.size=Vector2(view.x*.22,36); root_control.add_child(notice_label)
	tutorial_skip=button("跳过教学",game.skip_tutorial,Color("8296ab"),28); tutorial_skip.position=Vector2(view.x*.5-45.,142); root_control.add_child(tutorial_skip)
	tutorial_skip.name="CombatTutorialSkip";CLEAR_HUD.button(tutorial_skip)
	var boss_x=maxf(660.,view.x*.34); var boss_width=minf(view.x*.44,view.x-boss_x-25.)
	boss_panel=Panel.new(); boss_panel.position=Vector2(boss_x,110); boss_panel.size=Vector2(boss_width,76); boss_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var boss_style=StyleBoxFlat.new(); boss_style.bg_color=Color(UI.INK,.74) if game.endless_run else Color.TRANSPARENT; boss_style.set_corner_radius_all(5); boss_panel.add_theme_stylebox_override("panel",boss_style); root_control.add_child(boss_panel)
	boss_bar=thin_bar(boss_width-20,Color("ee8faf")); boss_bar.position=Vector2(boss_x+10,150); root_control.add_child(boss_bar)
	boss_title=label("",22,Color("e5eaf0")); boss_title.position=Vector2(boss_x+10,117); boss_title.size=Vector2(boss_width-20,28); boss_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; root_control.add_child(boss_title)
	boss_caption=label("",14,Color("a9b9c8")); boss_caption.position=Vector2(boss_x+10,161); boss_caption.size=Vector2(boss_width-20,22); boss_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; root_control.add_child(boss_caption)
	for node in [wave_label,timer_label,health_label,score_label,notice_label,boss_title,boss_caption]:
		node.add_theme_color_override("font_color",Color.WHITE);CLEAR_HUD.readable(node)
	timer_label.add_theme_constant_override("outline_size",3)
	wave_label.add_theme_color_override("font_color",UI.CYAN)
	score_label.add_theme_color_override("font_color",UI.GOLD)
	boss_title.add_theme_color_override("font_color",Color("ffcca2"))
	boss_caption.add_theme_color_override("font_color",UI.TEXT)
	if include_arsenal and not game.free_music_run: arsenal_screen("combat")
	if game.rhythm_required():
		piano_tiles=load("res://scripts/rhythm_tiles.gd").new();piano_tiles.name="RhythmPianoTiles";piano_tiles.game=game;root_control.add_child(piano_tiles)
		if game.state=="combat":
			var meter=preload("res://scripts/overdrive_meter.gd").new()
			meter.game=game;meter.name="OverdriveMeter";root_control.add_child(meter)
			if game.endless_run and not game.endless_events.id.is_empty():
				var event=preload("res://scripts/endless_event_view.gd").new()
				event.game=game;event.name="EndlessEvent";root_control.add_child(event)
	if game.mission.enabled:
		var objective=load("res://scripts/mission_hud.gd").new();objective.game=game;objective.name="MissionHud";root_control.add_child(objective)
func update_hud() -> void:
	if not is_instance_valid(wave_label): return
	if is_instance_valid(instruments):
		instruments.position.y=maxf(63.,timer_label.position.y+timer_label.size.y+1.)
		instruments.queue_redraw()
	wave_label.text="乐谱试飞" if game.free_music_run else "%s · %02d/%02d"%[PLANETS.planet(game.active_planet).name,game.wave,game.wave_count()]
	var remaining=maxf(0,float(game.wave_profile().seconds)-(game.music.timeline-game.wave_start))
	wave_label.tooltip_text="背景音乐驱动谱面 · 六秒成绩控制全武器弹量"
	timer_label.text=("%02d:%02d"%[int(game.music.timeline)/60,int(game.music.timeline)%60]) if game.free_music_run else ("BOSS" if game.wave==game.wave_count() else ("清场" if remaining<=0 else str(int(ceil(remaining)))))
	if game.expedition.enabled:
		wave_label.text="%s · 远征"%PLANETS.planet(game.active_planet).name
		var total=int(game.mission.spec().goal)
		timer_label.text="BOSS" if game.wave==game.wave_count() else "%d/%d"%[mini(game.mission.done+1,total),total]
		var deadline: float=game.mission.active_deadline()
		if is_finite(deadline):
			wave_label.text="%s · %d/%d"%[PLANETS.planet(game.active_planet).name,game.mission.done+1,total]
			timer_label.text="%02d"%maxi(0,ceili(deadline-game.music.timeline))
		if game.active_planet=="mercury" and game.mission.guard_phase>0:
			wave_label.text="水星 · 信标 %d/%d"%[game.mission.done+1,total]
			timer_label.text="回收" if game.mission.guard_phase==2 else "%02d"%ceili(game.BALANCE.BEACON_SECONDS-game.mission.guard_elapsed)
	if game.endless_run:
		wave_label.text=game.wave_profile().name
		timer_label.text=str(ceili(remaining))
	if not game.free_music_run and game.boss_down and game.mission.enabled and not game.mission.complete():timer_label.text="撤离"
	health_label.text="无敌练习 · 不计战绩" if game.free_music_run else "生命  %.1f / %d"%[game.health,game.loadout.max_health]
	score_label.text="✦ %d   /   击破 %d"%[game.dust,game.kills]
	notice_label.text="正在准备当前配装的音乐…" if game.music==game.standard_music and game.standard_music.compiling and not game.music.playing else (game.notice if game.music.timeline<game.notice_until else "")
	notice_label.add_theme_color_override("font_color",UI.MUTED)
	if game.endless_run and not game.endless_director.bombs.is_empty():
		notice_label.add_theme_color_override("font_color",Color("ffd295"))
		var director=game.endless_director
		notice_label.text="轰炸  %.1f 秒   ·   飞离橙圈或 Perfect 拦截  %d / %d"%[director.impact_at-game.music.timeline,director.perfects,director.perfect_goal(game)]
	if game.endless_run and (notice_label.text.is_empty() or notice_label.text==wave_label.text):notice_label.text="♪ "+str(game.PLANET_MUSIC.track(game.music_track_id()).title)
	var view=get_viewport().get_visible_rect().size
	tutorial_skip.visible=game.tutorial_active
	notice_label.position=Vector2(view.x*.20,210. if game.wave==game.wave_count() else 150.) if game.tutorial_active else Vector2(maxf(680.,view.x*.42),76.)
	notice_label.size=Vector2(view.x*.60,58) if game.tutorial_active else Vector2(view.x-maxf(680.,view.x*.42)-24.,30.)
	tutorial_skip.position=Vector2(view.x*.5-90.,notice_label.position.y+62.)
	notice_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if game.tutorial_active else TextServer.AUTOWRAP_OFF
	var boss: Dictionary={}
	for enemy in game.enemies:
		if enemy.kind=="boss" and enemy.hp>0: boss=enemy; break
	boss_bar.visible=not boss.is_empty(); boss_panel.visible=not boss.is_empty()
	boss_title.visible=not boss.is_empty(); boss_caption.visible=not boss.is_empty()
	if not boss.is_empty():
		boss_bar.max_value=boss.max_hp; boss_bar.value=boss.hp
		if game.endless_run:
			boss_title.text="%s    /    %d 秒内击破"%[boss.machine_name,ceili(remaining)]
			var hint="核心暴露 ×1.5" if game.music.timeline<boss.core_until else ("过载阶段" if boss.phase==2 else boss.motif)
			boss_caption.text="%s    ·    剩余 %d    ·    需 %.0f 伤害 / 秒"%[hint,ceili(boss.hp),boss.hp/maxf(.1,remaining)]
			return
		boss_title.text=str(PLANETS.planet(game.active_planet).bossname)+"  /  "+str(PLANETS.planet(game.active_planet).machine_type)
		boss_caption.text="巨型机械接近 · 武器启动中" if game.music.timeline<float(boss.get("entry_until",-1.)) else ("核心暴露 ×1.5 / 炮塔剩余%d"%game.BOSS_SCORE.live_nodes(game,boss) if game.music.timeline<float(boss.get("core_until",-1.)) else str(boss.get("motif","装甲核心"))+" / 拆炮塔削减8%核心")
func section_title(content: VBoxContainer,text_value: String,subtitle: String="") -> void:
	content.add_child(label(text_value,30))
	if not subtitle.is_empty(): content.add_child(label(subtitle,17,UI.MUTED))
func reward_screen() -> void:
	if game.endless_run and game.finale_pending:
		game.endless_market.draw_finale(self,game)
		return
	if game.endless_run and game.endless_market.opened:
		game.endless_market.draw_shop(self,game)
		return
	if game.endless_run and not game.endless_rewards.offers.is_empty():
		_endless_reward_screen()
		return
	if game.endless_run and not game.reward_taken and not game.rewards.is_empty():
		_endless_boon_screen()
		return
	arsenal_screen("shop")

func _endless_boon_screen() -> void:
	var view=get_viewport().get_visible_rect().size
	var content=panel(minf(1080.,view.x-32.),minf(480.,view.y-32.))
	content.name="EndlessBoonChoices"
	var top=HBoxContainer.new()
	content.add_child(top)
	var heading=label("第 %d 波  ·  选择一项强化"%game.wave,26)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	top.add_child(label("生命 %.1f / %d     ✦ %d"%[game.health,game.loadout.max_health,game.dust],18,UI.GOLD))
	var cards=HBoxContainer.new()
	cards.add_theme_constant_override("separation",14)
	cards.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_child(cards)
	for i in game.rewards.size():
		var entry: Dictionary=game.rewards[i]
		var card=Button.new()
		card.name="WaveBoon_%d"%i
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		style_button(card,entry.color)
		card.pressed.connect(game.choose_boon.bind(i))
		cards.add_child(card)
		var parts=VBoxContainer.new()
		card.add_child(parts)
		parts.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,15)
		parts.mouse_filter=Control.MOUSE_FILTER_IGNORE
		parts.alignment=BoxContainer.ALIGNMENT_CENTER
		parts.add_theme_constant_override("separation",8)
		var group=str(entry.tag)
		if entry.temporary:group+="    ·    仅下一波"
		elif entry.limit>0:group+="    ·    %d / %d 层"%[entry.count,entry.limit]
		var category=label(group,15,entry.color)
		category.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		parts.add_child(category)
		var icon=preload("res://scripts/endless_reward_icon.gd").new()
		icon.custom_minimum_size=Vector2(76.,76.)
		icon.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		icon.configure(entry.icon,entry.color)
		parts.add_child(icon)
		for line in [[entry.title,23,UI.TEXT],[entry.detail,17,entry.color],[entry.before+"   →   "+entry.after,24,UI.TEXT],[entry.note,15,UI.MUTED]]:
			var caption=label(line[0],line[1],line[2])
			caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			parts.add_child(caption)
	var bottom=HBoxContainer.new()
	content.add_child(bottom)
	var hint=label("选好后进入补给站    ·    本波补给 +%d 星屑"%game.wave_supply,16,UI.MUTED)
	hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bottom.add_child(hint)
	var redraw=button("本波已换选" if game.boon_redrawn else "免费换一组  ·  1 次",game.redraw_endless_boons,UI.CYAN,44)
	redraw.name="RedrawBoons"
	redraw.disabled=game.boon_redrawn
	bottom.add_child(redraw)

func _endless_reward_screen() -> void:
	var view=get_viewport().get_visible_rect().size
	var content=panel(minf(1080.,view.x-30.),398.)
	content.name="EndlessRewardChoices"
	var mythic=game.wave%6==0
	var color=UI.GOLD if mythic else Color("82ead7")
	var subtitle="领取后进入补给站 · 本局生效"
	if mythic and not game.endless_rewards.mythic.is_empty():
		subtitle="保留或替换当前装备 · 同时激活一件"
	section_title(content,"第 %d 波 · %s"%[game.wave,"神级装备" if mythic else "无尽增益"],subtitle)
	var cards=HBoxContainer.new()
	cards.add_theme_constant_override("separation",14)
	cards.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.add_child(cards)
	var icon_script=preload("res://scripts/endless_reward_icon.gd")
	for index in range(game.endless_rewards.offers.size()):
		var id: String=game.endless_rewards.offers[index]
		var card=Button.new()
		card.name="EndlessReward%d"%index
		card.custom_minimum_size.y=253.
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		card.tooltip_text=game.ENDLESS_REWARDS.description(id)
		style_button(card,color)
		card.pressed.connect(game.choose_endless_reward.bind(index))
		cards.add_child(card)
		var margin=MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.mouse_filter=Control.MOUSE_FILTER_IGNORE
		for side in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+side,15)
		card.add_child(margin)
		var parts=VBoxContainer.new()
		parts.mouse_filter=Control.MOUSE_FILTER_IGNORE
		parts.add_theme_constant_override("separation",6)
		margin.add_child(parts)
		var icon=icon_script.new()
		icon.custom_minimum_size=Vector2(94.,90.)
		icon.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		icon.configure(id,color,mythic)
		parts.add_child(icon)
		var title_label=label(game.ENDLESS_REWARDS.title(id),23,color)
		title_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		parts.add_child(title_label)
		var detail=label(game.ENDLESS_REWARDS.description(id),16,UI.TEXT)
		detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		detail.size_flags_vertical=Control.SIZE_EXPAND_FILL
		detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		parts.add_child(detail)
		var action=label("保留 →" if id==game.endless_rewards.mythic else "选择 →",16,color)
		action.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		parts.add_child(action)

func doctrine_screen() -> void:
	pass

func editor_screen() -> void:
	arsenal_screen("editor")
func pause_screen() -> void:
	var content=panel(590,365); section_title(content,"暂停")
	content.add_child(button("继续飞行",game.pause_game)); content.add_child(button("设置",game.show_settings,Color("9badc4")))
	content.add_child(button("返回作曲工坊" if game.free_music_run else "返回主菜单",game.return_to_composer if game.free_music_run else game.return_title,Color("e1a2a9")))
func update_binding_labels(prompt: String="等待按键…") -> void:
	for action in binding_buttons:
		var control: Button=binding_buttons[action]
		control.text=prompt if game.binding_capture==action else control.get_meta("caption")+"  "+game.binding_name(action)

func settings_screen() -> void:
	var view=get_viewport().get_visible_rect().size; var height=minf(860.,view.y-48.)
	var shell=panel(minf(820.,view.x-48.),height)
	var scroll=ScrollContainer.new(); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; scroll.custom_minimum_size.y=height-104.; shell.add_child(scroll)
	var content=VBoxContainer.new(); content.size_flags_horizontal=Control.SIZE_EXPAND_FILL; content.add_theme_constant_override("separation",12); scroll.add_child(content)
	section_title(content,"设置")
	content.add_child(label("声音",22,UI.GOLD))
	content.add_child(label("即时生效并自动保存 · 调至0%即可静音",16,UI.MUTED))
	for item in game.AUDIO.CONTROLS:
		var row=HBoxContainer.new(); row.custom_minimum_size.y=40; row.add_theme_constant_override("separation",14); content.add_child(row)
		var caption=label(item[1],18); caption.custom_minimum_size.x=190; row.add_child(caption)
		var slider=HSlider.new(); slider.name="Volume_"+str(item[0]); slider.min_value=0.; slider.max_value=1.; slider.step=.01
		slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL; slider.custom_minimum_size=Vector2(200,36); slider.value=float(game.settings[item[0]]); slider.tooltip_text=item[2]; row.add_child(slider)
		var percent=label("%d%%"%roundi(float(slider.value)*100.),18); percent.name="Percent_"+str(item[0]); percent.custom_minimum_size.x=56; percent.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT; row.add_child(percent)
		slider.value_changed.connect(func(value): percent.text="%d%%"%roundi(value*100.); game.set_audio_volume(str(item[0]),value))
	var mix_row=HBoxContainer.new(); mix_row.add_theme_constant_override("separation",8); content.add_child(mix_row)
	var preset=button("音乐优先混音",game.apply_combat_mix,Color("8ecbc4"),36); preset.name="RecommendedCombatMix"; mix_row.add_child(preset)
	var restore=button("恢复切换前音量",game.restore_previous_mix,Color("9badc4"),36); restore.name="RestorePreviousMix"; restore.disabled=not (game.settings.get("audio_mix_backup",{}) is Dictionary) or game.settings.get("audio_mix_backup",{}).is_empty(); mix_row.add_child(restore)
	mix_row.add_child(button("默认音量",game.reset_audio_volumes,Color("9badc4"),36))
	content.add_child(label("节拍校准",22,UI.GOLD))
	var offset_label=label("琴块时间偏移  %+.0f ms"%float(game.settings.get("rhythm_offset_ms",0.)),18);content.add_child(offset_label)
	var offset=HSlider.new();offset.name="RhythmOffset";offset.min_value=-150.;offset.max_value=150.;offset.step=5.;offset.value=float(game.settings.get("rhythm_offset_ms",0.))
	offset.value_changed.connect(func(value):offset_label.text="琴块时间偏移  %+.0f ms"%value;game.set_rhythm_offset(value));content.add_child(offset)
	content.add_child(label("正值延后 · 负值提前",15,UI.MUTED))
	var scoring_help=label("长音头按准得 100／80／40 分。按住经过每颗菱形得 100 分，保持到尾环得 100 分。提前松手会保留已得分，整条完成计一次连击。\n\n八颗星球都按三轨每 6 秒的合计成绩决定下段弹量。首段 100%，每段最多下降 30 个百分点，最低 50%。例如当前 70%，这段准确率 80%，下段为 64%。Perfect 连击奖励另计，最高 120%。",16)
	scoring_help.name="RhythmScoringHelp"
	var drive=game.overdrive
	scoring_help.text+="\n\n音乐爆发需要 %d 格能量。每个 Perfect 加 1 格，每连续 %d 个再加 1 格。长按只按整条判定蓄能。蓄满后按音乐爆发键或点击能量条，%d 秒内齐射伤害提高 %d%%，期间暂停蓄能。"%[drive.CAPACITY,drive.CHAIN_STEP,drive.DURATION,game.overdrive_bonus_percent()]
	scoring_help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	scoring_help.hide()
	var rules=Button.new()
	rules.text="长按计分、弹量与音乐爆发"
	rules.toggle_mode=true
	rules.custom_minimum_size.y=36
	style_button(rules,UI.MUTED)
	rules.toggled.connect(scoring_help.set_visible)
	content.add_child(rules)
	content.add_child(scoring_help)
	content.add_child(label("画面与操作",22,UI.GOLD))
	var motion_label=label("背景节奏强度",19); content.add_child(motion_label)
	var motion=HSlider.new(); motion.min_value=0.; motion.max_value=1.; motion.step=.05; motion.value=float(game.settings.background_motion)
	motion.value_changed.connect(func(value): game.settings.background_motion=value); content.add_child(motion)
	var scale_label=label("文字大小",19); content.add_child(scale_label)
	var scale_slider=HSlider.new(); scale_slider.min_value=.85; scale_slider.max_value=1.20; scale_slider.step=.05; scale_slider.value=float(game.settings.text_scale)
	scale_slider.value_changed.connect(func(value): game.settings.text_scale=value; scale_label.text="文字大小 %d%%"%int(value*100)); content.add_child(scale_slider)
	var dynamic=CheckButton.new(); dynamic.text="低刺激混音"; dynamic.button_pressed=bool(game.settings.low_dynamic)
	dynamic.toggled.connect(func(value): game.settings.low_dynamic=value; game.apply_audio()); content.add_child(dynamic)
	var aiming=OptionButton.new(); aiming.add_item("自动瞄准 最近目标"); aiming.add_item("移动朝向"); aiming.add_item("固定前向")
	aiming.select(int(game.settings.aim_mode)); aiming.item_selected.connect(func(index): game.settings.aim_mode=index); content.add_child(aiming)
	content.add_child(label("操作映射 点击后按新按键 Esc取消",18))
	for action in ["left","right","up","down","dash","overdrive","rhythm_a","rhythm_b","rhythm_c","interact","editor","pause"]:
		var caption={"left":"左移","right":"右移","up":"上移","down":"下移","dash":"冲刺","overdrive":"音乐爆发","rhythm_a":"音乐键1（J）","rhythm_b":"音乐键2（K）","rhythm_c":"音乐键3（L）","interact":"进入补给站","editor":"音序工坊","pause":"暂停"}[action]
		var control=button("",game.capture_binding.bind(action),Color("9abacf"),36)
		control.set_meta("caption",caption)
		binding_buttons[action]=control
		content.add_child(control)
	update_binding_labels()
	content.add_child(button("补看操作教学",func():game.replay_tutorial(); game.close_settings(),Color("a9cdd8"),36))
	content.add_child(label("星球背景画质",19))
	var quality=OptionButton.new(); quality.name="BackdropQuality"; quality.custom_minimum_size.y=42
	for entry in ["轻量 · 色块与轨道","标准 · 城市光路","精细 · 光路与信标"]: quality.add_item(entry)
	quality.select(int(game.settings.get("background_quality",2))); quality.item_selected.connect(game.set_background_quality); content.add_child(quality)
	var exposure_label=label("背景亮度  %d%%"%int(float(game.settings.get("background_exposure",.9))*100),19); content.add_child(exposure_label)
	var exposure=HSlider.new(); exposure.name="BackdropExposure"; exposure.min_value=.35; exposure.max_value=1.25; exposure.step=.05; exposure.value=float(game.settings.get("background_exposure",.9))
	exposure.value_changed.connect(func(value):game.set_background_exposure(value); exposure_label.text="背景亮度  %d%%"%int(value*100)); content.add_child(exposure)
	var particles=button("粒子密度：精简" if game.settings.reduced_fx else "粒子密度：标准",func():pass,Color("91b3c2"),40)
	particles.toggle_mode=true; particles.button_pressed=game.settings.reduced_fx
	particles.toggled.connect(func(value):game.settings.reduced_fx=value; particles.text="粒子密度：精简" if value else "粒子密度：标准"; game.apply_audio()); content.add_child(particles)
	var fullscreen=button("显示：全屏" if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else "显示：窗口",func():pass,Color("91b3c2"),40)
	fullscreen.toggle_mode=true; fullscreen.button_pressed=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen.toggled.connect(func(value):game.settings.fullscreen=value; fullscreen.text="显示：全屏" if value else "显示：窗口"; DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED)); content.add_child(fullscreen)
	content.add_child(label("字体：Oxanium / JetBrains Mono · SIL OFL 1.1",14,UI.QUIET))
	var music_credit=RichTextLabel.new(); music_credit.name="MusicAttribution"; music_credit.bbcode_enabled=true; music_credit.fit_content=true; music_credit.custom_minimum_size.y=86.
	music_credit.text=game.PLANET_MUSIC.credits()+"\n[url=https://incompetech.com/music/royalty-free/music.html]Incompetech 曲目[/url] · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]\n[url=https://opengameart.org/users/tricksntraps]Tricks & Traps 曲目[/url] · [url=https://creativecommons.org/publicdomain/zero/1.0/]CC0 1.0[/url]\n菜单音乐：Filaments — Scott Buckley · CC BY 4.0"
	music_credit.add_theme_font_size_override("normal_font_size",14)
	music_credit.meta_clicked.connect(func(url): OS.shell_open(str(url))); content.add_child(music_credit)
	shell.add_child(button("保存并返回",game.close_settings))
func results_screen() -> void:
	preload("res://scripts/run_results.gd").new().build(self)
