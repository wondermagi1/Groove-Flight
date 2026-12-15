extends RefCounted
## The results view reads the completed run. Resizing must not advance the clock or rewards.
const UI=preload("res://scripts/ui_materials.gd")
const DATA=preload("res://scripts/arsenal_catalog.gd")
const PLANETS=preload("res://scripts/planet_catalog.gd")
const SKIN=preload("res://scripts/rhythm_skin.gd")
const SCORE=preload("res://scripts/rhythm_score.gd")
var host
var game
var width: float

static func damage_breakdown(entries: Dictionary) -> Dictionary:
	# Receipts are keyed by slot UID and kind. A purchase or replacement can give
	# the same kind several UIDs. Only health actually removed counts here.
	var grouped={}
	var total=0.
	for entry in entries.values():
		var amount=float(entry.damage)
		if amount<=0.:continue
		grouped[entry.kind]=float(grouped.get(entry.kind,0.))+amount
		total+=amount
	var rows: Array[Dictionary]=[]
	for kind in grouped:
		rows.append({"kind":kind,"damage":grouped[kind],"share":grouped[kind]/total})
	rows.sort_custom(func(a,b):return a.damage>b.damage or (a.damage==b.damage and a.kind<b.kind))
	return {"total":total,"rows":rows}

class AmmoChart extends Control:
	var samples: Array[float]=[]
	var elapsed: float

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		if samples.is_empty() or size.x<120.:return
		var face=UI.role_font("number")
		var area=Rect2(48.,12.,size.x-56.,size.y-44.)
		for mark in [50,100,120]:
			var y=area.end.y-area.size.y*(mark-50)/70.
			draw_string(face,Vector2(0,y+5),"%d%%"%mark,HORIZONTAL_ALIGNMENT_LEFT,-1,14,UI.MUTED)
			draw_line(Vector2(area.position.x,y),Vector2(area.end.x,y),Color(UI.LINE,.9 if mark==100 else .46))
		var duration=maxf(elapsed,(samples.size()-1)*SCORE.SECONDS)
		var points=PackedVector2Array()
		for i in samples.size():
			var x=area.position.x+area.size.x*i*SCORE.SECONDS/maxf(duration,.001)
			var y=area.end.y-area.size.y*clampf((samples[i]-.5)/.7,0.,1.)
			var end=area.end.x if i+1==samples.size() else area.position.x+area.size.x*(i+1)*SCORE.SECONDS/duration
			draw_rect(Rect2(x,y,end-x,area.end.y-y),Color(UI.CYAN,.13))
			points.append(Vector2(x,y))
			points.append(Vector2(end,y))
		draw_polyline(points,UI.CYAN,2.5,true)
		draw_circle(points[-1],4.,UI.TEXT)
		draw_string(face,Vector2(area.position.x,size.y-5.),"0:00",HORIZONTAL_ALIGNMENT_LEFT,-1,14,UI.MUTED)
		var stamp="%d:%02d"%[int(duration)/60,int(duration)%60] if duration>=1. else "首段"
		draw_string(face,Vector2(area.position.x,size.y-5.),stamp,HORIZONTAL_ALIGNMENT_RIGHT,area.size.x,14,UI.MUTED)

