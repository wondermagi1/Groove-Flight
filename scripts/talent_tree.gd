extends ColorRect
## Pre-flight workshop. Inspecting a locked node or switching branches never spends points.
const UI=preload("res://scripts/ui_materials.gd")
const TALENTS=preload("res://scripts/flight_talents.gd")
const FLEET=preload("res://scripts/fleet_catalog.gd")
const ICON=preload("res://scripts/talent_icon.gd")
const INKS=[Color("86c9f5"),Color("f5bf76"),Color("b59afa"),Color("79d8b2")]
const STAT_NAMES={"health":"生命上限","armor":"护甲","regen":"每秒回复","speed":"航速","damage_scale":"武器伤害倍率","extra_projectiles":"额外弹丸","crit_chance":"暴击率","crit_damage":"暴击伤害","dash_cooldown":"冲刺冷却","dash_guard_seconds":"冲刺保护","magnet":"拾取范围倍率","luck":"幸运","dock_repair":"进站回复"}
const SHORT_NAMES={"health":"生命","armor":"护甲","regen":"回复","speed":"航速","damage_scale":"伤害","extra_projectiles":"弹丸","crit_chance":"暴击率","crit_damage":"暴伤","dash_cooldown":"冷却","dash_guard_seconds":"保护","magnet":"拾取","luck":"幸运","dock_repair":"维修"}
const PERCENT=["crit_chance","crit_damage","magnet","damage_scale"]
const SECONDS=["dash_cooldown","dash_guard_seconds"]
var game
var branch_index=0
var selected_id="hull"
var tabs: Array[Button]=[]
var buttons={}
var graph: Blueprint
var caption: Label
var title: Label
var description: Label
var condition: Label
var comparison: VBoxContainer
var learn: Button
var refund: Button
var reset: Button
var back: Button
var page: VBoxContainer
var body: BoxContainer
var scroll: ScrollContainer
var left: PanelContainer
var right: PanelContainer
var graph_title: Label
var point_strip: HBoxContainer
var detail_icon: Control
var preview_heading: Label
var overview: Label

class TalentCard extends Button:
	var icon_view: Control
	var title_view: Label
	var stat_view: Label
	var state_view: Label
	var spacing: HBoxContainer

	func mount() -> void:
		var pad=MarginContainer.new()
		pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
		pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pad.add_theme_constant_override("margin_left",9)
		pad.add_theme_constant_override("margin_right",5)
		add_child(pad)
		spacing=HBoxContainer.new()
		spacing.mouse_filter=Control.MOUSE_FILTER_IGNORE
		spacing.add_theme_constant_override("separation",7)
		pad.add_child(spacing)
		icon_view=ICON.new()
		icon_view.mouse_filter=Control.MOUSE_FILTER_IGNORE
		icon_view.custom_minimum_size=Vector2(38.,38.)
		spacing.add_child(icon_view)
		var stack=VBoxContainer.new()
		stack.mouse_filter=Control.MOUSE_FILTER_IGNORE
		stack.alignment=BoxContainer.ALIGNMENT_CENTER
		stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		stack.add_theme_constant_override("separation",1)
		spacing.add_child(stack)
		title_view=_label(stack,16)
		stat_view=_label(stack,12)
		state_view=_label(stack,11)

	func _label(stack: VBoxContainer,points: int) -> Label:
		var mark=Label.new()
		mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
		mark.clip_text=true
		mark.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		mark.add_theme_font_size_override("font_size",points)
		stack.add_child(mark)
		return mark

	func fit(width: float) -> void:
		var narrow=width<155.
		icon_view.custom_minimum_size.x=27. if narrow else 38.
		title_view.add_theme_font_size_override("font_size",13 if narrow else 16)
		stat_view.add_theme_font_size_override("font_size",10 if narrow else 12)
		spacing.add_theme_constant_override("separation",4 if narrow else 7)

