extends VBoxContainer
## The codex owns this page. Filtering never modifies the underlying record.
const UI=preload("res://scripts/ui_materials.gd")
const BOOK=preload("res://scripts/flight_achievements.gd")
const COLORS={"rhythm":UI.CYAN,"expedition":Color("9de2be"),"endless":Color("b6a1f4"),"weapons":Color("f399ac")}
const GAP=10
var game
var group=""
var filters={}
var pending: Button
var scroll: ScrollContainer
var grid: GridContainer
var empty: Label
var scale_text=1.

class Badge extends Control:
	var group: String
	var tint: Color
	var achieved: bool
	var rank: int

	func _draw() -> void:
		var c=size*.5-Vector2(0,3)
		var color=UI.GOLD if achieved else tint
		var edge=PackedVector2Array()
		for i in 6:edge.append(c+Vector2.from_angle(i*TAU/6.-PI*.5)*30.)
		draw_colored_polygon(edge,Color(color,.14 if achieved else .055))
		edge.append(edge[0])
		draw_polyline(edge,Color(color,.94 if achieved else .36),1.6,true)
		for side in [-1,1]:
			var mid=c+Vector2(side*30.,0)
			draw_line(mid-Vector2(0,8),mid+Vector2(0,8),Color(color,.65),1.5,true)
		# One, two or three diamonds distinguish the entries within each set.
		for i in rank:
			var p=c+Vector2((i-(rank-1)*.5)*9.,24.)
			draw_colored_polygon(PackedVector2Array([p+Vector2.UP*3.,p+Vector2.RIGHT*3.,p+Vector2.DOWN*3.,p+Vector2.LEFT*3.]),color)
		match group:
			"rhythm":
				for i in 5:
					var p=c+Vector2((i-2)*6.,0.)
					var h=Vector2(0.,[4.,10.,15.,7.,4.][i])
					draw_line(p-h,p+h,color,3.,true)
			"expedition":
				draw_circle(c,10.,Color(color,.23))
				draw_arc(c,10.,0.,TAU,32,color,2.,true)
				var ring=PackedVector2Array()
				for i in 33:
					var a=i*TAU/32.
					ring.append(c+Vector2(cos(a)*19.,sin(a)*5.).rotated(-.48))
				draw_polyline(ring,color,1.6,true)
				draw_circle(c+Vector2(10.,-12.),2.,color)
			"endless":
				var line=PackedVector2Array()
				for i in 49:
					var a=i*TAU/48.
					line.append(c+Vector2(cos(a)*16.,sin(2.*a)*7.))
				draw_polyline(line,color,2.6,true)
			"weapons":
				for i in [-1,0,1]:
					var tip=c+Vector2(i*8.,absf(i)*6.-15.)
					draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(-3.,10.),tip+Vector2(3.,10.)]),color)
					draw_line(tip+Vector2(0,13),tip+Vector2(0,23),color,2.,true)

func _label(value: String,points: int,color: Color,role: String="body") -> Label:
	var label=Label.new()
	label.text=value
	UI.typography(label,points,role)
	label.add_theme_font_size_override("font_size",roundi(points*scale_text))
	label.add_theme_color_override("font_color",color)
	return label

func _filter(id: String,title: String,toolbar: HBoxContainer) -> void:
	var button=Button.new()
	button.text=title
	button.name="Achievements_"+("all" if id=="" else id)
	button.custom_minimum_size.x=roundf(82.*scale_text)
	button.add_theme_font_size_override("font_size",roundi(16.*scale_text))
	button.pressed.connect(_select_group.bind(id))
	filters[id]=button
	toolbar.add_child(button)

