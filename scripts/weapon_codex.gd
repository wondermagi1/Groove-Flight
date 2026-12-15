extends Control
## The catalogue and flight record share one modal, so switching pages does not
## resume a suspended run or rebuild the weapon selection.
const UI=preload("res://scripts/ui_materials.gd")
const DATA=preload("res://scripts/arsenal_catalog.gd")
const ART=preload("res://scripts/item_art.gd")
const LOADOUT=preload("res://scripts/arsenal_loadout.gd")
const CLASSES={"feather_projectile":"羽状实弹","missile_shell":"导弹","energy_orb":"能量弹","orbital_guard":"环绕弹","laser_beam":"激光","electric_arc":"电链","ribbon_wave":"流带","pressure_front":"波面","returning_blade":"回旋刃"}
const PREVIEW_POINTS=[0,5,10,20,40]
var game
var selected_id="pulse"
var cards: VBoxContainer
var charge_filter: OptionButton
var class_filter: OptionButton
var usage_filter: OptionButton
var search: LineEdit
var detail: VBoxContainer
var frame: PanelContainer
var cards_group: ButtonGroup
var _column: VBoxContainer
var _body: HBoxContainer
var _left: ScrollContainer
var _right: ScrollContainer
var _weapons_tab: Button
var _achievements_tab: Button
var _achievements_view: Control
var _matches: Label
var _points: int=0
var _scale: float=1.

func text(value: String,points: int=17,color: Color=UI.TEXT) -> Label:
	var label=Label.new()
	label.text=value
	UI.typography(label,points)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",roundi(points*_scale))
	label.add_theme_color_override("font_color",color)
	return label

func _button(id: String,caption: String,action: Callable,ink: Color=UI.MUTED) -> Button:
	var button=Button.new()
	button.name=id
	button.text=caption
	button.pressed.connect(action)
	UI.button(button,ink,9)
	return button

func _tab(id: String,caption: String,action: Callable,group: ButtonGroup) -> Button:
	var tab=_button(id,caption,action)
	tab.toggle_mode=true
	tab.button_group=group
	tab.add_theme_font_size_override("font_size",roundi(22*_scale))
	UI.typography(tab,24)
	tab.add_theme_color_override("font_color",UI.MUTED)
	tab.add_theme_color_override("font_pressed_color",UI.CYAN)
	for state in ["normal","pressed","hover","hover_pressed"]:
		var active=state in ["pressed","hover_pressed"]
		var style=UI.surface(UI.PANEL if state.begins_with("hover") else Color.TRANSPARENT,UI.CYAN,0,9)
		style.set_border_width_all(0)
		if active:style.border_width_bottom=3
		tab.add_theme_stylebox_override(state,style)
	return tab

func _ready() -> void:
	_scale=clampf(float(game.settings.text_scale),.85,1.2)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme=UI.theme(roundi(16*_scale))
	z_index=20
	var dim=ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color=Color(UI.INK,.9)
	add_child(dim)
	frame=PanelContainer.new()
	frame.name="WeaponCodexFrame"
	frame.add_theme_stylebox_override("panel",UI.surface(UI.INK,UI.LINE,5,18))
	add_child(frame)
	_column=VBoxContainer.new()
	_column.add_theme_constant_override("separation",14)
	frame.add_child(_column)
	var header=HBoxContainer.new()
	header.add_theme_constant_override("separation",18)
	_column.add_child(header)
	var tabs=ButtonGroup.new()
	_weapons_tab=_tab("CodexWeapons","武器图鉴",show_weapons,tabs)
	_weapons_tab.button_pressed=true
	header.add_child(_weapons_tab)
	var record=game.achievements
	_achievements_tab=_tab("CodexAchievements","飞行成就    %d / %d"%[record.unlocked.size(),record.total_count()],show_achievements,tabs)
	header.add_child(_achievements_tab)
	var spacer=Control.new()
	spacer.size_flags_horizontal=SIZE_EXPAND_FILL
	header.add_child(spacer)
	header.add_child(_button("WeaponCodexClose","关闭  /  ESC",queue_free,UI.GOLD))
	_body=HBoxContainer.new()
	_body.size_flags_vertical=SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation",20)
	_column.add_child(_body)
	_build_index()
	_right=_scroll()
	_right.size_flags_horizontal=SIZE_EXPAND_FILL
	_right.size_flags_stretch_ratio=1.42
	_body.add_child(_right)
	detail=VBoxContainer.new()
	detail.size_flags_horizontal=SIZE_EXPAND_FILL
	_right.add_child(detail)
	_layout()
	refresh_cards()

