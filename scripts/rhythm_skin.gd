extends RefCounted
## Original resolution-independent rhythm artwork. No third-party game assets.
## Visual grammar: graphite highway, cut-glass taps, gold sustain, lilac chords.
const INK=Color("0d0916")
const EDGE=Color("55506b")
const WHITE=Color("eef5ff")
const TAP=Color("93e3f5")
const HOLD=Color("edca84")
const CHORD=Color("c9b6ed")
const ROLL=Color("ffae82")
const MISS=Color("e78999")
const RECOVERY=Color("a1efbb")
const BURST=Color("ffb56e")
const GRADES={"perfect":HOLD,"excellent":TAP,"general":CHORD,"miss":MISS}
const IMPACT_LIFE=.32
const MAX_IMPACTS=12
const TRACK_INKS={
	"mercury":Color("72c4ff"),"venus":Color("ffc38c"),"earth":Color("69dfca"),"mars":Color("ff856e"),
	"jupiter":Color("e5a965"),"saturn":Color("f4d993"),"uranus":Color("8be7ec"),"neptune":Color("aa9cf7")
}

static func cut(rect: Rect2,corner: float=3.) -> PackedVector2Array:
	var a=rect.position;var b=rect.end;var c=minf(corner,minf(rect.size.x,rect.size.y)*.5)
	return PackedVector2Array([a+Vector2(c,0),Vector2(b.x-c,a.y),Vector2(b.x,a.y+c),b-Vector2(0,c),b-Vector2(c,0),Vector2(a.x+c,b.y),Vector2(a.x,b.y-c),a+Vector2(0,c)])
static func diamond(canvas: CanvasItem,at: Vector2,radius: float,color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-radius),at+Vector2(radius,0),at+Vector2(0,radius),at+Vector2(-radius,0)]),color)
static func gradient(canvas: CanvasItem,rect: Rect2,top: Color,bottom: Color) -> void:
	if not rect.has_area():return
	var a=rect.position;var b=rect.end
	canvas.draw_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),PackedColorArray([top,top,bottom,bottom]))
static func outline(canvas: CanvasItem,rect: Rect2,color: Color,corner: float=3.) -> void:
	var points=cut(rect,corner);points.append(points[0]);canvas.draw_polyline(points,color,1.,true)
static func head(canvas: CanvasItem,rect: Rect2,color: Color,clip: Rect2,reduced: bool,held: bool=false,accent: bool=false) -> void:
	if not rect.has_area():return
	var silhouette=rect.grow(1.).intersection(clip)
	canvas.draw_colored_polygon(cut(silhouette,3.),Color(INK,.86))
	if not reduced:
		for spread in [4.,2.]:
			var glow=rect.grow_individual(1.,spread,1.,spread).intersection(clip)
			if glow.has_area():canvas.draw_colored_polygon(cut(glow,3.),Color(color,.05 if spread==4. else .12))
	canvas.draw_colored_polygon(cut(rect,3.),color.darkened(.56))
	var inset=rect.grow_individual(-1.,-1.,-1.,-2.)
	if inset.has_area():
		var crown := color.lerp(WHITE,.66 if held or accent else .44)
		var lip := color.darkened(.14)
		canvas.draw_polygon(cut(inset,2.),PackedColorArray([crown,crown,crown,lip,lip,lip,lip,crown]))
	if rect.size.y>=8.:
		var center=rect.get_center()
		canvas.draw_line(rect.position+Vector2(5,2),Vector2(rect.end.x-5,rect.position.y+2),WHITE,1.)
		if accent:
			diamond(canvas,center,2.4,color.darkened(.65))
			canvas.draw_line(center-Vector2(10,0),center-Vector2(4,0),color.darkened(.40),1.)
			canvas.draw_line(center+Vector2(4,0),center+Vector2(10,0),color.darkened(.40),1.)
