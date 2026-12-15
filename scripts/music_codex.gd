extends Control
## This player owns its transport. It never borrows the looping menu resource,
## modifies a campaign stream, or advances a run's rhythm chart.
const UI=preload("res://scripts/ui_materials.gd")
const MUSIC=preload("res://scripts/planet_music_catalog.gd")
const CHART=preload("res://scripts/rhythm_chart.gd")
const MENU_SOURCE="res://audio/authorized/scott_buckley/SOURCE.json"

var game
var rows: Array[Dictionary]=[]
var selected=0
var player=AudioStreamPlayer.new()
var scroll=ScrollContainer.new()
var list=VBoxContainer.new()
var position_slider=HSlider.new()
var volume=HSlider.new()
var transport: Array[Button]=[]
var back=Button.new()
var source=LinkButton.new()
var license_link=LinkButton.new()
var body: Rect2
var details: Rect2
var points: int
var dragging=false
var pulse_bins=PackedFloat32Array()
var unavailable=false

static func build(host,owner_game) -> Control:
	var page=new()
	page.name="MusicCodex"
	page.game=owner_game
	host.root_control.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return page

static func clock(seconds: float) -> String:
	return "%02d:%02d"%[floori(seconds/60.),floori(seconds)%60]

class SongButton extends Button:
	var entry: Dictionary
	var number: int
	var duration_text: String
	func _draw() -> void:
		var tint: Color=entry.tint
		var active=button_pressed
		if active:draw_rect(Rect2(0,2,3,size.y-4),tint)
		var font_size=get_theme_font_size("font_size")
		var baseline=roundf(size.y*.5+font_size*.36)
		var color=tint if active else UI.MUTED
		draw_string(UI.role_font("number"),Vector2(18,baseline),"%02d"%number,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size-2,color)
		draw_string(UI.role_font("title"),Vector2(60,baseline),entry.title,HORIZONTAL_ALIGNMENT_LEFT,size.x-222,font_size,tint if active else UI.TEXT)
		draw_string(UI.role_font("body"),Vector2(size.x-169,baseline),entry.location,HORIZONTAL_ALIGNMENT_RIGHT,78,font_size-2,color)
		draw_string(UI.role_font("number"),Vector2(size.x-80,baseline),duration_text,HORIZONTAL_ALIGNMENT_RIGHT,62,font_size-2,color)

func _ready() -> void:
	for id in MUSIC.track_ids():
		var row=MUSIC.track(id).duplicate()
		row.track_id=id
		var planet=game.PLANETS.planet(id) if row.has("planet") else {}
		row.location=planet.get("name","无尽")
		row.tint=planet.get("color",UI.CYAN)
		rows.append(row)
	# The menu theme has no gameplay chart. Keep it out of the playable catalogue.
	var menu: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(MENU_SOURCE))
	menu.merge({"location":"主菜单","duration":menu.duration_seconds,"tint":UI.GOLD})
	rows.append(menu)
	player.bus=game.AUDIO.MUSIC
	add_child(player)
	player.finished.connect(_stop)
	visibility_changed.connect(func():
		if not is_visible_in_tree():player.stop())
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list.size_flags_horizontal=SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",2)
	scroll.add_child(list)
	for i in rows.size():
		var song=SongButton.new()
		song.entry=rows[i]
		song.number=i+1
		song.duration_text=clock(song.entry.duration)
		song.name="Song_"+str(rows[i].get("track_id","menu"))
		song.toggle_mode=true
		song.focus_mode=FOCUS_NONE
		song.tooltip_text=rows[i].title+"  /  "+rows[i].artist
		song.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		song.pressed.connect(_select.bind(i,true))
		song.add_theme_stylebox_override("normal",UI.surface(Color(UI.PANEL,.32),Color.TRANSPARENT,0,0))
		song.add_theme_stylebox_override("hover",UI.surface(Color(UI.LIFT,.76),Color.TRANSPARENT,0,0))
		for style in ["pressed","hover_pressed"]:
			song.add_theme_stylebox_override(style,UI.surface(Color(rows[i].tint,.13),Color.TRANSPARENT,0,0))
		list.add_child(song)
	_button(back,"返回主菜单    Esc",_leave)
	for item in [["上一首",_skip.bind(-1)],["播放",_toggle],["停止",_stop],["下一首",_skip.bind(1)]]:
		var button=Button.new()
		_button(button,item[0],item[1])
		transport.append(button)
	UI.primary_button(transport[1],UI.CYAN,6)
	for slider in [position_slider,volume]:
		slider.focus_mode=FOCUS_NONE
		slider.scrollable=false
		slider.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		add_child(slider)
	position_slider.step=.01
	position_slider.drag_started.connect(func():dragging=true)
	position_slider.drag_ended.connect(func(changed):
		dragging=false
		if changed:_seek(position_slider.value))
	position_slider.value_changed.connect(_seek)
	volume.max_value=1.
	volume.step=.01
	volume.value=game.settings.music
	volume.tooltip_text="背景音乐音量，与设置同步"
	volume.value_changed.connect(func(value):game.set_audio_volume("music",value);queue_redraw())
	for link in [source,license_link]:
		link.focus_mode=FOCUS_NONE
		link.underline=LinkButton.UNDERLINE_MODE_ON_HOVER
		link.add_theme_color_override("font_color",UI.MUTED)
		link.pressed.connect(func():OS.shell_open(link.tooltip_text))
		add_child(link)
	resized.connect(_layout)
	_select(0,false)