func _layout() -> void:
	var view=get_viewport_rect().size
	var margin=Vector2(20,20)
	frame.position=margin
	frame.size=view-margin*2.
	detail.add_theme_constant_override("separation",clampi(roundi((view.y-540.)/20.),8,20))
	if detail.has_node("CodexHero"):detail.get_node("CodexHero").custom_minimum_size.y=_hero_height()

func _hero_height() -> float:
	var view=get_viewport_rect().size
	return clampf(view.y*.4-160.,108.*_scale,minf(view.x*.14,248.))

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode==KEY_ESCAPE or event.physical_keycode==KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		queue_free()

func show_achievements() -> void:
	if search.has_focus():search.release_focus()
	_body.hide()
	_achievements_tab.button_pressed=true
	if not is_instance_valid(_achievements_view):
		var view=load("res://scripts/achievement_view.gd").new()
		view.game=game
		_achievements_view=view
		_column.add_child(view)
	_achievements_view.show()

func show_weapons() -> void:
	if is_instance_valid(_achievements_view):_achievements_view.hide()
	_weapons_tab.button_pressed=true
	_body.show()

func _scroll() -> ScrollContainer:
	var scroll=ScrollContainer.new()
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	return scroll

func _build_index() -> void:
	var index=VBoxContainer.new()
	index.size_flags_horizontal=SIZE_EXPAND_FILL
	index.add_theme_constant_override("separation",9)
	_body.add_child(index)
	var line=HBoxContainer.new()
	index.add_child(line)
	search=LineEdit.new()
	search.name="CodexSearch"
	search.placeholder_text="搜索名称、属性或 ID"
	search.clear_button_enabled=true
	search.size_flags_horizontal=SIZE_EXPAND_FILL
	search.text_changed.connect(func(_query):refresh_cards())
	line.add_child(search)
	line.add_child(_button("CodexReset","重置筛选",clear_filters))
	var filters=HBoxContainer.new()
	index.add_child(filters)
	charge_filter=OptionButton.new()
	charge_filter.add_item("全部充能",0)
	for charge in [1,2,3,4,6,8]:charge_filter.add_item("%d 轮"%charge,charge)
	class_filter=OptionButton.new()
	class_filter.add_item("全部弹道")
	for key in CLASSES:class_filter.add_item(CLASSES[key])
	usage_filter=OptionButton.new()
	for status in ["全部记录","已实战","未实战"]:usage_filter.add_item(status)
	for control in [class_filter,charge_filter,usage_filter]:
		control.size_flags_horizontal=SIZE_EXPAND_FILL
		control.item_selected.connect(refresh_cards)
		filters.add_child(control)
	_matches=text("",15,UI.MUTED)
	index.add_child(_matches)
	_left=_scroll()
	index.add_child(_left)
	cards=VBoxContainer.new()
	cards.size_flags_horizontal=SIZE_EXPAND_FILL
	cards.add_theme_constant_override("separation",5)
	_left.add_child(cards)

func clear_filters() -> void:
	search.text=""
	for control in [charge_filter,class_filter,usage_filter]:control.select(0)
	refresh_cards()

func _clear(container: Control) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func refresh_cards(_index: int=0) -> void:
	_clear(cards)
	cards_group=ButtonGroup.new()
	var query=search.text.strip_edges().to_lower()
	var visible_ids: Array[String]=[]
	var rows=DATA.playable_weapons()
	var tried=0
	for row in rows:
		var id=str(row.id)
		var used: bool=game.achievements.used.has(id)
		if used:tried+=1
		if usage_filter.selected>0 and used!=(usage_filter.selected==1):continue
		if charge_filter.get_selected_id()>0 and int(row.charge)!=charge_filter.get_selected_id():continue
		if class_filter.selected>0 and str(row.visual_class)!=str(CLASSES.keys()[class_filter.selected-1]):continue
		var keywords="%s %s %s %s"%[row.name,id,CLASSES[row.visual_class],DATA.GROWTH.ATTR_NAMES[row.attr]]
		if not query.is_empty() and not keywords.to_lower().contains(query):continue
		visible_ids.append(id)
		var button=WeaponCard.new()
		button.name="CodexCard_"+id
		button.row=row
		button.used=used
		button.factor=_scale
		button.custom_minimum_size.y=maxf(64.,62.*_scale)
		button.toggle_mode=true
		button.button_group=cards_group
		button.tooltip_text="%s    %s"%[row.name,id]
		UI.button(button,Color(row.color),3)
		button.pressed.connect(select_weapon.bind(id))
		cards.add_child(button)
	_matches.text="显示 %d / %d 件    ·    已实战 %d 件（造成过伤害）"%[visible_ids.size(),rows.size(),tried]
	if visible_ids.is_empty():
		selected_id=""
		_clear(detail)
		detail.add_child(text("没有符合条件的武器",23))
		detail.add_child(text("换个关键词，或重置弹道、充能和实战记录筛选。",16,UI.MUTED))
		var reset=_button("CodexClearEmpty","查看全部武器",clear_filters,UI.CYAN)
		reset.size_flags_horizontal=SIZE_SHRINK_BEGIN
		detail.add_child(reset)
	else:
		select_weapon(selected_id if selected_id in visible_ids else visible_ids[0])
		_reveal_selection.call_deferred()

