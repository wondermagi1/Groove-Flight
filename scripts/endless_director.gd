extends RefCounted
## Extra pressure uses the run's music clock. No Timer survives a pause or dock.
const SHAPES=["spearhead","battalion_grid","twin_wing","radial_bloom"]
const STYLES=[0,3,5,7,1,2,4,6]
const LOCK_SECONDS=1.65
const INK=Color("ff9666")
var next_ranged=0.
var aiming: Array[Dictionary]=[]
var bombs: Array[Vector2]=[]
var impact_at=0.
var next_barrage=0.
var barrage_index=0
var perfects=0
var next_heal_drop=0.
var repair_after=-1.
var intercepted=0

func clear() -> void:
	aiming.clear()
	bombs.clear()
	perfects=0

func begin(game) -> void:
	clear()
	next_heal_drop=game.wave_start
	repair_after=game.wave_start
	next_ranged=game.wave_start+2.
	next_barrage=game.wave_start+5.5
	barrage_index=0
	if game.wave==1:intercepted=0
	if not game.BALANCE.endless_gate(game.wave):return
	var bounds: Rect2=game.field().grow(-320.)
	var axis=Vector2.DOWN if game.player.y<bounds.position.y+430. else Vector2.UP
	game.boss_anchor=(game.player+axis*425.).clamp(bounds.position,bounds.end)
	var boss=game.spawn_enemy("boss",game.boss_anchor)
	if boss.is_empty():return
	game.sound("metal",-11,.64)
	game.notice="%s · %d 秒内击破"%[boss.machine_name,int(game.wave_profile().seconds)]
	game.notice_until=game.music.timeline+3.

func install(game,boss: Dictionary) -> void:
	var style=int(STYLES[(game.wave/5-1)%STYLES.size()])
	var model=game.PLANETS.planet(game.PLANETS.IDS[style])
	boss.machine_style=style
	boss.machine_name=model.bossname
	boss.radius=model.boss_radius
	boss.entry_until=game.wave_start+1.4
	boss.next_attack=boss.entry_until
	boss.sequence=0
	game.BOSS_SCORE.install(game,boss)
	for uid in boss.node_ids:
		var node=game.by_id[uid]
		node.max_hp=boss.max_hp*.028
		node.hp=node.max_hp

func flagship(game,boss: Dictionary,dt: float) -> void:
	var now=float(game.music.timeline)
	var gap: Vector2=game.player-boss.at
	var bounds: Rect2=game.field().grow(-float(boss.radius)-38.)
	if now>=float(boss.get("ram_start",INF)) and now<boss.ram_end:
		boss.at=boss.ram_from.lerp(boss.ram_to,(now-boss.ram_start)/(boss.ram_end-boss.ram_start))
	elif now>=float(boss.get("ram_end",-1.)):
		# Follow a retreating pilot, circling near engagement range.
		var radial=gap.normalized()
		var speed=clampf((gap.length()-420.)*1.6,-160.,maxf(490.,game.move_speed*1.16))
		boss.at=(boss.at+(radial*speed+radial.orthogonal()*85.)*dt).clamp(bounds.position,bounds.end)
	if boss.phase==1 and boss.hp<=boss.max_hp*.5:
		boss.phase=2
		game.fx.ring(boss.at,Color("ff857a"),boss.radius*1.6,.55)
		game.notice="旗舰过载 · 攻击加速"
		game.notice_until=now+1.6
		next_barrage=minf(next_barrage,now+2.2)
	if now<boss.next_attack:return
	var period=maxf(.104,.166-.0024*game.wave)*(.84 if boss.phase==2 else 1.)
	game.BOSS_SCORE.step(game,boss,int(boss.sequence))
	boss.sequence+=1
	boss.next_attack=maxf(now+.025,float(boss.next_attack)+period)

func formation(game,group: int,base: String) -> String:
	if game.wave<3:return base
	return SHAPES[posmod(group+game.wave+game.run_seed%4,4)]

func deploy(game,members: Array,shape: String) -> void:
	if game.wave<3:return
	var stride=5 if game.wave>20 else (7 if game.wave>=7 else 10)
	for i in members.size():
		var ship: Dictionary=members[i]
		ship.fleet=shape
		ship.wing=-1. if ship.at.x<ship.spawn_grid.center.x else 1.
		if i%stride==stride/2:
			ship.ranged_at=game.music.timeline+1.2+(int(ship.uid)%7)*.19