func build(screen) -> void:
	host=screen
	game=host.game
	var view: Vector2=host.get_viewport().get_visible_rect().size
	width=minf(1140.,view.x-36.)
	var height=716. if game.endless_run and game.receipt.total.size()<=5 and width>=990. else 824.
	var shell=host.panel(width,minf(height,view.y-36.))
	shell.name="RunResults"
	var destination=PLANETS.planet(game.active_planet)
	var heading=destination.name+(" · 航线突破" if game.state=="victory" else " · 信号中断")
	if game.endless_run:
		heading="无尽演奏 · 第 %d 波"%game.wave
		if game.endless_cleared:heading="无尽演奏 · 20 波通关" if game.state=="victory" else "20 波已通关 · 极限第 %d 波"%game.wave
	var header=_row(shell,width<700.)
	var emblem=preload("res://scripts/flight_identity.gd").new()
	emblem.icon="emblem"
	emblem.custom_minimum_size=Vector2(53.,45.)
	header.add_child(emblem)
	header.add_child(host.label(heading,32,UI.GOLD if game.state=="victory" else UI.TEXT))
	var score=host.label("得分  %d"%game.score,30,UI.GOLD)
	score.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	score.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(score)

	# Keep all navigation outside the report scroll, including in long expeditions.
	var scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	shell.add_child(scroll)
	var content=_column(scroll,16)
	var seconds=maxf(0.,game.run_total_seconds-game.run_shop_seconds)
	var best="最高第 %d 波"%game.endless_record.wave if game.endless_run else "最佳得分  %d"%game.best
	_line(content,"击破  %d      战斗  %d分%02d秒      承伤  %.1f      %s"%[game.kills,int(seconds)/60,int(seconds)%60,game.receipt.received,best],18,UI.TEXT)
	if game.state=="victory":_line(content,"限时击破全部四艘旗舰   ·   本局完美拦截 %d 次"%game.endless_director.intercepted if game.endless_run else destination.cleartext,17,UI.GOLD)
	elif not game.receipt.death_reason.is_empty():
		var reason=str(game.receipt.death_reason)
		if reason.ends_with("接触"):
			reason={"boss接触":"与旗舰相撞","elite接触":"与精英机相撞"}.get(reason,"与敌机相撞")
		_line(content,"中断原因  "+reason,17,UI.ERROR)
	content.add_child(HSeparator.new())
	var columns=_row(content,width<990.)
	columns.add_theme_constant_override("separation",24)
	if game.rhythm_required():
		_performance(_column(columns,12),seconds)
		columns.add_child(HSeparator.new() if columns.vertical else VSeparator.new())
	_damage(_column(columns,10))
	content.add_child(HSeparator.new())
	_details(content)
	_actions(shell)

func _column(parent: Control,gap: int) -> VBoxContainer:
	var box=VBoxContainer.new()
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation",gap)
	parent.add_child(box)
	return box

func _row(parent: Control,stacked: bool=false) -> BoxContainer:
	var row=BoxContainer.new()
	row.vertical=stacked
	row.add_theme_constant_override("separation",10)
	parent.add_child(row)
	return row

func _line(parent: Control,value: String,points: int=16,ink: Color=UI.MUTED) -> void:
	var label=host.label(value,points,ink)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)

func _metric(parent: Control,id: String,caption: String,value: String,ink: Color) -> void:
	var box=_column(parent,0)
	box.add_child(host.label(caption,17,UI.MUTED))
	var label=host.label(value,34,ink)
	label.name=id
	box.add_child(label)

func _performance(parent: Control,seconds: float) -> void:
	var score=game.rhythm.score
	var accuracy="暂无" if score.run_possible==0 else "%.1f%%"%(100.*score.run_earned/score.run_possible)
	var metrics=_row(parent,width<480.)
	_metric(metrics,"ResultAccuracy","演奏精准率",accuracy,UI.CYAN)
	_metric(metrics,"ResultBestCombo","最高连击",str(game.rhythm.best_combo),UI.TEXT)
	_metric(metrics,"ResultOverdrive","音乐爆发","%d 次"%game.overdrive.activations,UI.GOLD)
	_line(parent,"三轨得分  %d / %d    ·    含长按节点"%[score.run_earned,score.run_possible])
	var counts: Dictionary=game.rhythm.grade_counts
	var legend=HFlowContainer.new()
	legend.add_theme_constant_override("h_separation",16)
	parent.add_child(legend)
	var bar=_row(parent)
	bar.add_theme_constant_override("separation",1)
	var names={"perfect":"Perfect","excellent":"优秀","general":"一般","miss":"Miss"}
	for grade in names:
		var count=int(counts[grade])
		var color=SKIN.GRADES[grade]
		legend.add_child(host.label("%s  %d"%[names[grade],count],17,color))
		if count==0:continue
		var part=ColorRect.new()
		part.color=color
		part.custom_minimum_size.y=6
		part.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		part.size_flags_stretch_ratio=count
		bar.add_child(part)
	var samples: Array[float]=score.ammo_history
	if samples.is_empty():return
	var heading=_row(parent,width<500.)
	heading.add_child(host.label("弹量变化",21))
	var caption=host.label("每 %d 秒采样    结束时 %d%%"%[int(SCORE.SECONDS),roundi(score.ratio*100.)],16,UI.MUTED)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(caption)
	var chart=AmmoChart.new()
	chart.name="AmmoHistory"
	chart.custom_minimum_size.y=152.
	chart.samples=samples.duplicate()
	chart.elapsed=seconds
	parent.add_child(chart)

