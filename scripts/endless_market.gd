extends RefCounted
const UI=preload("res://scripts/ui_materials.gd")
const BALANCE=preload("res://scripts/run_balance.gd")
const OFFERS={
	"track":["第四音轨","D 轨增加 8 格，沿用三键成绩。背包有空间时赠送脉冲武器。",240],
	"overdrive":["爆发增幅器","音乐爆发期间，齐射伤害加成从 30% 提升至 65%。",190],
	"intercept":["拦截阵列","舰队轰炸预警期间，只需 1 次 Perfect 即可拦截。",155],
	"crit_chance":["临界校准","暴击率",94,.065,.95],
	"crit_damage":["聚焦透镜","暴击伤害",106,.38,10.],
	"bullet_multiplier":["过载电容","单发伤害倍率",122,.18,20.],
	"armor":["相位装甲","装甲",84,1.5,100.],
	"max_health":["加固龙骨","生命上限",92,3.,250.],
	"extra_projectiles":["并联发射器","额外弹数",125,1.,64.],
}
var opened=false
var stock: Array=[]
var owned: Dictionary={}
var rolls=0
var rng=RandomNumberGenerator.new()

func reset(seed_value: int) -> void:
	opened=false
	stock.clear()
	owned.clear()
	rolls=0
	rng.seed=seed_value^0x5D01

func available(game,id: String) -> bool:
	var spec: Array=OFFERS[id]
	if spec.size()==3:return not owned.has(id) and (id!="track" or game.loadout.track_count()==3)
	return game.stats_snapshot[id]<spec[4]-.0001

func _sample(pool: Array) -> String:
	return pool.pop_at(rng.randi_range(0,pool.size()-1))

func refresh(game,first: bool) -> void:
	var rare=[]
	var buffs=[]
	for id in OFFERS:
		if available(game,id):
			if OFFERS[id].size()==3:rare.append(id)
			else:buffs.append(id)
	stock.clear()
	if first:rolls=0
	if not rare.is_empty():
		stock.append("track" if first and rare.has("track") else _sample(rare))
		rare.erase(stock[0])
	if first:
		for key in ["crit_chance","crit_damage"]:
			if key in buffs:
				stock.append(key)
				buffs.erase(key)
	while stock.size()<4 and not buffs.is_empty():stock.append(_sample(buffs))
	while stock.size()<4 and not rare.is_empty():stock.append(_sample(rare))

func fee() -> int:
	return mini(90,30+rolls*10)

func ready(game) -> bool:
	return game.state=="reward" and game.endless_run and game.endless_cleared and game.reward_taken and not game.finale_pending and opened

func reroll(game) -> bool:
	if not ready(game) or game.dust<fee() or not OFFERS.keys().any(func(key):return available(game,key)):return false
	game.dust-=fee()
	rolls+=1
	refresh(game,false)
	game.ui.refresh()
	return true

func buy(game,index: int) -> bool:
	if not ready(game) or index<0 or index>=stock.size():return false
	var id=str(stock[index])
	if id.is_empty() or not available(game,id):return false
	var spec: Array=OFFERS[id]
	if game.dust<int(spec[2]):return false
	if spec.size()==3:
		if id=="track":
			if not game.loadout.unlock_extra_track():return false
			game.loadout.add_module("pulse",24)
		owned[id]=true
	else:
		var delta=minf(float(spec[3]),float(spec[4])-game.stats_snapshot[id])
		var grants: Dictionary=game.loadout.endless_grants
		if not grants.has(id):grants[id]={"name":spec[0],"count":0,"value":0.,"temporary":0.}
		grants[id].value+=delta
		grants[id].market_count=int(grants[id].get("market_count",0))+1
		if id=="max_health":game.health+=delta
	stock[index]=""
	game.dust-=int(spec[2])
	game.editing_changed=true
	game.refresh_loadout_stats()
	game.prepare_loadout()
	game.sound("reward",-10)
	game.ui.refresh()
	return true

func _value(id: String,v: float) -> String:
	if id=="bullet_multiplier":v=BALANCE.bonus_damage(v-1.)
	if id in ["crit_chance","crit_damage","bullet_multiplier"]:return String.num(v*100.,1).trim_suffix(".0")+"%"
	return String.num(v,1).trim_suffix(".0")