func aim(game,ship: Dictionary) -> void:
	var now=float(game.music.timeline)
	if now<next_ranged or now<ship.ranged_at or ship.has("bounty"):return
	var distance=game.player.distance_to(ship.at)
	if distance<235. or distance>760. or not game.visible_world().has_point(ship.at):return
	aiming.append({"uid":ship.uid,"to":game.player,"fire":now+.68})
	next_ranged=now+(.37 if game.wave>20 else (.61 if game.wave>=8 else .95))
	ship.ranged_at=now+9.+int(ship.uid)%4

func step(game) -> void:
	var now=float(game.music.timeline)
	for i in range(aiming.size()-1,-1,-1):
		var lock=aiming[i]
		var ship: Dictionary=game.by_id.get(lock.uid,{})
		if ship.is_empty() or ship.hp<=0:
			aiming.remove_at(i)
			continue
		if now<lock.fire:continue
		aiming.remove_at(i)
		if game.player.distance_to(ship.at)<140. or not game.visible_world().has_point(ship.at):continue
		var axis=(Vector2(lock.to)-Vector2(ship.at)).normalized()
		game.enemy_shot(ship.at,axis,345.,false,"舰队点射")
		game.fx.muzzle(ship.at,axis,INK,1.)
	if game.wave<4:return
	if not bombs.is_empty() and now>=impact_at:
		var hit=false
		for point in bombs:
			game.fx.blast(point,INK,radius(game))
			game.fx.ring(point,Color("ffd687"),radius(game),.3)
			hit=hit or point.distance_to(game.player)<radius(game)+13.
		bombs.clear()
		game.sound("explosion",-11,.82)
		if hit:
			game.last_damage_reason="舰队轰炸"
			game.hurt_player(1.4*game.planet_rules.damage)
		return
	if now<next_barrage or now+LOCK_SECONDS>=game.wave_start+game.wave_profile().seconds:return
	barrage_index+=1
	var angle=float(barrage_index)*2.4
	var axis=Vector2.from_angle(angle)
	var count=5 if game.wave>20 else 3
	bombs.assign([game.player])
	for i in range(1,count):
		var side=-1. if i%2 else 1.
		var direction=axis if i<=2 else axis.orthogonal()
		bombs.append(game.player+direction*side*(radius(game)*2.42))
	impact_at=now+LOCK_SECONDS
	perfects=0
	next_barrage=now+(5.4 if game.wave>20 else (6.8 if game.wave%5==0 else 8.6))
	game.sound("spawn",-15.,.68)

func radius(game) -> float:
	return 92. if game.wave>20 else 78.

func perfect_goal(game) -> int:
	return 1 if game.endless_market.owned.has("intercept") else 2

func judge(game,event: Dictionary) -> void:
	if bombs.is_empty() or game.music.timeline>=impact_at or event.get("grade","")!="perfect":return
	perfects+=1
	if perfects<perfect_goal(game):return
	for point in bombs:game.fx.ring(point,Color("70ebe2"),radius(game),.32)
	bombs.clear()
	intercepted+=1
	game.dust+=6
	game.notice="完美拦截   +6 星屑"
	game.notice_until=game.music.timeline+1.3
	game.sound("pickup",-12.,1.25)

func draw(game) -> void:
	for lock in aiming:
		var ship: Dictionary=game.by_id.get(lock.uid,{})
		if ship.is_empty() or ship.hp<=0:continue
		game.draw_arc(ship.at,ship.radius+7.,0.,TAU,24,INK,2.,true)
		game.draw_dashed_line(ship.at,lock.to,Color(INK,.72),1.5,12.,true)
	if bombs.is_empty():return
	var left=clampf((impact_at-game.music.timeline)/LOCK_SECONDS,0.,1.)
	var r=radius(game)
	for p in bombs:
		game.draw_circle(p,r,Color(INK,.07+.09*(1.-left)))
		game.draw_arc(p,r,0.,TAU,54,Color(INK,.88),2.,true)
		game.draw_arc(p,r*left,-PI*.5,TAU-PI*.5,48,Color("ffe0ac"),2.,true)
		for i in 4:
			var axis=Vector2.from_angle(i*PI*.5)
			game.draw_line(p+axis*(r-10.),p+axis*(r+8.),INK,2.,true)
		if not game.settings.reduced_fx:
			var trail=Vector2(70.,-380.)*left
			game.draw_line(p+trail,p+trail*1.24,Color(INK,.8),3.,true)
			game.draw_circle(p+trail,5.,Color("fff0c8"))