func _damage(parent: Control) -> void:
	parent.name="ResultDamage"
	var summary=damage_breakdown(game.receipt.total)
	parent.add_child(host.label("有效伤害占比",21))
	if summary.rows.is_empty():
		_line(parent,"本局尚未造成伤害")
		return
	_line(parent,"合计  %.1f    ·    已扣除溢出伤害"%summary.total)
	for row in summary.rows:
		var kind=str(row.kind)
		var title=str(DATA.item(kind).get("name",game.ENDLESS_REWARDS.title(kind)))
		var line=_row(parent,width<470.)
		var label=host.label(title if not title.is_empty() else "连锁效果",17)
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.add_child(label)
		var ink=DATA.color(kind).lerp(UI.CYAN,.32)
		line.add_child(host.label("%.1f"%row.damage,17,UI.MUTED))
		var percent=host.label("%.1f%%"%(row.share*100.),17,ink)
		percent.custom_minimum_size.x=80.
		percent.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(percent)
		var bar=host.thin_bar(0.,ink)
		bar.step=0.
		bar.value=row.share*100.
		parent.add_child(bar)

func _details(content: Control) -> void:
	var details=_column(content,6)
	if not game.achievements.recent.is_empty():
		_line(details,"新成就    "+"  ·  ".join(game.achievements.recent),17,UI.GOLD)
	if game.endless_run:
		var events=game.endless_events
		if events.attempted>0:_line(details,"随机事件完成 %d / %d    ·    事件星屑 +%d"%[events.completed,events.attempted,events.bonus_dust],17,UI.GOLD)
		if not game.endless_rewards.mythic.is_empty():
			_line(details,"神级装备  "+game.ENDLESS_REWARDS.title(game.endless_rewards.mythic),17,UI.GOLD)
		if not game.endless_rewards.owned.is_empty():
			_line(details,"特殊增益  "+" · ".join(game.endless_rewards.owned.map(game.ENDLESS_REWARDS.title)))
	else:
		if game.mission.enabled:
			_line(details,"%s  %d/%d · %s"%[game.mission.spec().title,game.mission.done,game.mission.spec().goal,"完成" if game.mission.complete() else "未完成"],18,UI.GOLD)
		if game.expedition.enabled:
			var timing=game.expedition.timing.seconds
			_line(details,"任务 %.1f 秒   转场 %.1f 秒   购物 %.1f 秒   旗舰 %.1f 秒"%[timing.objective,timing.transit,game.run_shop_seconds,timing.flagship])
		else:_line(details,"抵达第 %d 波"%game.wave)
		var boons: Array=game.loadout.boon_summary()
		if not boons.is_empty():_line(details,"清波强化  "+" · ".join(boons),17,UI.GOLD)
	_line(details,"总用时 %d分%02d秒（含购物 %.0f 秒）   节拍触发 %d 次   种子 %d"%[int(game.run_total_seconds)/60,int(game.run_total_seconds)%60,game.run_shop_seconds,game.actual_steps,game.run_seed])
	if game.endless_run:return
	for index in game.receipt.waves.size():
		var record=game.receipt.waves[index]
		var segment=("旗舰交战" if int(record.wave)==game.wave_count() else "航段 %d"%(index+1)) if game.expedition.enabled else "第%d波"%record.wave
		_line(details,"%s   %.1f 秒   生成 %d   拾取 %d   补给 %d"%[segment,record.seconds,record.spawned,record.dust,int(record.get("supply",0))])

func _actions(shell: Control) -> void:
	var actions=HFlowContainer.new()
	actions.name="ResultActions"
	actions.add_theme_constant_override("h_separation",10)
	shell.add_child(actions)
	if game.endless_run:
		actions.add_child(host.button("原播放顺序再来一局 / R",game.start_endless))
		actions.add_child(host.button("编辑播放顺序",game.open_endless,UI.ACCENT))
		actions.add_child(host.button("返回主菜单",game.return_title,UI.MUTED))
	else:
		var has_next=game.state=="victory" and game.next_planet()!=game.active_planet
		if has_next:actions.add_child(host.button("下一航线 · "+PLANETS.planet(game.next_planet()).name,game.open_next_planet))
		actions.add_child(host.button("重试本星球 / R",game.open_doctrine_selection.bind(game.active_planet)))
		actions.add_child(host.button("选择其他星球" if has_next else "星球航图",game.open_solar_map,UI.CYAN))
		actions.add_child(host.button("返回主菜单",game.return_title,UI.MUTED))
	for button in actions.get_children():
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	UI.primary_button(actions.get_child(0),UI.CYAN,12)