class Blueprint extends Control:
	var cells: Array[Button]=[]
	var ink: Color
	var ids: Array=[]
	var learned: Array=[]
	var inspection_path: Array=[]
	var ship: String
	var show_ship=false
	func arrange() -> void:
		if cells.is_empty() or size.x<100.:return
		var columns: Dictionary={}
		var depth=0
		for id in ids:
			var parent=str(TALENTS.node_spec(id).requires)
			var tier=0
			while not parent.is_empty() and parent in ids and tier<ids.size():
				tier+=1
				parent=str(TALENTS.node_spec(parent).requires)
			if not columns.has(tier):columns[tier]=[]
			columns[tier].append(id)
			depth=maxi(depth,tier)
		var width=minf((size.x-16.)/float(depth+1)-14.,218.)
		var height=86.
		var rows=1
		for column in columns.values():rows=maxi(rows,column.size())
		custom_minimum_size.y=maxf(238.,height+float(rows-1)*(height+16.)/.84)
		show_ship=columns[depth].size()==1
		for tier in columns:
			var column: Array=columns[tier]
			var x=8.+float(tier)/maxf(1.,float(depth))*(size.x-width-16.)
			for index in range(column.size()):
				var row=.5 if tier==0 else .16
				if column.size()>1:row=lerpf(.08,.92,float(index)/float(column.size()-1))
				var card: TalentCard=cells[ids.find(column[index])]
				card.fit(width)
				card.size=Vector2(width,height)
				card.position=Vector2(x,row*(size.y-height))
		queue_redraw()
	func _draw() -> void:
		if cells.is_empty():return
		for x in range(12,int(size.x)-4,48):
			for y in range(10,int(size.y)-4,48):draw_circle(Vector2(x,y),1.,Color(ink,.17))
		if show_ship:
			var bay=Vector2(size.x*.87,size.y*.79)
			var radius=clampf(size.y*.09,17.,34.)
			for side in range(4):
				draw_arc(bay,radius+9.,PI*.5*side,PI*.5*side+.65,12,Color(ink,.44),1.,true)
			preload("res://scripts/fleet_art.gd").draw_ship(self,bay,radius,-PI*.5,ship)
		for i in range(ids.size()):
			var parent_index=ids.find(str(TALENTS.node_spec(ids[i]).requires))
			if parent_index<0:continue
			var parent=cells[parent_index].get_rect()
			var child=cells[i].get_rect()
			var a=Vector2(parent.end.x,parent.get_center().y)
			var b=Vector2(child.position.x,child.get_center().y)
			var half=lerpf(a.x,b.x,lerpf(.24,.76,a.y/maxf(1.,size.y)))
			var inspecting=ids[i] in inspection_path
			var learned_edge=ids[i] in learned
			var wire=Color(ink.lerp(Color.WHITE,.32) if inspecting else ink,1. if inspecting else (.85 if learned_edge else (.56 if ids[parent_index] in learned else .33)))
			var bend=minf(6.,minf(absf(b.y-a.y)*.5,minf(half-a.x,b.x-half)))
			var direction=signf(b.y-a.y)
			var path=PackedVector2Array([a,Vector2(half-bend,a.y),Vector2(half,a.y+bend*direction),Vector2(half,b.y-bend*direction),Vector2(half+bend,b.y),b]) if bend>0. else PackedVector2Array([a,b])
			if inspecting or learned_edge:
				draw_polyline(path,wire,2.8 if inspecting else 2.,true)
			else:
				for part in range(1,path.size()):
					if path[part-1].distance_to(path[part])>1.:
						draw_dashed_line(path[part-1],path[part],wire,1.4,5.,true,true)
			draw_circle(b,3.5,wire)

func heading(value: String,points: int,tint: Color=UI.TEXT) -> Label:
	var node=Label.new()
	node.text=value
	node.add_theme_color_override("font_color",tint)
	node.add_theme_font_size_override("font_size",points)
	UI.typography(node,points)
	return node