func _reveal_selection() -> void:
	var button=cards.get_node_or_null("CodexCard_"+selected_id)
	if button!=null:_left.ensure_control_visible(button)

func select_weapon(id: String) -> void:
	var row=DATA.item(id)
	if str(row.get("category",""))!="weapon" or not DATA.is_item_available(id):return
	selected_id=id
	var button=cards.get_node_or_null("CodexCard_"+id) as Button
	if button!=null:button.button_pressed=true
	_clear(detail)
	_right.scroll_vertical=0
	var hero=WeaponArt.new()
	hero.name="CodexHero"
	hero.row=row
	hero.factor=_scale
	hero.custom_minimum_size.y=_hero_height()
	detail.add_child(hero)
	var stats=HBoxContainer.new()
	stats.add_theme_constant_override("separation",12)
	detail.add_child(stats)
	_metric(stats,"基础伤害","%.1f"%float(row.damage))
	_metric(stats,"基础发射","%d %s"%[row.count,DATA.weapon_unit(row)])
	_metric(stats,"充能","%d 轮 · %.1f 秒"%[row.charge,row.charge*LOADOUT.SEQUENCE_LOOP_SECONDS])
	detail.add_child(text(DATA.weapon_range_text(row),16,UI.MUTED))
	detail.add_child(HSeparator.new())
	var heading=HBoxContainer.new()
	detail.add_child(heading)
	var title=text("精炼弹量",20)
	title.size_flags_horizontal=SIZE_EXPAND_FILL
	heading.add_child(title)
	var points=OptionButton.new()
	points.name="CodexPoints"
	var attr=DATA.GROWTH.ATTR_NAMES[str(row.attr)]
	for amount in PREVIEW_POINTS:points.add_item("%s %d 点"%[attr,amount],amount)
	points.select(PREVIEW_POINTS.find(_points))
	heading.add_child(points)
	var growth=VBoxContainer.new()
	growth.name="CodexGrowth"
	growth.add_theme_constant_override("separation",6)
	detail.add_child(growth)
	points.item_selected.connect(func(index):
		_points=PREVIEW_POINTS[index]
		_show_growth(row,growth))
	_show_growth(row,growth)
	detail.add_child(text("同名同级可合并。按 100%% 弹量预览，仅计精炼和%s属性。"%attr,15,UI.MUTED))
	var more=_button("WeaponMechanics","机制详情  +",_toggle_description,UI.CYAN)
	detail.add_child(more)
	var description=text(DATA.weapon_description(row),16)
	description.visible=false
	description.name="WeaponMechanicsDetail"
	detail.add_child(description)

func _toggle_description() -> void:
	var description=detail.get_node("WeaponMechanicsDetail")
	description.visible=not description.visible
	detail.get_node("WeaponMechanics").text="收起机制详情  −" if description.visible else "机制详情  +"
	if description.visible:_scroll_to_description.call_deferred()

func _scroll_to_description() -> void:
	if detail.has_node("WeaponMechanicsDetail"):_right.ensure_control_visible(detail.get_node("WeaponMechanicsDetail"))

func _metric(parent: Control,caption: String,value: String) -> void:
	var column=VBoxContainer.new()
	column.size_flags_horizontal=SIZE_EXPAND_FILL
	column.add_child(text(caption,15,UI.MUTED))
	column.add_child(text(value,21))
	parent.add_child(column)

