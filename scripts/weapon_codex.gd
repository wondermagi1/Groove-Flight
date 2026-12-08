extends Control
## Visual/mechanical catalogue. Instrument auditions were retired in V56.
const UI=preload("res://scripts/ui_materials.gd")
const DATA=preload("res://scripts/arsenal_catalog.gd")
const ART=preload("res://scripts/item_art.gd")
const LOADOUT=preload("res://scripts/arsenal_loadout.gd")
const CLASSES={"feather_projectile":"羽状实弹","missile_shell":"导弹","energy_orb":"能量弹","orbital_guard":"环绕弹","laser_beam":"激光","electric_arc":"电链","ribbon_wave":"流带","pressure_front":"波面","returning_blade":"回旋刃"}
var game
var selected_id="pulse"
var cards: VBoxContainer
var charge_filter: OptionButton
var class_filter: OptionButton
var detail: VBoxContainer
var frame: PanelContainer
var cards_group: ButtonGroup
func text(value: String,points: int=17,color: Color=UI.TEXT) -> Label:
	var label=Label.new();label.text=value;UI.typography(label,points);label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.add_theme_font_size_override("font_size",points);label.add_theme_color_override("font_color",color);return label
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);theme=UI.theme(17);z_index=20
	var dim=ColorRect.new();dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);dim.color=Color(0,0,0,.88);add_child(dim)
	frame=PanelContainer.new();frame.name="WeaponCodexFrame";frame.add_theme_stylebox_override("panel",UI.surface(UI.INK,UI.LINE,12,20));add_child(frame)
	var column=VBoxContainer.new();column.add_theme_constant_override("separation",12);frame.add_child(column)
	var header=HBoxContainer.new();column.add_child(header)
	var title=text("武器图鉴",28);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;header.add_child(title)
	var close=Button.new();close.name="WeaponCodexClose";close.text="关闭 / ESC";UI.button(close,UI.GOLD);close.pressed.connect(queue_free);header.add_child(close)
	var body=HBoxContainer.new();body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",20);column.add_child(body)
	var left=VBoxContainer.new();left.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_child(left)
	var filters=HBoxContainer.new();left.add_child(filters)
	charge_filter=OptionButton.new();charge_filter.add_item("全部充能",0)
	for charge in [1,2,3,4,6,8]:charge_filter.add_item("%d轮"%charge,charge)
	class_filter=OptionButton.new();class_filter.add_item("全部弹道")
	for key in CLASSES:class_filter.add_item(CLASSES[key])
	for control in [charge_filter,class_filter]:control.size_flags_horizontal=Control.SIZE_EXPAND_FILL;control.item_selected.connect(refresh_cards);filters.add_child(control)
	var scroll=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;left.add_child(scroll)
	cards=VBoxContainer.new();cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(cards)
	var right=ScrollContainer.new();right.size_flags_horizontal=Control.SIZE_EXPAND_FILL;right.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;body.add_child(right)
	detail=VBoxContainer.new();detail.add_theme_constant_override("separation",16);detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL;right.add_child(detail)
	refresh_cards()
func _process(_delta: float) -> void:
	_layout()
func _layout() -> void:
	var view=get_viewport_rect().size;frame.position=Vector2(24,24);frame.size=view-Vector2(48,48)
func refresh_cards(_index: int=0) -> void:
	for child in cards.get_children():cards.remove_child(child);child.queue_free()
	cards_group=ButtonGroup.new()
	var visible_ids: Array[String]=[]
	for row in DATA.playable_weapons():
		if charge_filter.get_selected_id()>0 and int(row.charge)!=charge_filter.get_selected_id():continue
		if class_filter.selected>0 and str(row.visual_class)!=str(CLASSES.keys()[class_filter.selected-1]):continue
		var id=str(row.id)
		visible_ids.append(id)
		var button=Button.new();button.name="CodexCard_"+id;button.text="%s  /  %s  /  %d轮"%[row.name,CLASSES.get(str(row.visual_class),"弹幕"),row.charge];button.custom_minimum_size.y=52;button.alignment=HORIZONTAL_ALIGNMENT_LEFT;UI.button(button,Color(row.color));button.toggle_mode=true;button.button_group=cards_group;button.pressed.connect(select_weapon.bind(id));cards.add_child(button)
	if visible_ids.is_empty():
		selected_id=""
		_reset_detail()
		detail.add_child(text("此分类没有对应武器",18,UI.MUTED))
	else:select_weapon(selected_id if selected_id in visible_ids else visible_ids[0])

func _reset_detail() -> void:
	for child in detail.get_children():detail.remove_child(child);child.queue_free()

func select_weapon(id: String) -> void:
	var row=DATA.item(id)
	if str(row.get("category",""))!="weapon" or not DATA.is_item_available(id):return
	selected_id=id
	var button=cards.get_node_or_null("CodexCard_"+id) as Button
	if button!=null:button.set_pressed_no_signal(true)
	_reset_detail()
	detail.add_child(text(str(row.name),29,Color(row.color)))
	var art=WeaponArt.new();art.item_id=id;art.custom_minimum_size=Vector2(0,100);detail.add_child(art)
	detail.add_child(text("%s · %s · 占%d格"%[CLASSES[str(row.visual_class)],DATA.quality_name(row),row.width],19,UI.GOLD))
	detail.add_child(text("充能 %d轮（%.1f秒） · %s"%[row.charge,row.charge*LOADOUT.SEQUENCE_LOOP_SECONDS,DATA.weapon_range_text(row)],18))
	var unit=DATA.weapon_unit(row)
	var growth=DATA.GROWTH.calculate(row,{})
	detail.add_child(text("基础伤害 %.1f · 基础 %d%s · %s成长"%[float(row.damage),int(row.count),unit,DATA.GROWTH.ATTR_NAMES[str(row.attr)]],18))
	detail.add_child(text("含初始品质 %d%s · 单次上限 %d%s"%[int(growth.count),unit,int(growth.cap),unit],15,UI.MUTED))
	var more=Button.new();more.name="WeaponMechanics";more.text="机制详情";UI.button(more,UI.MUTED);detail.add_child(more)
	var description=text(DATA.weapon_description(row),16);description.visible=false;description.name="WeaponMechanicsDetail";detail.add_child(description)
	more.pressed.connect(func():description.visible=not description.visible;more.text="收起" if description.visible else "机制详情")
class WeaponArt:
	extends Control
	var item_id="pulse"
	func _draw() -> void:ART.draw_item(self,Rect2(Vector2(8,8),size-Vector2(16,16)),item_id,1,.18)
