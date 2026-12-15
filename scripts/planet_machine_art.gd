extends RefCounted
## Filled, layered mechanical capital ships. The central armored body follows
## the collision radius; outer antennae, weapons and orbit rails are appendages.
const ART=preload("res://scripts/fleet_art.gd")
const PLANETS=preload("res://scripts/planet_catalog.gd")

static func sector(canvas: CanvasItem,inner: float,outer: float,a: float,b: float,color: Color) -> void:
	var points=PackedVector2Array()
	for i in range(9): points.append(Vector2.from_angle(lerpf(a,b,i/8.))*outer)
	for i in range(8,-1,-1): points.append(Vector2.from_angle(lerpf(a,b,i/8.))*inner)
	canvas.draw_colored_polygon(points,color)

static func plate(canvas: CanvasItem,at: Vector2,dimensions: Vector2,angle: float,accent: Color,pulse: float) -> void:
	var axis=Vector2.from_angle(angle); var side=axis.orthogonal()
	var shape=PackedVector2Array([at-axis*dimensions.x-side*dimensions.y,at+axis*dimensions.x-side*dimensions.y*.68,at+axis*(dimensions.x+.09),at+axis*dimensions.x+side*dimensions.y*.68,at-axis*dimensions.x+side*dimensions.y])
	var coordinates: Array=[]
	for point in shape:coordinates.append([point.x,point.y])
	ART._plated(canvas,coordinates,Color("585078"))
	ART._edge(canvas,shape,Color("897da6"),.035)
	canvas.draw_line(at-axis*dimensions.x*.8-side*dimensions.y*.6,at+axis*dimensions.x*.7-side*dimensions.y*.5,Color("d4cee7"),.028,true)
	var channel=PackedVector2Array([at-axis*dimensions.x*.64+side*dimensions.y*.52, at+axis*dimensions.x*.22+side*dimensions.y*.52, at+axis*dimensions.x*.61+side*dimensions.y*.18])
	canvas.draw_polyline(channel,Color("241a38"),.082,true)
	canvas.draw_polyline(channel,Color(accent,.84),.034,true)
	for j in range(3):
		var vent=at+axis*(j-1)*dimensions.x*.35
		canvas.draw_line(vent-side*dimensions.y*.30,vent+side*dimensions.y*.30,Color("030a12"),.06,true)
	canvas.draw_circle(at+axis*(dimensions.x*.75),.07,Color(accent,.20+pulse*.25))
	for sign_value in [-1.,1.]:
		var fastener=at-axis*dimensions.x*.70+sign_value*dimensions.y*.62*axis.orthogonal()
		canvas.draw_circle(fastener,.035,Color("101e25"))
		canvas.draw_line(fastener+Vector2(-.018,0),fastener+Vector2(.018,0),Color("b5c5bc"),.014,true)

