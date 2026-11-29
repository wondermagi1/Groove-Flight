extends RefCounted
## Split the single combat clock into exclusive phases. Shop dwell uses the
## existing real-time shop counter and never advances the combat clock.
var seconds={"objective":0.,"transit":0.,"flagship":0.}
var events: Array[Dictionary]=[]
var last_time=0.
var phase="transit"
var outcome=""
var last_objective_sector=0
var last_score_window=0

func reset() -> void:
	seconds={"objective":0.,"transit":0.,"flagship":0.}
	events.clear()
	last_time=0.
	phase="transit"
	outcome=""
	last_objective_sector=0
	last_score_window=0

func sample(now: float,current: String) -> void:
	if not outcome.is_empty():return
	seconds[phase]+=maxf(0.,now-last_time)
	last_time=maxf(last_time,now)
	phase=current

func mark(now: float,sector: int,event: String,detail: Dictionary={}) -> void:
	if events.size()>=160 or not outcome.is_empty():return
	events.append({"combat_at":now,"sector":sector,"event":event,"detail":detail.duplicate(true)})

func note_objective(now: float,sector: int) -> void:
	if sector==last_objective_sector:return
	last_objective_sector=sector
	mark(now,sector,"objective_enter")

func note_score(now: float,sector: int,window: int,result: Dictionary) -> void:
	if window<=last_score_window:return
	last_score_window=window
	mark(now,sector,"rhythm_window",{"earned":int(result.get("earned",0)),"possible":int(result.get("possible",0)),"ratio":float(result.get("ratio",1.))})

func summary(shop: float) -> Dictionary:
	var total=float(seconds.objective)+float(seconds.transit)+float(seconds.flagship)+shop
	return {"objective":seconds.objective,"transit":seconds.transit,"shop":shop,"flagship":seconds.flagship,"total":total,"outcome":outcome,"events":events.duplicate(true)}
