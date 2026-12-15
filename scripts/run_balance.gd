extends RefCounted
## Shared encounter and growth policy. V61 gives accuracy a meaningful output gap.
## Shops remain unlimited; these windows are planning assumptions, not timers.
const ORDINARY_SECONDS=[20.,20.,20.,27.,27.,33.,40.]
const SHOP_SECONDS=[12.,18.]
const BOSS_SECONDS=[35.,50.]
const ENEMY_HP={"mote":16.,"armor":86.,"shooter":40.,"dart":14.,"splitter":60.,"sentinel":112.,"lance":122.,"mirror":92.}
const BOSS_HP=[30000.,32000.,34000.,36000.,39000.,42000.,45000.,48000.]
const LOOT_MULTIPLIER=1.5
const WAVE_HP=[1.,1.08,1.20,1.36,1.55,1.78,2.04]
const LEVEL_DAMAGE=.26
const BEACON_SECONDS=60.
const BEACON_GUARD_RADIUS=640.
const MERCURY_FIRST_BEACON_HIT=2.2
const MERCURY_FIRST_BEACON_REPAIR=3.
const MERCURY_SUPPLY=[110,145,180]
const MERCURY_KILL_LOOT_BONUS=.35
const MERCURY_SWARM_SCALE=.82
const MERCURY_FLAGSHIP_HP_SCALE=.85
const INNER_SUPPLY={1:[125,150,180],2:[135,165,195],3:[145,175,215]}
const EARTH_RELAY_RADIUS=690.
const EARTH_INTERCEPTS=[10,19,28]
const VENUS_ESCORT_RADIUS=335.
const VENUS_ESCORT_SPEED=114.
const VENUS_TURN_ESCORT_RADIUS=200.
const VENUS_TURN_SLOW_RADIUS=310.
const OUTER_STAGE_SECONDS=60.
const SATURN_CALIBRATION=[22.,25.,28.,31.]
const SATURN_KILL_CREDIT=.65
const SATURN_KILL_CREDIT_LIMIT=.4
const NEPTUNE_SCAN_SECONDS=30.
const NEPTUNE_SCAN_RADIUS=300.
const NEPTUNE_ESCORT_SECONDS=38.
const NEPTUNE_CORE_HP=2250.
const OUTER_OPENING={
	"saturn":{"radius":315.,"interval":4.8,"batch":10,"cap":24,"birth_gap":660.},
	"uranus":{"radius":245.,"interval":5.0,"batch":10,"cap":24,"birth_gap":690.},
	"neptune":{"radius":NEPTUNE_SCAN_RADIUS,"interval":5.5,"batch":9,"cap":22,"birth_gap":750.},
}

static func outer_opening_radius(planet: String,stage: int,regular: float) -> float:
	if stage!=0:return regular
	return float(OUTER_OPENING.get(planet,{}).get("radius",regular))

const ENDLESS_CLEAR=20
const GATE_SECONDS=[60.,70.,80.,90.]
const GATE_HP=[11000.,44000.,108000.,198000.]

static func endless_gate(wave: int) -> bool:
	return wave>0 and wave%5==0

static func endless_wave(wave: int) -> Dictionary:
	var rank=clampi(wave-1,0,36)
	var extra=maxi(0,wave-ENDLESS_CLEAR)
	var seconds=minf(38.,25.+rank*.55)
	var budget=72+mini(rank,2)*54+clampi(wave-3,0,6)*46+clampi(wave-9,0,11)*27
	var batch=mini(36,8+wave+clampi(wave-2,0,6)*2)
	var gate=endless_gate(wave)
	var hp=0.
	if gate:
		var tier=clampi(wave/5-1,0,3)
		seconds=GATE_SECONDS[tier] if extra==0 else maxf(60.,85.-extra)
		hp=GATE_HP[tier]*(1.+extra*.16)
		# Leave space for the flagship's own attacks and the player's focus fire.
		budget=mini(460,60+wave*8+extra*5)
		batch=mini(22,6+wave/2)
	elif extra>0:
		budget=mini(924,805+extra*12)
		batch=38
	var elite=not gate and (wave%3==0 or extra>0 or (wave>=14 and wave%2==0))
	var title="极限" if extra>0 else "无尽"
	return {"name":"%s · 第 %d 波"%[title,wave],"seconds":seconds,"budget":budget,"batch":batch,"elite":elite,"gate":gate,"boss_hp":hp,"formation":"radial_bloom" if wave%4==0 else "battalion_grid"}