static func ribbon(canvas: CanvasItem,center: float,tail_y: float,head_y: float,clip: Rect2,color: Color,held: bool,now: float,reduced: bool) -> void:
	var width=20. if held else 16.
	var body=Rect2(center-width*.5,tail_y,width,maxf(0.,head_y-tail_y)).intersection(clip)
	if not body.has_area():return
	gradient(canvas,body,Color(color,.10),Color(color,.36 if held else .22))
	for side in [-1.,1.]:
		var x=center+side*(width*.5-1.)
		canvas.draw_line(Vector2(x,body.position.y),Vector2(x,body.end.y),Color(color,.85 if held else .6),1.,true)
	canvas.draw_line(Vector2(center,body.position.y),Vector2(center,body.end.y),Color(WHITE,.6 if held else .3),2.)
	# Transport-driven movement freezes with the song, never with wall-clock time.
	if not reduced:
		var y=body.end.y-fposmod(now*30.,18.)
		while y>body.position.y+3.:
			canvas.draw_polyline(PackedVector2Array([Vector2(center-4,y-2),Vector2(center,y+1),Vector2(center+4,y-2)]),Color(color,.55),1.,true);y-=18.
	if tail_y>=clip.position.y+4. and tail_y<=clip.end.y-4.:
		var cap=Rect2(center-width*.5+1.,tail_y-3.,width-2.,6.)
		canvas.draw_colored_polygon(cut(cap,2.),color.darkened(.35))
		diamond(canvas,Vector2(center,tail_y),3.,color.lerp(WHITE,.55))

static func lane_glass(canvas: CanvasItem,rect: Rect2,ink: Color,emphasis: float) -> void:
	var rim=cut(rect,4.)
	var far=Color(ink,.055)
	var near=Color(ink,.14+emphasis*.026)
	canvas.draw_polygon(rim,PackedColorArray([far,far,far,near,near,near,near,far]))
	for side in [-1.,1.]:
		var x=rect.get_center().x+side*rect.size.x*.5
		canvas.draw_line(Vector2(x,rect.position.y+4.),Vector2(x,rect.end.y-4.),Color(ink,.36),1.)
		canvas.draw_line(Vector2(x,rect.end.y-4.),Vector2(x-side*4.,rect.end.y),Color(ink,.68),1.,true)

static func sustain_ribbon(canvas: CanvasItem,center: float,tail_y: float,head_y: float,clip: Rect2,held: bool,ink: Color,reduced: bool) -> void:
	var width=25. if held else 21.
	var body=Rect2(center-width*.5,tail_y,width,maxf(0.,head_y-tail_y)).intersection(clip)
	if not body.has_area():return
	var edge=ink.lerp(HOLD,.55)
	gradient(canvas,body,Color(edge,.14),Color(HOLD,.43 if held else .25))
	for side in [-1.,1.]:
		var x=center+side*(width*.5-1.)
		canvas.draw_line(Vector2(x,body.position.y),Vector2(x,body.end.y),Color(edge,.90),1.4,true)
	var spine=Rect2(center-2.,body.position.y,4.,body.size.y)
	gradient(canvas,spine,Color(WHITE,.13),Color(WHITE,.82 if held else .40))
	if tail_y>=clip.position.y+7. and tail_y<=clip.end.y-7.:
		var at=Vector2(center,tail_y)
		canvas.draw_circle(at,6.,INK)
		canvas.draw_arc(at,6.,.12*PI,.88*PI,12,HOLD,1.8,true)
		canvas.draw_arc(at,6.,1.12*PI,1.88*PI,12,HOLD,1.8,true)
		diamond(canvas,at,2.,WHITE)
	if held and not reduced:
		var foot=Rect2(center-width*.7,body.end.y-16.,width*1.4,16.).intersection(clip)
		gradient(canvas,foot,Color(HOLD,0.),Color(HOLD,.28))

static func bar_notch(canvas: CanvasItem,width: float,y: float,ink: Color,phrase_start: bool) -> void:
	var span=13. if phrase_start else 7.
	for side in [-1.,1.]:
		var at=Vector2(4. if side<0. else width-4.,y)
		var tip=at+Vector2(-side*span,0.)
		canvas.draw_line(at,tip,Color(ink,.66 if phrase_start else .38),1.)
		if phrase_start:canvas.draw_line(tip,tip+Vector2(side*3.,-3.),Color(ink,.62),1.,true)