func action(value: String,ink: Color,callback: Callable) -> Button:
	var node=Button.new()
	node.text=value
	node.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	UI.button(node,ink,10)
	node.pressed.connect(callback)
	return node

func card() -> PanelContainer:
	var frame=PanelContainer.new()
	frame.add_theme_stylebox_override("panel",UI.surface(Color("151625"),UI.LINE,8,18))
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return frame

func _ready() -> void:
	name="TalentWorkshop"
	color=Color("0d0e17")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll=ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	page=VBoxContainer.new()
	page.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation",16)
	scroll.add_child(page)
	var header=HBoxContainer.new()
	page.add_child(header)
	var nameplate=heading("舰装天赋",36)
	nameplate.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(nameplate)
	back=action("返回机库" if game.talent_return_state=="hangar" else "返回主界面",UI.MUTED,game.close_talents)
	header.add_child(back)
	var budget=HBoxContainer.new()
	page.add_child(budget)
	caption=heading("",18,UI.GOLD)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	budget.add_child(caption)
	point_strip=HBoxContainer.new()
	point_strip.add_theme_constant_override("separation",5)
	budget.add_child(point_strip)
	for i in range(TALENTS.MAX_POINTS):
		var point=ColorRect.new()
		point.custom_minimum_size=Vector2(10.,5.)
		point.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		point_strip.add_child(point)
	var strip=GridContainer.new()
	strip.name="BranchTabs"
	page.add_child(strip)
	for i in range(TALENTS.BRANCHES.size()):
		var tab=action("",INKS[i],select_branch.bind(i))
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		strip.add_child(tab)
		tabs.append(tab)
	body=BoxContainer.new()
	body.add_theme_constant_override("separation",14)
	page.add_child(body)
	left=card()
	left.size_flags_stretch_ratio=1.75
	body.add_child(left)
	var chart=VBoxContainer.new()
	left.add_child(chart)
	graph_title=heading("",23)
	chart.add_child(graph_title)
	graph=Blueprint.new()
	graph.ship=game.selected_ship
	graph.size_flags_vertical=Control.SIZE_EXPAND_FILL
	graph.custom_minimum_size.y=238.
	chart.add_child(graph)
	graph.resized.connect(graph.arrange)
	overview=heading("",14,UI.MUTED)
	overview.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	chart.add_child(overview)
	right=card()
	body.add_child(right)
	var inspector=VBoxContainer.new()
	inspector.add_theme_constant_override("separation",10)
	right.add_child(inspector)
	var detail_header=HBoxContainer.new()
	detail_header.add_theme_constant_override("separation",10)
	inspector.add_child(detail_header)
	detail_icon=ICON.new()
	detail_icon.custom_minimum_size=Vector2(56.,56.)
	detail_header.add_child(detail_icon)
	title=heading("",26)
	title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	detail_header.add_child(title)
	condition=heading("",16,UI.GOLD)
	condition.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	inspector.add_child(condition)
	description=heading("",17,UI.MUTED)
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	inspector.add_child(description)
	inspector.add_child(HSeparator.new())
	preview_heading=heading("",13,UI.MUTED)
	preview_heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	inspector.add_child(preview_heading)
	comparison=VBoxContainer.new()
	inspector.add_child(comparison)
	var spacer=Control.new()
	spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	inspector.add_child(spacer)
	learn=action("学习 · 1 点",UI.CYAN,_learn)
	inspector.add_child(learn)
	refund=action("退还此节点",UI.MUTED,_refund)
	inspector.add_child(refund)
	var footer=HBoxContainer.new()
	page.add_child(footer)
	var policy=heading("每颗星球首次通关 +1 点  ·  下次出战生效",15,UI.MUTED)
	policy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	policy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	footer.add_child(policy)
	reset=action("免费重置全部",UI.MUTED,_reset)
	footer.add_child(reset)
	resized.connect(_layout)
	select_branch(0)
	_layout()