static func draw(canvas: CanvasItem,enemy: Dictionary,style: int,time: float,pulse: float) -> void:
	var radius=float(enemy.radius); var at: Vector2=enemy.at
	var phase=int(enemy.phase)
	var accent: Color=PLANETS.COLORS[style].lerp(Color("ff6b79"),.42 if phase==2 else .08)
	var exposed=time<float(enemy.get("core_until",-1.))
	var white=Color("d7e5ff").lerp(accent,.19).lerp(Color.WHITE,clampf(float(enemy.flash)*8.,0.,1.))
	var signal_ink=Color("ff895b") if phase==2 else accent.lerp(Color("a3ddff"),.25)
	var angle=sin(time*.13)*.025
	canvas.draw_set_transform(at+Vector2(12,18),angle,Vector2.ONE*radius)
	canvas.draw_circle(Vector2.ZERO,1.15,Color("0c071f",.22))
	canvas.draw_set_transform(at,angle,Vector2.ONE*radius)
	# Low-opacity energy stays behind the solid silhouette, never a smoke veil.
	canvas.draw_circle(Vector2.ZERO,1.06,Color(accent,.045+pulse*.025))
	var firing=clampf((float(enemy.get("attack_until",-1.))-time)/.45,0.,1.)
	if firing>0.:
		canvas.draw_arc(Vector2.ZERO,1.20+(1.-firing)*.12,0,TAU,64,Color("ff9a8c",firing*.65),.025,true)
		for index in range(4):
			var a=float(index)*TAU/4.+time*.6
			canvas.draw_arc(Vector2.ZERO,1.38,a,a+.65,16,Color(accent,firing*.75),.035,true)
	if style==5:
		for i in range(24):
			var a=i*TAU/24.+time*.025
			var points=PackedVector2Array()
			for point in [Vector2.from_angle(a)*1.50,Vector2.from_angle(a+.20)*1.50,Vector2.from_angle(a+.20)*1.66,Vector2.from_angle(a)*1.66]:
				points.append(Vector2(point.x,point.y*.56).rotated(-.28))
			canvas.draw_colored_polygon(points,Color("4d5866")); ART._edge(canvas,points,accent,.016)
	elif style==6:
		for sign_value in [-1.,1.]:
			plate(canvas,Vector2(0,sign_value*1.10),Vector2(.55,.19),PI*.5,accent,pulse)
			plate(canvas,Vector2(sign_value*.85,0),Vector2(.45,.16),0,accent,pulse)
	elif style==0:
		for side in [-1.,1.]:
			plate(canvas,Vector2(side*.88,.45),Vector2(.51,.27),PI*.4,accent,pulse)
			for j in range(5):
				var center=Vector2(side*(1.05+j*.055),.62+j*.1)
				ART._poly(canvas,[[center.x-.13,center.y],[center.x+.13,center.y],[center.x,center.y+.19]],white.darkened(j*.09))
	elif style==7:
		for i in range(3): plate(canvas,Vector2((i-1)*.68,.85),Vector2(.68,.20),PI*.5,accent,pulse)
	else:
		var wings=4 if style==3 else (6 if style in [2,4] else 2)
		for i in range(wings):
			var a=i*TAU/wings+(PI*.25 if style==3 else 0.)
			plate(canvas,Vector2.from_angle(a)*1.02,Vector2(.48,.27),a,accent,pulse)
	# Broad solid armor disk: shading, machining grooves and independently
	# rotating components establish mass rather than scaling a scout sprite.
	canvas.draw_circle(Vector2.ZERO,1.02,Color("030911"))
	for i in range(12):
		var a=i*TAU/12.+.015
		var span=TAU/12.-.035
		var lit=clampf(.5+.5*cos(a+2.2),0.,1.)
		var shell=white.darkened(.39+.34*(1.-lit)+.04*sin(i*.9))
		sector(canvas,.67,1.0,a,a+span,shell)
		sector(canvas,.67,.72,a,a+span,Color("10172c"))
		sector(canvas,.957,.993,a,a+span,shell.lightened(.21))
		sector(canvas,.935,.957,a,a+span,shell.darkened(.6))
		sector(canvas,.76,.91,a+.028,a+.18,shell.darkened(.21))
		sector(canvas,.74,.775,a+.04,a+.36,Color("0f1529"))
		sector(canvas,.747,.766,a+.043,a+.23,signal_ink)
		for j in 3:
			var theta=a+.316+j*.052
			sector(canvas,.83,.915,theta,theta+.027,Color("11172d"))
			sector(canvas,.85,.889,theta,theta+.018,signal_ink if i%2==0 else white)
		canvas.draw_line(Vector2.from_angle(a)*.715,Vector2.from_angle(a)*.97,Color(white,.74),.009,true)
		var bolt=Vector2.from_angle(a+.24)*.91
		canvas.draw_circle(bolt,.021,Color("d6e2e8"))
		canvas.draw_circle(Vector2.from_angle(a+.25)*.82,.018,Color(accent,.9))
	for sign_value in [-1.,1.]:
		plate(canvas,Vector2(sign_value*.67,.02),Vector2(.45,.16),PI*.5,accent,pulse)
	canvas.draw_circle(Vector2.ZERO,.67,Color("06101b"))
	for i in range(8):
		var a=i*TAU/8.-time*(.06 if phase==1 else .12)
		sector(canvas,.52,.65,a,a+.65,Color("788b9c"))
		sector(canvas,.55,.58,a+.06,a+.47,Color(accent,.85))
		sector(canvas,.62,.646,a+.02,a+.34,Color(white,.84))
		for j in 4:
			var mark=a+.29+j*.08
			sector(canvas,.545,.603,mark,mark+.025,Color("101c35"))
	canvas.draw_circle(Vector2.ZERO,.49,Color("111b31"))
	for i in range(7):
		var a=i*TAU/7.+time*.04
		var start=Vector2.from_angle(a)*.45
		var end=Vector2.from_angle(a+.5)*(.23 if phase==1 else .34)
		var vane=PackedVector2Array([start,start.rotated(.52),end.rotated(.40),end])
		canvas.draw_polygon(vane,PackedColorArray([white.darkened(.06),white.darkened(.47),signal_ink.darkened(.50),Color("22263e")]))
		canvas.draw_line(start,end,Color(white,.74),.008,true)
		canvas.draw_line(start.rotated(.46),end.rotated(.37),Color(signal_ink,.86),.016,true)
	# An iris opens on the music cue, with a consistent icy-white weak point.
	var core=Color("7ffbff") if exposed else signal_ink
	var eye=.30 if exposed else (.225 if phase==2 else .165)
	canvas.draw_circle(Vector2.ZERO,eye+.037,Color("05091b"))
	for k in 4:
		var a=time*(1.8 if exposed else .65)+k*PI*.5
		sector(canvas,eye+.006,eye+.024,a,a+1.28,core)
	for k in 5:
		canvas.draw_circle(Vector2.ZERO,eye*(1.35-.205*k),Color(core,.065+.05*k))
	canvas.draw_circle(Vector2.ZERO,eye*.58,core)
	canvas.draw_circle(Vector2.ZERO,eye*.36,Color("f2fcff"))
	canvas.draw_line(Vector2.LEFT*eye*1.65,Vector2.RIGHT*eye*1.65,Color(core,.55),.018,true)
	if exposed:
		for k in 4:
			var axis=Vector2.from_angle(k*PI*.5+PI*.25)
			var side=axis.orthogonal()
			canvas.draw_polyline(PackedVector2Array([axis*.49-side*.055,axis*.412,axis*.49+side*.055]),core,.026,true)
	# Four recessed gun wells and pistons, with clearly separate warm muzzles.
	for i in range(4):
		var a=PI*.25+i*TAU/4.; var axis=Vector2.from_angle(a)
		var gun=axis*.85
		canvas.draw_circle(gun,.135,Color("030913")); canvas.draw_circle(gun,.10,Color("6a7b8b"))
		canvas.draw_line(gun,gun+Vector2.DOWN*.27,Color("0a1623"),.12,true)
		canvas.draw_line(gun+Vector2(.035,.02),gun+Vector2(.035,.27),white,.025,true)
		canvas.draw_circle(gun+Vector2.DOWN*.27,.052,Color(accent,.75+pulse*.25))
		canvas.draw_circle(gun,.088,Color("182644"))
		canvas.draw_arc(gun,.094,PI*.78,PI*1.8,16,white,.017,true)
		canvas.draw_circle(gun,.043,signal_ink)
		canvas.draw_circle(gun,.022,Color("fff1ca"))
		for k in 3:
			var y=.127+.045*k
			canvas.draw_line(gun+Vector2(-.04,y),gun+Vector2(.042,y),Color("7e95b5"),.018,true)
	if phase==2:
		for i in range(12):
			var a=i*TAU/12.+.12
			sector(canvas,1.015,1.04,a,a+.22,Color("ff8a66"))
	canvas.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