static func roll_link(canvas: CanvasItem,a: Vector2,b: Vector2,color: Color) -> void:
	var span=b.x-a.x
	var c1=a+Vector2(span*.44,0.)
	var c2=b-Vector2(span*.44,0.)
	var points=PackedVector2Array()
	for i in range(13):points.append(a.bezier_interpolate(c1,c2,b,i/12.))
	canvas.draw_polyline(points,Color(color,.25),4.,true)
	canvas.draw_polyline(points,Color(color,.83),1.3,true)
	var direction=(points[7]-points[5]).normalized()
	var normal=direction.orthogonal()
	var tip=points[6]+direction*3.5
	canvas.draw_colored_polygon(PackedVector2Array([tip,tip-direction*7.+normal*3.,tip-direction*7.-normal*3.]),color)

static func receptor(canvas: CanvasItem,rect: Rect2,pressed: bool,hold_progress: float,ink: Color) -> void:
	var sustaining=hold_progress>=0.
	var color=HOLD if sustaining else ink
	canvas.draw_colored_polygon(cut(rect,4.),Color("191f32") if pressed or sustaining else Color("10141c"))
	gradient(canvas,rect.grow(-2.),Color(color,.48 if pressed or sustaining else .08),Color(INK,.3))
	outline(canvas,rect,Color(color,.85) if pressed or sustaining else Color(EDGE,.65),4.)
	var cap=rect.position+Vector2(10,3)
	canvas.draw_line(cap,cap+Vector2(rect.size.x-20.,0),Color(color,.92 if pressed or sustaining else .49),1.)
	for side in [-1.,1.]:
		var lug=Vector2(rect.get_center().x+side*(rect.size.x*.5-7.),rect.get_center().y)
		canvas.draw_polyline(PackedVector2Array([lug+Vector2(0.,-4.),lug+Vector2(-side*2.,0.),lug+Vector2(0.,4.)]),Color(color,.47),1.,true)
	var a=Vector2(rect.position.x+7,rect.end.y-4);var b=Vector2(rect.end.x-7,rect.end.y-4)
	canvas.draw_line(a,b,Color(color,.72 if pressed else .21),2.)
	if sustaining and hold_progress>0.:
		var marker := a.lerp(b,hold_progress)
		canvas.draw_line(a,marker,color,2.)
		diamond(canvas,marker,2.5,WHITE)

static func timing_rail(canvas: CanvasItem,center: Vector2,lane: float,accent: float,approach: float=0.,reduced: bool=false) -> void:
	var span=lane*.5-6.
	canvas.draw_line(center-Vector2(span,0),center+Vector2(span,0),Color(INK,.86),5.)
	canvas.draw_line(center-Vector2(span,0),center+Vector2(span,0),Color(TAP,.23+accent*.37),4.)
	canvas.draw_line(center-Vector2(span,0),center+Vector2(span,0),Color(WHITE,.83),1.)
	for side in [-1.,1.]:
		var edge=center+Vector2(span*side,0)
		canvas.draw_line(edge+Vector2(-side*4.,-4.),edge,Color(TAP,.49+accent*.51),1.2,true)
	diamond(canvas,center,2.3+accent*1.1,WHITE)
	if approach>0.:
		var distance=span*(.53 if reduced else lerpf(.93,.18,approach))
		for side in [-1.,1.]:
			var pin=center+Vector2(side*distance,-3.)
			canvas.draw_line(pin,pin-Vector2(side*3.,3.),Color(TAP,.35+.65*approach),2.,true)