func draw_shop(host,game) -> void:
	var size: Vector2=host.get_viewport().get_visible_rect().size
	var box=host.panel(minf(970.,size.x-38.),minf(566.,size.y-42.))
	box.name="EndlessMarket"
	box.add_theme_constant_override("separation",12)
	var top=HBoxContainer.new()
	box.add_child(top)
	var title=host.label("极限商店    /    第 %d 波"%game.wave,27)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(host.label("✦  %d 星屑"%game.dust,22,UI.GOLD))
	box.add_child(host.label("神级装备仅能获得一次。属性可叠加，本局持续生效。",16,UI.MUTED))
	var grid=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",12)
	grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
	box.add_child(grid)
	for i in stock.size():
		var id=str(stock[i])
		var slot=PanelContainer.new()
		slot.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		slot.size_flags_vertical=Control.SIZE_EXPAND_FILL
		grid.add_child(slot)
		if id.is_empty():
			slot.add_theme_stylebox_override("panel",host.box(Color("111d2b"),UI.LINE,9))
			slot.add_child(host.label("已购入",19,UI.MUTED))
			continue
		var spec: Array=OFFERS[id]
		var rare=spec.size()==3
		var color=UI.GOLD if rare else UI.CYAN
		slot.add_theme_stylebox_override("panel",host.box(Color("20212a" if rare else "112232"),Color(color,.42),9))
		var body=VBoxContainer.new()
		slot.add_child(body)
		var title_row=HBoxContainer.new()
		body.add_child(title_row)
		var icon=preload("res://scripts/endless_reward_icon.gd").new()
		var symbol={"track":"phase_lattice","overdrive":"relay_crown","intercept":"aegis_core","crit_chance":"calibrated_sight","crit_damage":"guard_break","armor":"armor_mesh","max_health":"field_medkit","extra_projectiles":"reprise_engine"}.get(id,"steady_feed")
		icon.custom_minimum_size=Vector2(43.,43.)
		icon.configure(symbol,color,rare)
		title_row.add_child(icon)
		title_row.add_child(host.label(("神级   " if rare else "强化   ")+spec[0],20,color))
		var detail=str(spec[1])
		if not rare:
			var now=float(game.stats_snapshot[id])
			detail+="   "+_value(id,now)+"   →   "+_value(id,minf(spec[4],now+spec[3]))
		var line=host.label(detail,16)
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.size_flags_vertical=Control.SIZE_EXPAND_FILL
		body.add_child(line)
		var button=host.button("购入    ✦ %d"%spec[2],buy.bind(game,i),color,39)
		button.name="Buy_"+id
		button.disabled=game.dust<spec[2] or not available(game,id)
		body.add_child(button)
	if stock.is_empty():grid.add_child(host.label("本局已达全部强化上限",18,UI.MUTED))
	var actions=HBoxContainer.new()
	box.add_child(actions)
	var back=host.button("返回补给站    Esc",game.close_endless_market,UI.MUTED,46)
	back.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	actions.add_child(back)
	var roll=host.button("刷新    ✦ %d"%fee(),reroll.bind(game),UI.CYAN,46)
	roll.name="RefreshExtreme"
	roll.disabled=game.dust<fee() or not OFFERS.keys().any(func(key):return available(game,key))
	actions.add_child(roll)

func draw_finale(host,game) -> void:
	var box=host.panel(minf(760.,host.get_viewport().get_visible_rect().size.x-40.),364.)
	box.name="EndlessClear"
	box.alignment=BoxContainer.ALIGNMENT_CENTER
	box.add_child(host.label("无尽演奏   /   第 20 波",18,UI.CYAN))
	box.add_child(host.label("旗舰已击破，航程通关",32,UI.GOLD))
	box.add_child(host.label("击破 %d 架     完美拦截 %d 次     得分 %d"%[game.kills,game.endless_director.intercepted,game.score],19))
	var info=host.label("通关记录已保存。继续挑战将开放极限商店和第四音轨。第 21 波起敌群更密集，旗舰限时逐步缩短。",17,UI.MUTED)
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	box.add_child(info)
	var actions=HBoxContainer.new()
	box.add_child(actions)
	for item in [["完成结算",false,UI.CYAN],["继续极限挑战",true,UI.GOLD]]:
		var button=host.button(item[0],game.resolve_finale.bind(item[1]),item[2],52)
		button.name="ContinueExtreme" if item[1] else "BankClear"
		if item[1]:UI.primary_button(button,UI.GOLD,11)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		actions.add_child(button)
