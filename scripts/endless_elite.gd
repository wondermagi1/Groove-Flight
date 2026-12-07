extends RefCounted
## Rapid-fire elite used by Endless from wave 6 onward.

const FIRST_WAVE=6
const ATTACK_RANGE=1050.
const RETREAT_RANGE=285.
const COMBAT_RANGE=680.
const SOURCE="疾射精英"
const SHOT_ANGLES=[-.10,0.,.10,0.,-.055,.055]
const INK=Color("ff9873")
const CORE=Color("fff0c8")


static func install(game,enemy: Dictionary) -> void:
	if not game.endless_run or game.wave<FIRST_WAVE:
		return
	var rank=clampf(float(game.wave-FIRST_WAVE)/18.,0.,1.)
	var hard=game.difficulty>0
	enemy.rapid_elite={
		"shot_count":4+int(game.wave>=12)+int(game.wave>=20),
		"shot_speed":lerpf(545.,720.,rank)+(25. if hard else 0.),
		"shot_interval":lerpf(.15,.11,rank),
		"windup":lerpf(.80,.71,rank)-(.04 if hard else 0.),
		"recovery":lerpf(3.15,2.28,rank)-(.18 if hard else 0.),
		"ready_at":float(enemy.born)+2.4+float(int(enemy.uid)%4)*.16,
		"warning_at":0.,
		"next_shot":0.,
		"fired":0,
		"locked":false,
		"aim":Vector2.UP,
	}
	enemy.speed=float(enemy.speed)*1.30
	enemy.max_hp=float(enemy.max_hp)*1.12
	enemy.hp=enemy.max_hp
	enemy.armed_after=float(enemy.born)+1.2


static func update(game,enemy: Dictionary,delta: float) -> void:
	var attack: Dictionary=enemy.rapid_elite
	var now=float(game.music.timeline)
	if bool(attack.locked):
		enemy.angle=Vector2(attack.aim).angle()
		if now>=float(attack.next_shot):
			_fire(game,enemy,attack,now)
		return

	var to_player: Vector2=game.player-enemy.at
	var distance=to_player.length()
	var direction=to_player.normalized() if distance>.01 else Vector2.from_angle(float(enemy.angle))
	var can_attack=now>=float(attack.ready_at) and distance>=RETREAT_RANGE and distance<=ATTACK_RANGE
	if can_attack and game.visible_world().grow(65.).has_point(enemy.at):
		attack.locked=true
		attack.warning_at=now
		attack.next_shot=now+float(attack.windup)
		attack.fired=0
		attack.aim=direction
		enemy.angle=direction.angle()
		game.fx.ring(enemy.at,INK,float(enemy.radius)*1.75,.42)
		game.sound("spawn",-16.,1.32)
		return

	var side=direction.orthogonal()*(1. if int(enemy.uid)%2==0 else -1.)
	var course=direction if distance>COMBAT_RANGE else side*.68
	if distance<RETREAT_RANGE:
		course=-direction*.82+side*.42
	var bounds: Rect2=game.field().grow(-float(enemy.radius))
	enemy.at=(Vector2(enemy.at)+course*float(enemy.speed)*delta).clamp(bounds.position,bounds.end)


static func _fire(game,enemy: Dictionary,attack: Dictionary,now: float) -> void:
	var index=int(attack.fired)
	var axis=Vector2(attack.aim).rotated(float(SHOT_ANGLES[index]))
	var origin=Vector2(enemy.at)+axis*(float(enemy.radius)+12.)
	var count_before=game.enemy_bullets.size()
	game.enemy_shot(origin,axis,float(attack.shot_speed),false,SOURCE)
	if game.enemy_bullets.size()>count_before:
		# Use the shared, swept hostile bullet collision path with bounded lifetime.
		var bullet: Dictionary=game.enemy_bullets.back()
		bullet.life=2.7
		bullet.radius=6.5
		game.fx.muzzle(origin,axis,CORE,1.35)
	attack.fired=index+1
	# A slow frame still emits one pulse with time for the next one.
	attack.next_shot=now+float(attack.shot_interval)
	if int(attack.fired)>=int(attack.shot_count):
		attack.locked=false
		attack.ready_at=now+float(attack.recovery)


static func draw_attack(canvas: CanvasItem,enemy: Dictionary,now: float,reduced_fx: bool) -> void:
	var attack: Dictionary=enemy.rapid_elite
	var center=Vector2(enemy.at)
	var radius=float(enemy.radius)
	var direction=Vector2.from_angle(float(enemy.angle))
	# Amber wing marks distinguish this elite even between bursts.
	for side in [-1.,1.]:
		var tangent=direction.orthogonal()*side
		var wing=center+tangent*(radius*1.38)
		canvas.draw_polyline(PackedVector2Array([
			wing-direction*17.,
			wing+tangent*6.,
			wing+direction*18.,
		]),INK,2.8,true)

	if not bool(attack.locked) or int(attack.fired)>0:
		return
	var age=clampf((now-float(attack.warning_at))/float(attack.windup),0.,1.)
	var aim=Vector2(attack.aim)
	var start=center+aim*(radius+12.)
	var finish=center+aim*(ATTACK_RANGE+80.)
	var guide=Color(INK,.45+.48*age)
	if not reduced_fx:
		canvas.draw_line(start,finish,Color(INK,.12+.11*age),22.,true)
		canvas.draw_arc(center,radius*(1.48+.15*age),aim.angle()-1.12,aim.angle()+1.12,24,guide,2.6,true)
	canvas.draw_dashed_line(start,finish,guide,2.8,17.,true)
	for turn in [-.10,.10]:
		var axis=aim.rotated(float(turn))
		canvas.draw_line(center+axis*(radius+12.),center+axis*(ATTACK_RANGE+80.),guide,1.3,true)
	var marker=start.lerp(finish,age)
	canvas.draw_circle(marker,3.8,CORE)