static func impact(canvas: CanvasItem,center: Vector2,lane: float,age: float,event: Dictionary,reduced: bool,planet: String="") -> void:
	var grade=str(event.grade)
	var gesture=str(event.gesture)
	if gesture=="roll_wait":
		var fade=1.-smoothstep(0.,.26,age)
		var width=lane*.28
		canvas.draw_line(center+Vector2(-width,4.),center+Vector2(width,4.),Color(ROLL,fade*.75),2.,true)
		return
	var centered=bool(event.get("centered",false))
	if gesture=="early_contact" and not centered and (planet not in ["venus","earth","mars"] or event.get("cue_grade","")=="general"):
		var response=clampf(1.-age/.11,0.,1.)
		var width=lane*.31
		var tint: Color=GRADES.get(str(event.get("cue_grade","")),TAP)
		canvas.draw_line(center+Vector2(-width,2),center+Vector2(width,2),Color(tint,response*.84),2.,true)
		return
	if gesture=="early_contact":grade=str(event.get("cue_grade",""))
	var perfect=grade=="perfect"
	var tail=gesture=="hold_tail"
	var t=clampf(age/IMPACT_LIFE,0.,1.)
	var alpha=1.-smoothstep(.04,1.,t)
	var color: Color=GRADES.get(grade,HOLD)
	if gesture=="roll_head":color=ROLL
	var spread=lane*(.20+.21*sqrt(t))
	canvas.draw_line(center-Vector2(spread,0),center+Vector2(spread,0),Color(color,alpha),2.5)
	var rim=Rect2(center+Vector2(-lane*.5+5.,6.),Vector2(lane-10.,32.))
	outline(canvas,rim,Color(color,alpha*.85),4.)
	if grade=="miss":
		for shift in [-4.,4.]:
			var at=center+Vector2(shift,-9.)
			canvas.draw_line(at-Vector2(3,3),at+Vector2(3,3),Color(MISS,alpha),1.8,true)
			canvas.draw_line(at-Vector2(-3,3),at+Vector2(-3,3),Color(MISS,alpha),1.8,true)
		return
	diamond(canvas,center,3.6,Color(color.lerp(WHITE,.55),alpha))
	if centered:
		var aperture=lane*.23
		var strength=1.-smoothstep(.0,.16,age)
		canvas.draw_line(center-Vector2(aperture,0),center+Vector2(aperture,0),Color(WHITE,strength),3. if reduced else 4.,true)
	if reduced:return
	if grade in ["perfect","excellent"] and planet in ["venus","earth","mars"]:
		_planet_strike(canvas,center,lane,planet,t,alpha,perfect)
		return
	var height=(55. if perfect else 29.)*(1.+t*.30)
	gradient(canvas,Rect2(center.x-spread,center.y-height,spread*2.,height),Color(color,0.),Color(color,alpha*.19))
	var lift=7.+sqrt(t)*(24. if perfect or tail else 12.)
	for side in [-1.,1.]:
		var x=side*spread
		var mark=PackedVector2Array([center+Vector2(x,-2.),center+Vector2(x,-lift*.60),center+Vector2(x*.64,-lift)])
		canvas.draw_polyline(mark,Color(color,alpha*.88),1.5,true)
		canvas.draw_line(mark[1],mark[1]+Vector2(side*4.,-2.),Color(WHITE,alpha*.6),1.,true)
	if perfect or tail:
		var aperture=Rect2(center-Vector2(spread*.64,lift*.88),Vector2(spread*1.28,lift*1.42))
		outline(canvas,aperture,Color(color,alpha*.7),5.)
		var glint=1.-smoothstep(0.,.34,t)
		canvas.draw_line(center-Vector2(spread*.80,0),center+Vector2(spread*.80,0),Color(WHITE,glint),4.,true)
	var count=7 if perfect else (4 if grade=="excellent" or tail else 2)
	for i in range(count):
		var offset=float(i+1)/float(count+1)-.5
		var spark=center+Vector2(offset*spread*2.3,-(6.+t*(21.+float(i%3)*9.)))
		canvas.draw_line(spark+Vector2(0,4.),spark,Color(color,alpha*.58),1.,true)
		diamond(canvas,spark,.8+1.8*alpha,Color(color.lerp(WHITE,.41),alpha))