func _layout() -> void:
	var mx=clampf((size.x-1450.)*.5,24.,320.)
	var my=clampf((size.y-660.)*.27,17.,100.)
	scroll.offset_left=mx
	scroll.offset_right=-mx
	scroll.offset_top=my
	scroll.offset_bottom=-my
	page.get_node("BranchTabs").columns=2 if size.x<780. else 4
	point_strip.visible=size.x>=680.
	body.vertical=size.x<990.
	left.custom_minimum_size.y=294. if body.vertical else clampf(size.y*.48,320.,470.)
	right.custom_minimum_size.x=0. if body.vertical else 348.
	graph.arrange()

func select_branch(index: int) -> void:
	branch_index=index
	var branch=TALENTS.BRANCHES[index]
	selected_id=branch[1]
	for button in graph.cells:
		graph.remove_child(button)
		button.queue_free()
	graph.cells.clear()
	buttons.clear()
	graph.ink=INKS[index]
	graph.ids=branch.slice(1)
	for id in graph.ids:
		var button=TalentCard.new()
		UI.button(button,INKS[index],4)
		button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		button.pressed.connect(select_node.bind(id))
		button.mount()
		graph.add_child(button)
		graph.cells.append(button)
		buttons[id]=button
	graph.arrange()
	refresh()

func select_node(id: String) -> void:
	selected_id=id
	refresh()

func display_value(key: String,amount: float) -> String:
	if key in PERCENT:return scalar(amount*100.)+"%"
	if key in SECONDS:return "%.2f 秒"%amount
	return scalar(amount)

func scalar(amount: float) -> String:
	return str(roundi(amount)) if is_equal_approx(amount,roundf(amount)) else String.num(amount,2)

func display_gain(key: String,amount: float) -> String:
	var sign="−" if amount<0. else "+"
	if key in PERCENT:return sign+scalar(absf(amount)*100.)+"%"
	if key in SECONDS:return sign+"%.2f秒"%absf(amount)
	return sign+scalar(absf(amount))+("/秒" if key=="regen" else "")

func remaining_path(id: String,learned: Array) -> Array[String]:
	var result: Array[String]=[]
	while not id.is_empty() and id not in learned and id not in result:
		result.push_front(id)
		id=str(TALENTS.node_spec(id).requires)
	return result

