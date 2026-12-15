extends RefCounted
## Endless tracks the player over the entire field. The shared swarm still
## resolves all individual paths, contact separation and continuous movement.
const ARRIVAL=preload("res://scripts/enemy_arrival.gd")
const SWARM=preload("res://scripts/contact_swarm.gd")

var previous_at: Vector2
var sample_at: float
var velocity: Vector2
var last_beat: int
var entry_index: int

func start_wave(game) -> void:
	previous_at=game.player
	sample_at=game.music.timeline
	velocity=Vector2.ZERO
	last_beat=-1
	entry_index=0

func choose(game,count: int,kind: String,style: String) -> Dictionary:
	# Project to the end of the warning. Try the direction of travel and
	# alternating flanks, then rotate into free space at the arena boundary.
	var moving=velocity.length()>90.
	var heading=velocity.angle() if moving else -PI*.5+entry_index*2.40
	var flank=[0.,.72,-.56,.23,-.85,.48][entry_index%6] if moving else 0.
	var predicted=game.player+velocity*ARRIVAL.WARNING_SECONDS
	var half=ARRIVAL.layout(Vector2.ZERO,count,kind,style).rect.size*.5
	var bounds=game.field().grow(-36.)
	for attempt in 24:
		var offset=(attempt+1)/2*(1 if attempt%2 else -1)
		var axis=Vector2.from_angle(heading+flank+offset*PI/6.)
		var reach=500.+half.length()+float(attempt/12)*335.
		var center=predicted+axis*reach
		var rect=Rect2(center-half,half*2.)
		if not bounds.encloses(rect):continue
		# Leave a margin on both the current and projected course.
		if predicted.distance_to(predicted.clamp(rect.position,rect.end))<ARRIVAL.PLAYER_CLEARANCE:continue
		var reserved=false
		for plan in game.spawn_telegraphs:
			if rect.grow(45.).intersects(plan.rect):reserved=true;break
		if reserved:continue
		var area=ARRIVAL.layout(center,count,kind,style)
		area.center=center
		area.endless_entry=true
		area.deployment={"swept":rect}
		if not ARRIVAL.is_clear(game,area):continue
		entry_index+=1
		return area
	return {}

func track(game) -> void:
	var now=float(game.music.timeline)
	var beat=floori((now+.000001)/SWARM.STEP_SECONDS)
	if last_beat==beat:return
	last_beat=beat
	var dt=now-sample_at
	if dt>0.:
		# Ignore a dash spike and drop the old direction promptly on reversal.
		var measured=((game.player-previous_at)/dt).limit_length(game.move_speed*1.18)
		velocity=velocity.lerp(measured,.88 if velocity.dot(measured)<=0. else .64)
	previous_at=game.player
	sample_at=now
	var area=game.field().grow(-24.)
	for enemy in game.enemies:
		if not SWARM.is_ordinary(enemy) or enemy.hp<=0. or not enemy.get("warned_entry",false):continue
		var gap=game.player-enemy.at
		var distance=gap.length()
		var far=smoothstep(185.,750.,distance)
		var slot=int(enemy.uid)%7
		var wing=slot==1 or slot==4
		var side=1. if slot==1 else -1.
		# Narrow the lead near contact so a quick dodge still buys space.
		var lead=velocity*(.22+slot*.085)*far
		if wing:lead+=gap.normalized().orthogonal()*side*far*165.
		# A marked ship crosses the pilot's path and banks away at close
		# range. Outside pursuit range it rejoins the normal approach.
		if enemy.get("fleet","")=="twin_wing":
			lead+=gap.normalized().orthogonal()*float(enemy.wing)*215.*far
		elif enemy.get("fleet","")=="spearhead":
			lead=velocity*.52*far
		if enemy.has("ranged_at") and distance<460.:
			# Leave a firing lane. The existing swarm solver still reserves all swept paths.
			lead+=-gap.normalized()*320.+gap.normalized().orthogonal()*95.*enemy.wing
		if enemy.has("bounty"):
			var radial=gap.normalized()
			var orbit=radial.orthogonal()*(1. if int(enemy.uid)%2==0 else -1.)
			var escape=(orbit*235.-radial*275.)*(1.-smoothstep(360.,750.,distance))
			lead=velocity*.25+escape
		var goal=(game.player+lead).clamp(area.position,area.end)
		if not enemy.has("maneuver") or not enemy.maneuver.has("endless_goal"):
			enemy.maneuver={"scatter_until":-1.,"role":"encircle" if wing else "pressure","phase":"侧向截击" if wing else "独立追击"}
		enemy.maneuver.endless_goal=goal
		var cruise=.9+float(posmod(int(enemy.uid)*37,17))*.0125
		# Only distant stragglers accelerate. No teleport or extra births.
		var catchup=smoothstep(850.,2250.,distance)
		enemy.individual_speed_scale=cruise*lerpf(1.,maxf(1.,320./maxf(enemy.speed,1.)),catchup)
