extends RefCounted
## Run-local energy. Use the uninterrupted combat transport for every deadline.
const CAPACITY=12
const CHAIN_STEP=4
const DURATION=6.
const BONUS_PERCENT=30
const GATE=preload("res://scripts/rhythm_gate.gd")
var energy: int=0
var activations: int=0
var started_at: float=-INF

func reset() -> void:
	energy=0
	activations=0
	started_at=-INF

func active(at: float) -> bool:
	return started_at<=at and at<started_at+DURATION

func ready() -> bool:
	return energy==CAPACITY

func judge(event: Dictionary,perfect_chain: int) -> void:
	# Early contacts, chord/roll heads and sustain ticks have no final grade.
	if event.get("grade","")!="perfect" or ready() or active(float(event.at)):return
	var gain=2 if perfect_chain>0 and perfect_chain%CHAIN_STEP==0 else 1
	energy=mini(CAPACITY,energy+gain)

func activate(now: float) -> bool:
	if not ready() or active(now):return false
	started_at=now
	energy=0
	activations+=1
	return true

func pulse(notes: Array,now: float) -> float:
	# The calibrated chart follows the actual song, including changes of tempo.
	if not active(now):return 0.
	var strength=1.-smoothstep(0.,.32,now-started_at)
	for note in notes:
		if float(note.due)>now or float(note.get("end",note.due))<now-.28:continue
		var weight=1. if note.get("accent",false) else .65
		strength=maxf(strength,weight*(1.-smoothstep(0.,.28,now-float(note.due))))
		# Long notes replace several chart cues. Recover their beat positions
		# for animation only, even when the player has let go.
		if note.has("sustain_steps"):
			for index in range(1,note.sustain_steps.size()):
				var age=now-GATE.sustain_mark_time(note,index)
				if age<0.:break
				strength=maxf(strength,.65*(1.-smoothstep(0.,.28,age)))
		elif note.get("kind","")=="roll" and now>=note.end:
			strength=maxf(strength,.65*(1.-smoothstep(0.,.28,now-note.end)))
	return strength