static func _planet_strike(canvas: CanvasItem,center: Vector2,lane: float,planet: String,t: float,alpha: float,perfect: bool) -> void:
	var ink: Color=TRACK_INKS[planet]
	var radius=lane*(.12+.29*sqrt(t))*(1. if perfect else .78)
	var light=Color(ink.lerp(WHITE,.20),alpha*.88)
	match planet:
		"venus":
			for side in [-1.,1.]:
				var tip=center+Vector2(side*radius,-radius*.74)
				var heel=center+Vector2(side*radius*.22,-3.)
				canvas.draw_colored_polygon(PackedVector2Array([heel,tip,tip+Vector2(-side*radius*.38,2.)]),light)
				canvas.draw_line(heel+Vector2(0,-4),tip+Vector2(-side*3.,-5.),Color(WHITE,alpha*.68),1.2,true)
		"earth":
			for ring in [radius,radius*.65]:
				canvas.draw_arc(center,ring,PI*1.03,PI*1.97,22,light,1.8,true)
			var sweep=Vector2.from_angle(lerpf(PI*1.12,PI*1.88,t))
			canvas.draw_line(center,center+sweep*radius,Color(WHITE,alpha),1.4,true)
		"mars":
			for i in range(5 if perfect else 3):
				var ray=Vector2.from_angle(PI*1.5+sin(float(i)*2.4)*1.08)
				var tip=center+ray*radius*(1.22 if i%2==0 else .85)
				var inner=tip-ray*(9.-t*5.)
				canvas.draw_colored_polygon(PackedVector2Array([tip,inner+ray.orthogonal()*2.4,inner-ray.orthogonal()*1.5]),light)
	diamond(canvas,center,4.*(1.-t)+1.,Color(WHITE,alpha))

static func overdrive_wings(canvas: CanvasItem,at: Vector2,heading: float,pulse: float,reduced: bool) -> void:
	var forward=Vector2.from_angle(heading)
	for sign_value in [-1.,1.]:
		var side=forward.orthogonal()*sign_value
		var tip=at+side*(36.+pulse*13.)+forward*10.
		var joint=at+side*25.-forward*10.
		var tail=at+side*32.-forward*(35.+pulse*20.)
		var edge=PackedVector2Array([tip,joint,tail])
		if not reduced:
			var feather=joint+side*(15.+pulse*8.)-forward*17.
			canvas.draw_colored_polygon(PackedVector2Array([tip,joint,tail,feather]),Color(BURST,.18+.20*pulse))
			canvas.draw_polyline(edge,Color(BURST,.17+.13*pulse),7.,true)
			canvas.draw_polyline(PackedVector2Array([tip,feather,tail]),Color(HOLD,.78),1.6,true)
			for bar in 3:
				var base=feather+side*(6.+bar*5.)
				var height=(5.+pulse*9.)*(1.-bar*.26)
				canvas.draw_line(base-forward*height,base+forward*height,Color(HOLD,.86),2.4,true)
		canvas.draw_polyline(edge,BURST.lerp(WHITE,pulse*.8),2.6,true)
		diamond(canvas,tip,2.7+pulse,WHITE)

static func volley_glint(canvas: CanvasItem,at: Vector2,heading: float,age: float,powered: bool,reduced: bool) -> void:
	const LIFE=.22
	if age<0. or age>=LIFE:return
	var progress=age/LIFE
	var fade=(1.-progress)*(1.-progress)
	var radius=lerpf(27.,51. if powered and not reduced else 40.,progress)
	var color=HOLD if powered else TAP
	for flank in [-1.,1.]:
		var axis=heading+flank*PI*.63
		canvas.draw_arc(at,radius,axis-.40,axis+.40,12,Color(color,fade*.82),2. if reduced else 2.5,true)
		if powered and not reduced:
			canvas.draw_arc(at,radius+4.,axis-.21,axis+.21,8,Color(WHITE,fade*.48),1.,true)