func _button(node: Button,title: String,callback: Callable) -> void:
	node.text=title
	node.focus_mode=FOCUS_NONE
	node.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	UI.button(node,UI.CYAN,6)
	node.pressed.connect(callback)
	add_child(node)

func _layout() -> void:
	if size.x<1. or size.y<1.:return
	var margin=roundf(size.x*.052)
	var top=roundf(size.y*.13)
	body=Rect2(margin,top,size.x-margin*2.,size.y-top*1.65)
	scroll.position=body.position+Vector2(0,12)
	scroll.size=Vector2(roundf(body.size.x*.48),body.size.y-24)
	details=Rect2(Vector2(scroll.position.x+scroll.size.x+35,top),Vector2(body.size.x-scroll.size.x-35,body.size.y))
	points=clampi(roundi(size.x/84.*clampf(game.settings.text_scale,.9,1.2)),16,22)
	for song in list.get_children():
		song.custom_minimum_size.y=maxf(2.55*points,floorf((scroll.size.y+2)/rows.size())-2)
		song.add_theme_font_size_override("font_size",points)
	var center=details.get_center().x
	var end=details.end.y
	var width=minf(620.,details.size.x*.88)
	back.add_theme_font_size_override("font_size",points)
	back.size=Vector2(10*points,points+24)
	back.position=Vector2(body.end.x-back.size.x,roundf((top-back.size.y)*.5))
	position_slider.position=Vector2(center-width*.5+71,end-7.6*points)
	position_slider.size=Vector2(width-142,points+6)
	for i in transport.size():
		var button=transport[i]
		button.add_theme_font_size_override("font_size",points)
		button.position=Vector2(center+width*(i*.25-.5)+4,end-5.3*points)
		button.size=Vector2(width*.25-8,points*2.35)
	for link in [source,license_link]:
		link.add_theme_font_size_override("font_size",points-2)
		link.reset_size()
	source.position=Vector2(center-12-source.size.x,end-2*points)
	license_link.position=Vector2(center+12,end-2*points)
	volume.position=Vector2(body.end.x-180,end+(size.y-end)*.5-12)
	volume.size=Vector2(180,24)
	scroll.ensure_control_visible(list.get_child(selected))
	queue_redraw()

func _select(index: int,autoplay: bool) -> void:
	_stop()
	selected=index
	var row=rows[index]
	var raw=game._load_audio(row.runtime)
	unavailable=raw==null
	player.stream=null if unavailable else raw.duplicate()
	if player.stream is AudioStreamOggVorbis:player.stream.loop=false
	player.volume_db=MUSIC.playback_gain_db(row.track_id) if row.has("track_id") else game.menu_music.volume_db
	position_slider.editable=not unavailable
	position_slider.max_value=row.duration
	transport[1].disabled=unavailable
	for i in rows.size():list.get_child(i).set_pressed_no_signal(i==index)
	source.text=str(row.source_page).get_slice("/",2)
	source.tooltip_text=row.source_page
	license_link.text=row.license
	license_link.tooltip_text=row.license_url
	# Each spoke sums actual chart cues in its time slice.
	pulse_bins.resize(144)
	pulse_bins.fill(0.)
	if row.has("track_id"):
		for event in CHART.data(row.track_id).events:
			var bin_index=clampi(floori(event.t/row.duration*pulse_bins.size()),0,pulse_bins.size()-1)
			pulse_bins[bin_index]+=1.5 if event.get("accent",false) else 1.
	_layout()
	if autoplay and not unavailable:_toggle()

func _skip(offset: int) -> void:
	_select(posmod(selected+offset,rows.size()),true)

func _stop() -> void:
	player.stop()
	player.stream_paused=false
	position_slider.set_value_no_signal(0.)
	transport[1].text="播放"
	queue_redraw()

