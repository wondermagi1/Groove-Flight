extends RefCounted
## Frozen set of weapons shipped in V70. Later IDs use the current materials.
const IDS=[
	"pulse","scatter","beam","missile","nova","chain","rail","pulse_needle",
	"scatter_prism","beam_split","rail_horizon","recorded_heavy","gilded_helix",
	"weave_cross","crown_orbit","stern_fan","dawn_fan","tidal_weave","firefly_rain",
	"kaleidoscope","arc_bough","chain_loop","laser_fan","laser_crown",
]
const BODY=preload("res://shaders/v70/weapon_body.gdshader")
const GLOW=preload("res://shaders/v70/weapon_glow.gdshader")
const TRAIL=preload("res://shaders/v70/weapon_trail.gdshader")
const EFFECT=preload("res://shaders/v70/weapon_effect.gdshader")