func _ready() -> void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scale_text=clampf(float(game.settings.text_scale),.85,1.2)
	add_theme_constant_override("separation",12)
	var toolbar=HBoxContainer.new()
	toolbar.add_theme_constant_override("separation",8)
	add_child(toolbar)
	_filter("","全部",toolbar)
	for id in BOOK.GROUPS:_filter(id,BOOK.GROUPS[id],toolbar)
	var spacer=Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	toolbar.add_child(spacer)
	pending=Button.new()
	pending.name="AchievementsPending"
	pending.toggle_mode=true
	pending.text="只看未完成"
	pending.add_theme_font_size_override("font_size",roundi(16.*scale_text))
	pending.toggled.connect(func(_pressed):_refresh())
	toolbar.add_child(pending)
	scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	add_child(scroll)
	grid=GridContainer.new()
	grid.name="AchievementGrid"
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	grid.add_theme_constant_override("v_separation",GAP)
	grid.add_theme_constant_override("h_separation",GAP)
	scroll.add_child(grid)
	empty=_label("这一组已全部达成",20,UI.GOLD,"title")
	empty.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	empty.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	empty.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	empty.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.add_child(empty)
	scroll.resized.connect(_arrange)
	_select_group("")

func _select_group(id: String) -> void:
	group=id
	for key in filters:
		if key==id:UI.primary_button(filters[key],COLORS.get(key,UI.CYAN),8)
		else:UI.button(filters[key],COLORS.get(key,UI.CYAN),8)
	_refresh()

func _refresh() -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var book=game.achievements
	var rank={}
	for goal in book.goals:
		if group!="" and goal.group!=group:continue
		rank[goal.group]=rank.get(goal.group,0)+1
		if pending.button_pressed and book.unlocked.has(goal.id):continue
		_card(goal,rank[goal.group])
	if pending.button_pressed:UI.primary_button(pending,UI.GOLD,8)
	else:UI.button(pending,UI.GOLD,8)
	empty.visible=grid.get_child_count()==0
	grid.visible=not empty.visible
	scroll.scroll_vertical=0
	_arrange()

func _arrange() -> void:
	grid.columns=clampi(floori(scroll.size.x/(312.*scale_text)),1,3)
	var height=clampf(floorf((scroll.size.y-3.*GAP)/4.),98.,160.)
	for card in grid.get_children():card.custom_minimum_size.y=height

func _card(goal: Dictionary,rank: int) -> void:
	var book=game.achievements
	var done=book.unlocked.has(goal.id)
	var accent: Color=COLORS[goal.group]
	var tone=UI.GOLD if done else accent
	var panel=PanelContainer.new()
	panel.name="Achievement_"+str(goal.id)
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",UI.surface(UI.PANEL.lerp(UI.GOLD,.045) if done else UI.PANEL,Color(tone,.52 if done else .24),4,11))
	grid.add_child(panel)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	panel.add_child(row)
	var badge=Badge.new()
	badge.custom_minimum_size=Vector2(68.,72.)
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	badge.group=goal.group
	badge.achieved=done
	badge.tint=accent
	badge.rank=rank
	row.add_child(badge)
	var box=VBoxContainer.new()
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	box.alignment=BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation",5)
	row.add_child(box)
	var title=HBoxContainer.new()
	box.add_child(title)
	var heading=_label(goal.title,19,UI.TEXT,"title")
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title.add_child(heading)
	var status=str(BOOK.GROUPS[goal.group])
	if done:status+="  ·  已达成"
	title.add_child(_label(status,13,tone))
	var hint=_label(goal.hint,15,UI.MUTED)
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)
	var meter=HBoxContainer.new()
	meter.add_theme_constant_override("separation",10)
	box.add_child(meter)
	var bar=ProgressBar.new()
	bar.max_value=goal.target
	bar.value=book.progress(goal)
	bar.custom_minimum_size.y=5.
	bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bar.show_percentage=false
	bar.add_theme_stylebox_override("background",UI.surface(UI.LIFT,UI.LIFT,2,0))
	bar.add_theme_stylebox_override("fill",UI.surface(tone,tone,2,0))
	meter.add_child(bar)
	meter.add_child(_label("%d / %d"%[bar.value,goal.target],14,tone,"number"))