func _toggle() -> void:
	if unavailable:return
	if player.has_stream_playback():player.stream_paused=not player.stream_paused
	else:player.play(position_slider.value)
	transport[1].text="继续" if player.stream_paused else "暂停"
	queue_redraw()

func _seek(value: float) -> void:
	# Redraw continuously while scrubbing, but only restart the decoder on release.
	if not dragging and player.has_stream_playback():
		var paused=player.stream_paused
		player.play(value)
		player.stream_paused=paused
	queue_redraw()

func _leave() -> void:
	_stop()
	game.return_title()

func _input(event: InputEvent) -> void:
	if game.state!="music_codex" or not is_visible_in_tree():return
	if not event is InputEventKey or not event.pressed or event.echo:return
	match event.physical_keycode:
		KEY_ESCAPE:_leave()
		KEY_LEFT,KEY_UP:_skip(-1)
		KEY_RIGHT,KEY_DOWN:_skip(1)
		KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:_toggle()
		_:return
	get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if player.playing and not player.stream_paused and not dragging:
		position_slider.set_value_no_signal(player.get_playback_position())
		queue_redraw()

func _text(value: String,at: Vector2,font_size: int,color: Color,role="body",centered=false) -> void:
	var width=details.size.x if centered else -1.
	if centered:at.x-=width*.5
	draw_string(UI.role_font(role),at.round(),value,HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT,width,font_size,color)

func _draw() -> void:
	if body.size.y<=0:return
	var row=rows[selected]
	var tint: Color=row.tint
	var center=details.get_center().x
	var end=details.end.y
	draw_rect(Rect2(Vector2.ZERO,size),Color("090b16",.81))
	draw_line(body.position,Vector2(body.end.x,body.position.y),UI.LINE)
	draw_line(Vector2(body.position.x,end),body.end,UI.LINE)
	var heading=Vector2(body.position.x,body.position.y*.5+points*.7)
	_text("音乐图鉴",heading,2*points,UI.TEXT,"title")
	_text("GROOVE FLIGHT   /   %02d 首"%rows.size(),heading+Vector2(points*9.4,-3),points-1,tint,"title")
	var footer_y=end+(size.y-end)*.5+points*.33
	_text("↑ ↓   切歌       空格   播放 / 暂停",Vector2(body.position.x,footer_y),points-2,UI.MUTED)
	_text("背景音乐   %d%%"%roundi(volume.value*100),Vector2(volume.position.x-points*7.5,footer_y),points-2,UI.MUTED)
	var title_y=end-12.5*points
	var disc_at=Vector2(center,(body.position.y+title_y-2.*points)*.5)
	var radius=(disc_at.y-body.position.y)*.88
	var fraction=position_slider.ratio
	draw_circle(disc_at,radius*.82,Color(tint,.04))
	draw_arc(disc_at,radius*.82,0,TAU,128,Color(tint,.5),1.,true)
	for i in pulse_bins.size():
		var dir=Vector2.UP.rotated(TAU*i/pulse_bins.size())
		var value=clampf(pulse_bins[i]/9.,0.,1.)
		var hue=tint if float(i)/pulse_bins.size()<fraction else Color(tint,.42)
		draw_line(disc_at+dir*radius*.57,disc_at+dir*radius*(.61+.36*value),hue,2.,true)
	draw_arc(disc_at,radius*.52,0,TAU,128,Color(tint,.17),1.,true)
	draw_arc(disc_at,radius*.52,-PI*.5,TAU*fraction-PI*.5,128,tint,2.,true)
	draw_circle(disc_at+Vector2.UP.rotated(TAU*fraction)*radius*.52,4.,tint)
	var tempo="%d BPM"%row.published_bpm if row.has("published_bpm") else "MENU"
	_text(tempo,disc_at+Vector2(0,points*.35),points,tint,"number",true)
	_text(row.title,Vector2(center,title_y),2*points,UI.TEXT,"title",true)
	var meta=[row.artist,row.location]
	if row.has("mood"):meta.append(row.mood)
	if row.has("difficulty"):meta.append(row.difficulty)
	_text("音频暂时无法载入" if unavailable else "   ·   ".join(meta),Vector2(center,title_y+2.6*points),points,UI.ERROR if unavailable else UI.MUTED,"body",true)
	var time_y=position_slider.position.y+position_slider.size.y*.5+points*.32
	_text(clock(position_slider.value),Vector2(position_slider.position.x-68,time_y),points-1,tint,"number")
	_text(clock(row.duration),Vector2(position_slider.position.x+position_slider.size.x+14,time_y),points-1,UI.MUTED,"number")