static func endless_guard(wave: int) -> float:
	return .62 if wave>ENDLESS_CLEAR else maxf(.82,1.95-.16*maxi(0,wave-1))

## A fresh Venus escort opens at baseline. Later planets start half a tier
## apart; completed objectives increase ordinary reinforcement pressure.
static func reinforcement_rank(planet_index: int,completed: int) -> float:
	if planet_index<=0:return 0.
	return minf(5.5,(planet_index-1)*.5+completed)

static func expedition_supply(planet_index: int,sector: int) -> int:
	if planet_index==0:return MERCURY_SUPPLY[clampi(sector-1,0,2)]
	if INNER_SUPPLY.has(planet_index):return INNER_SUPPLY[planet_index][clampi(sector-1,0,2)]
	return 65+sector*25+planet_index*13

static func expedition_loot(sector: int,guarding: bool) -> float:
	return (2.50 if guarding else 1.85)+.18*clampi(sector,0,4)

static func expedition_price(row: Dictionary,wave: int,planet_index: int) -> int:
	var category=str(row.category)
	var scale=2.42+.17*planet_index+.04*maxi(0,wave-1)
	if INNER_SUPPLY.has(planet_index):
		scale=(1.93 if category=="weapon" else 1.84)+.10*(planet_index-1)+.12*maxi(0,wave-1)
	if category=="defense":scale*=.84
	if category=="core":scale*=1.09
	return maxi(1,roundi(float(row.cost)*scale))

static func expedition_reroll(planet_index: int) -> int:
	if INNER_SUPPLY.has(planet_index):return 14+planet_index*2
	return 15+3*planet_index

static func accuracy_ammo(accuracy: float) -> float:
	return pow(clampf(accuracy,0.,1.),2.)
static func attribute_damage(primary: float,power: float) -> float:
	# Attribute already grows projectile count linearly. Avoid quadratic DPS
	# from multiplying that count by another unbounded attribute multiplier.
	var positive=.5*maxf(0.,primary)/(100.+maxf(0.,primary))+.25*maxf(0.,power)/(100.+maxf(0.,power))
	return maxf(.1,1.+positive+minf(0.,primary)/100.+minf(0.,power)/200.)
static func bonus_damage(bonus: float) -> float:
	# First100% bonus keeps its value; further stacking has diminishing returns.
	return maxf(.1,1.+bonus) if bonus<=1. else 2.+sqrt(bonus-1.)*.35
static func volume_damage(base_count: int,full_count: int) -> float:
	# Extra visible particles grow total raw salvo damage by sqrt(count/base).
	# Applied to full entitlement BEFORE accuracy; low accuracy never refunds it.
	return sqrt(float(maxi(1,base_count))/float(maxi(maxi(1,base_count),full_count)))

static func base_hp(kind: String,wave: int) -> float:
	if kind=="elite": return 450.+wave*38.
	return float(ENEMY_HP.get(kind,6800.))*float(WAVE_HP[clampi(wave-1,0,6)])

static func wave_budget(curve: Array,wave: int,hard: bool=false) -> int:
	var progress=clampf(float(wave)/6.,0.,1.)
	var at=progress*(curve.size()-1)
	var low=floori(at); var high=mini(low+1,curve.size()-1)
	var baseline=lerpf(float(curve[low]),float(curve[high]),at-low)
	return roundi(baseline*lerpf(2.6,3.05,progress)*(1.18 if hard else 1.))

static func clear_supply(wave: int,planet_index: int) -> int:
	return 12+3*clampi(wave,1,7)+2*clampi(planet_index,0,7)

static func price_scale(planet_index: int) -> float:
	return 3.*(1.+.12*clampi(planet_index,0,7))

static func reroll_cost(planet_index: int) -> int:
	return roundi(8.*price_scale(planet_index))

static func reroll_increment(planet_index: int) -> int:
	return roundi(4.*price_scale(planet_index))

static func typical_duration() -> Vector2:
	var ordinary=0.
	for seconds in ORDINARY_SECONDS: ordinary+=seconds
	return Vector2(ordinary+7.*SHOP_SECONDS[0]+BOSS_SECONDS[0],ordinary+7.*SHOP_SECONDS[1]+BOSS_SECONDS[1])