func refresh() -> void:
	var learned: Array=game.talent_selection
	var budget: int=game.talent_points()
	var free=budget-learned.size()
	var ink: Color=INKS[branch_index]
	var hull: Dictionary=FLEET.ship(game.selected_ship)
	var craft: Dictionary=game.flight_craft()
	caption.text="%s   /   可用 %d 点   ·   已投入 %d / %d 点"%[hull.name,free,learned.size(),budget]
	overview.text="当前舰体    生命 %s   ·   航速 %s   ·   武器伤害 %s   ·   冲刺 %s"%[
		display_value("health",TALENTS.value(craft,"health")),display_value("speed",TALENTS.value(craft,"speed")),
		display_value("damage_scale",TALENTS.value(craft,"damage_scale")),display_value("dash_cooldown",TALENTS.value(craft,"dash_cooldown"))]
	for i in range(point_strip.get_child_count()):
		point_strip.get_child(i).color=ink if i<learned.size() else (UI.GOLD if i<budget else UI.LINE)
	for i in range(tabs.size()):
		var branch=TALENTS.BRANCHES[i]
		var count=0
		for id in branch.slice(1):
			if id in learned:count+=1
		tabs[i].text="%s   %d/%d"%[branch[0],count,branch.size()-1]
		tabs[i].add_theme_stylebox_override("normal",UI.surface(UI.LIFT if i==branch_index else UI.PANEL,INKS[i] if i==branch_index else UI.LINE,5,10))
	graph_title.text=TALENTS.BRANCHES[branch_index][0]
	graph_title.add_theme_color_override("font_color",ink)
	graph.learned=learned
	graph.inspection_path=remaining_path(selected_id,[])
	graph.queue_redraw()
	for id in buttons:
		var row=TALENTS.node_spec(id)
		var owned=id in learned
		var ready=row.requires=="" or row.requires in learned
		var button: TalentCard=buttons[id]
		var tint=ink if ready else ink.lerp(UI.MUTED,.52)
		button.icon_view.configure(id,tint)
		button.title_view.text=str(row.name)
		button.title_view.add_theme_color_override("font_color",UI.TEXT if ready else UI.MUTED)
		var gains: PackedStringArray=[]
		for key in row.stats:gains.append(SHORT_NAMES[key]+" "+display_gain(key,float(row.stats[key])))
		button.stat_view.text="\n".join(gains)
		button.stat_view.add_theme_color_override("font_color",tint)
		button.state_view.text="已装配" if owned else ("可学习 · 1 点" if ready and free>0 else ("点数不足 · 1 点" if ready else "待解锁 · 1 点"))
		button.state_view.add_theme_color_override("font_color",UI.GOLD if owned else UI.MUTED)
		button.tooltip_text="%s\n%s\n%s"%[row.name,button.stat_view.text,button.state_view.text]
		button.add_theme_stylebox_override("normal",UI.surface(UI.LIFT if id==selected_id else UI.PANEL,ink if id==selected_id else Color(ink,.36 if ready else .18),6,5))
	var spec=TALENTS.node_spec(selected_id)
	var owned=selected_id in learned
	var ready=spec.requires=="" or spec.requires in learned
	title.text=spec.name
	title.add_theme_color_override("font_color",ink)
	detail_icon.configure(selected_id,ink)
	condition.text="起始节点" if spec.requires=="" else "前置 · "+str(TALENTS.node_spec(spec.requires).name)
	description.text=spec.detail
	for child in comparison.get_children():
		comparison.remove_child(child)
		child.queue_free()
	var path=remaining_path(selected_id,learned)
	var after=craft if owned else TALENTS.apply(hull,learned+path,learned.size()+path.size())
	var affected: Array=spec.stats.keys()
	for id in path:
		for key in TALENTS.node_spec(id).stats:
			if key not in affected:affected.append(key)
	if owned:
		preview_heading.text="当前舰体 · 节点标称增益"
	elif path.size()>1:
		preview_heading.text="当前 → 点亮前置与本节点（需 %d 点）"%path.size()
	else:
		preview_heading.text="当前 → 学习后（需 1 点）"
	if not owned and path.size()>free:preview_heading.text+=" · 缺 %d 点"%(path.size()-free)
	for key in affected:
		var line=HBoxContainer.new()
		comparison.add_child(line)
		var label=heading(STAT_NAMES[key],16)
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		line.add_child(label)
		var base=TALENTS.value(craft,key)
		var result=TALENTS.value(after,key)
		var value=display_value(key,base)
		value+="   "+display_gain(key,float(spec.stats[key])) if owned else " → "+display_value(key,result)
		if not owned and is_equal_approx(base,result):value+=" · 已封顶"
		var readout=heading(value,16,ink)
		UI.typography(readout,16,"number")
		line.add_child(readout)
	learn.visible=not owned
	learn.text="先学习前置" if not ready else ("点数不足" if free==0 else "学习 · 1 点")
	learn.disabled=not ready or free<=0
	refund.visible=owned
	refund.disabled=not game.can_refund_talent(selected_id)
	refund.text="先退还后续节点" if refund.disabled else "退还 · 1 点"
	reset.disabled=learned.is_empty()

func _learn() -> void:
	if game.choose_talent(selected_id):refresh()
func _refund() -> void:
	if game.refund_talent(selected_id):refresh()
func _reset() -> void:
	game.reset_talents()
	refresh()