func _show_growth(row: Dictionary,box: VBoxContainer) -> void:
	_clear(box)
	var stats={str(row.attr):_points}
	var levels=4 if row.get("refinable",true) else 1
	var peak=int(DATA.GROWTH.calculate(row,stats,levels).count)
	for level in range(1,levels+1):
		var growth=DATA.GROWTH.calculate(row,stats,level)
		var color=DATA.quality_color(row,level)
		var line=HBoxContainer.new()
		line.add_theme_constant_override("separation",16)
		box.add_child(line)
		var quality=text("Lv.%d    %s"%[level,DATA.quality_name(row,level)],16,color)
		quality.custom_minimum_size.x=112.*_scale
		line.add_child(quality)
		var bar=ProgressBar.new()
		bar.size_flags_horizontal=SIZE_EXPAND_FILL
		bar.size_flags_vertical=SIZE_SHRINK_CENTER
		bar.custom_minimum_size.y=8.
		bar.show_percentage=false
		bar.max_value=peak
		bar.value=growth.count
		bar.add_theme_stylebox_override("background",UI.surface(UI.PANEL,UI.PANEL,2,0))
		bar.add_theme_stylebox_override("fill",UI.surface(color,color,2,0))
		line.add_child(bar)
		var count=text("%d %s"%[growth.count,DATA.weapon_unit(row)],17,color)
		count.name="CodexGrowth%d"%level
		count.custom_minimum_size.x=112.*_scale
		count.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(count)
		line.tooltip_text=DATA.GROWTH.formula(growth)
	box.add_child(text("单次上限 %d %s"%[DATA.GROWTH.count_limit(row),DATA.weapon_unit(row)],15,UI.GOLD if peak>=DATA.GROWTH.count_limit(row) else UI.MUTED))

class WeaponCard extends Button:
	var row: Dictionary
	var used: bool
	var factor: float

	func _draw() -> void:
		var accent=Color(row.color)
		if button_pressed:draw_rect(Rect2(0.,3.,3.,size.y-6.),accent)
		ART.draw_icon(self,Rect2(8.,3.,74.,size.y-6.),row.id)
		var mid=size.y*.5
		var info="%s    ·    %s成长"%[CLASSES[row.visual_class],DATA.GROWTH.ATTR_NAMES[row.attr]]
		var name_ink=accent if button_pressed else UI.TEXT
		draw_string(UI.role_font("title"),Vector2(88.,mid-2.),row.name,HORIZONTAL_ALIGNMENT_LEFT,size.x-186.,roundi(19*factor),name_ink)
		draw_string(UI.role_font("body"),Vector2(88.,mid+20.*factor),info,HORIZONTAL_ALIGNMENT_LEFT,size.x-186.,roundi(14*factor),UI.MUTED)
		draw_string(UI.role_font("number"),Vector2(0.,mid-2.),"%d 轮"%row.charge,HORIZONTAL_ALIGNMENT_RIGHT,size.x-18.,roundi(16*factor),UI.TEXT)
		if used:draw_string(UI.role_font("body"),Vector2(0.,mid+20.*factor),"已实战",HORIZONTAL_ALIGNMENT_RIGHT,size.x-18.,roundi(14*factor),UI.CYAN)

class WeaponArt extends Control:
	var row: Dictionary
	var factor: float

	func _draw() -> void:
		var accent=Color(row.color)
		draw_rect(Rect2(Vector2.ZERO,size),UI.PANEL)
		var center=Vector2(size.x-size.y*.93,size.y*.5)
		var radius=size.y*.5-8.
		for i in range(3):
			draw_circle(center,radius*(1.-i*.24),Color(accent,.04))
		draw_arc(center,radius,0.,TAU,64,Color(accent,.27),1.2,true)
		for i in 4:
			var start=i*PI*.5-.15
			draw_arc(center,radius+3.,start,start+.3,9,Color(accent,.7),2.,true)
		var half=Vector2(size.y*.78,size.y*.47)
		ART.draw_icon(self,Rect2(center-half,half*2.),row.id)
		var width=center.x-half.x-30.
		draw_string(UI.role_font("number"),Vector2(20.,size.y*.25),str(row.id).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,width,roundi(14*factor),UI.MUTED)
		draw_string(UI.role_font("title"),Vector2(20.,size.y*.56),row.name,HORIZONTAL_ALIGNMENT_LEFT,width,roundi(29*factor),accent)
		var tags="%s    ·    %s    ·    占 %d 格"%[CLASSES[row.visual_class],DATA.quality_name(row),row.width]
		draw_string(UI.role_font("body"),Vector2(20.,size.y*.82),tags,HORIZONTAL_ALIGNMENT_LEFT,width,roundi(16*factor),UI.TEXT)
