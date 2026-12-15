extends RefCounted
const UI=preload("res://scripts/ui_materials.gd")
var screen
var game

func build(host) -> void:
	screen=host
	game=host.game
	# The setup instance lives with its controls and their callbacks.
	var view: Vector2=host.get_viewport().get_visible_rect().size
	var height=minf(620.,view.y-36.)
	var shell: VBoxContainer=host.panel(minf(1040.,view.x-34.),height)
	shell.name="EndlessPlaylist"
	shell.set_meta("playlist_setup",self)
	shell.add_theme_constant_override("separation",12)
	shell.add_child(host.label("无尽演奏",32))
	var order: Array=game.endless_order
	var mode="先从曲库添加歌曲" if order.is_empty() else ("单曲循环" if order.size()==1 else "按列表顺序循环")
	shell.add_child(host.label("%s  ·  最高 %d 波  ·  通关 %d 次  /  每 4 波随机事件，每 5 波限时旗舰，20 波通关后可继续极限挑战"%[mode,game.endless_record.wave,game.endless_clears],16,UI.MUTED))
	var columns=HBoxContainer.new()
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	columns.custom_minimum_size.y=maxf(135.,height-196.)
	columns.add_theme_constant_override("separation",18)
	shell.add_child(columns)
	var ids: Array=game.PLANET_MUSIC.track_ids()
	var library=_column(columns,"授权曲库 · %d 首"%ids.size())
	for id in ids:
		var row=game.PLANET_MUSIC.track(id)
		var text="%s   ·   %d BPM"%[row.title,int(row.published_bpm)]
		if row.has("difficulty"):text+="   ·   "+str(row.difficulty)
		var entry=_button(text+"    +",_add.bind(id))
		entry.name="Add"+id.capitalize()
		entry.alignment=HORIZONTAL_ALIGNMENT_LEFT
		entry.disabled=order.size()>=game.PLAYLIST.LIMIT
		entry.tooltip_text="%s · %s · %s"%[row.artist,row.mood,row.license]
		library.add_child(entry)
	var list=_column(columns,"播放顺序　%d/%d"%[order.size(),game.PLAYLIST.LIMIT])
	for i in range(order.size()):
		var row=HBoxContainer.new()
		list.add_child(row)
		var name=host.label("%02d   %s"%[i+1,game.PLANET_MUSIC.track(order[i]).title],16)
		name.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(name)
		var up=_button("↑",_edit.bind(i,-1))
		up.name="MoveUp%d"%i
		up.disabled=i==0;up.tooltip_text="上移"
		row.add_child(up)
		var down=_button("↓",_edit.bind(i,1))
		down.disabled=i==order.size()-1;down.tooltip_text="下移"
		row.add_child(down)
		var remove=_button("×",_edit.bind(i,0))
		remove.name="Remove%d"%i
		remove.tooltip_text="移除"
		row.add_child(remove)
	var actions=HBoxContainer.new()
	shell.add_child(actions)
	actions.add_child(host.button("返回主菜单",game.return_title,UI.MUTED,44.))
	var launch=host.button("开始无尽",game.start_endless,UI.ACCENT,44.)
	UI.primary_button(launch,UI.CYAN,10)
	launch.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	launch.disabled=order.is_empty()
	actions.add_child(launch)

func _column(parent: HBoxContainer,title: String) -> VBoxContainer:
	var column=VBoxContainer.new()
	column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(column)
	column.add_child(screen.label(title,17,UI.GOLD))
	var scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",5)
	scroll.add_child(rows)
	return rows

func _button(title: String,callback: Callable) -> Button:
	var node=Button.new()
	node.text=title
	node.custom_minimum_size=Vector2(36.,35.)
	node.add_theme_font_size_override("font_size",16)
	screen.style_button(node,UI.ACCENT)
	node.pressed.connect(callback)
	return node

func _add(id: String) -> void:
	if game.endless_order.size()>=game.PLAYLIST.LIMIT:return
	game.endless_order.append(id);game.save_settings();screen.refresh()

func _edit(index: int,offset: int) -> void:
	var queue: Array=game.endless_order
	if index<0 or index>=queue.size():return
	if offset==0:queue.remove_at(index)
	else:
		var destination=index+offset
		if destination<0 or destination>=queue.size():return
		var song=queue[index]
		queue[index]=queue[destination]
		queue[destination]=song
	game.save_settings();screen.refresh()
