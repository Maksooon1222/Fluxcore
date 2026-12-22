extends Node3D
var b
var env=Environment.new()
var stand
var monitor
var panel
var key
var fill
var rng=RandomNumberGenerator.new()
const W=1.58
const H=.88875

func setup(factory,texture):
	b=factory
	rng.seed=739
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("141522")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a7b3d2")
	env.ambient_light_energy=.215
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.0
	env.tonemap_white=4.0
	env.ssao_enabled=true
	env.ssao_radius=.13
	env.ssao_intensity=3.0
	env.ssao_detail=.86
	env.glow_enabled=true
	env.glow_intensity=.87
	env.glow_bloom=.078
	env.glow_hdr_threshold=1.18
	env.glow_normalized=true
	env.adjustment_enabled=true
	env.adjustment_contrast=1.017
	env.adjustment_saturation=.89
	env.volumetric_fog_density=.009
	env.volumetric_fog_albedo=Color("efd3ad")
	env.volumetric_fog_length=7.
	env.volumetric_fog_ambient_inject=.23
	env.volumetric_fog_anisotropy=.28
	env.volumetric_fog_sky_affect=.0
	desk()
	screen(texture)
	lamp()
	background()
	window()
	cup()
	key=b.spot(self,Vector3(-1.07,.77,-.27),Vector3(-.69,.0,.09),"ffba77",1.94,3.55,66.)
	key.light_volumetric_fog_energy=9.
	key.light_size=.196
	b.light(self,Vector3(-1.16,.65,-.31),"ffb574",.215,1.52)
	b.light(self,Vector3(-.69,1.238,.24),"ffdab6",.24,1.05)
	fill=b.spot(self,Vector3(1.9,1.65,-1.23),Vector3(.4,.1,.24),"91beff",.85,4.6,61.)
	fill.light_size=.174
	b.spot(self,Vector3(.25,2.4,1.2),Vector3(0,0,.2),"ffd4aa",.58,4.9,57.,false)
	b.light(self,Vector3(0,.51,-.54),"bfbafa",.18,1.62)
	b.light(self,Vector3(1.51,.74,.38),"ffae66",.17,1.72)
	b.light(self,Vector3(-1.32,.81,-1.06),"ffad68",.24,1.14)
	b.light(self,Vector3(-1.719,.994,-1.241),"85b2ed",.157,1.13)
	b.light(self,Vector3(1.295,.57,-1.174),"81bfff",.31,1.36)
	b.light(self,Vector3(1.871,.48,-1.258),"ffc982",.21,.84)
	b.spot(self,Vector3(.34,.75,1.78),Vector3(-.2,.09,.16),"ffdab0",.64,3.8,58.,false)
	var paper=ShaderMaterial.new()
	paper.shader=preload("res://paper.gdshader")
	for j in 3:
		var booklet=b.group(self,Vector3(1.45,.026+j*.05,-.682))
		booklet.rotation.y=[.21,-.075,.076][j]
		var cover=b.mat(["63382c","183e35","452735"][j],.16,.52)
		for dy in [-.021,.021]:b.box(booklet,Vector3(0,dy,0),Vector3(.456,.008,.308),cover,.003)
		b.box(booklet,Vector3.ZERO,Vector3(.431,.036,.289),paper,.003)
		b.box(booklet,Vector3(-.219,0,0),Vector3(.022,.049,.305),cover,.009)
		for edge in [-.177,.172]:
			b.box(booklet,Vector3(edge,.025,0),Vector3(.002,.001,.242),b.brass)
			b.box(booklet,Vector3(0,.025,edge*.68),Vector3(.351,.001,.002),b.brass)
			for z in [-.108,.108]:
				b.box(booklet,Vector3(edge*1.14,.026,z*1.26),Vector3(.039,.004,.03),b.bronze,.002)
		for z in [-.115,-.096,.096,.115]:
			b.box(booklet,Vector3(-.23,0,z),Vector3(.004,.036,.006),b.bronze,.002)
		var tail=b.group(booklet,Vector3(.062-.047*j,.003,.149))
		tail.rotation.y=.076*j-.11
		b.box(tail,Vector3(0,0,.013),Vector3(.02,.002,.033),b.mat("902f26"))
		b.box(tail,Vector3(0,-.013,.038),Vector3(.02,.002,.033),b.mat("902f26")).rotation.x=1.04
	var lenscase=b.group(self,Vector3(1.448,.153,-.676))
	b.cyl(lenscase,Vector3(0,.044,0),.103,.084,b.iron)
	for y in [.01,.018,.068,.084]:b.ring(lenscase,Vector3(0,y,0),.103,.003,b.brass)
	b.cyl(lenscase,Vector3(0,.087,0),.085,.009,b.bronze)
	b.cyl(lenscase,Vector3(0,.093,0),.065,.005,b.black)
	b.shade(self,Vector3(1.448,.002,-.685),.72,.525)
	for k in 6:
		var tick=b.group(lenscase)
		tick.rotation.y=k*TAU/6.
		b.box(tick,Vector3(0,.067,.103),Vector3(.012,.029,.009),b.bronze,.003)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-43,-40,0)
	sun.light_energy=.077
	sun.light_color=Color("ffc791")

func desk():
	b.box(self,Vector3(0,-.08,0),Vector3(3.92,.1,2.12),b.wood,.018)
	# Continuous lacquer surface. The seam width is filtered in the wood shader.
	var top=b.wood.duplicate()
	top.set_shader_parameter("worktop",true)
	b.box(self,Vector3(0,-.024,0),Vector3(3.93,.048,2.12),top,.0023)
	b.box(self,Vector3(0,-.056,1.064),Vector3(3.947,.11,.041),b.wood,.011)
	b.box(self,Vector3(0,-.067,1.085),Vector3(3.94,.004,.002),b.bronze)
	for side in [-1,1]:
		b.box(self,Vector3(side*1.72,-.63,.0),Vector3(.26,1.08,1.92),b.wood,.012)
	if env==get_viewport().world_3d.environment:b.box(self,Vector3(2,-1.16,0),Vector3(14,.12,11),b.mat("201816"))

func screen(tex,induction=false):
	# A single rigid assembly. The zero plane of this node is the underside of the rubber foot.
	stand=b.group(self,Vector3(-.235,.0025,0) if induction else Vector3.ZERO)
	b.shade(stand,Vector3(0,.002,-.77),1.01,.6)
	b.box(stand,Vector3(0,.009,-.766),Vector3(.644,.018,.315),b.rubber,.008)
	b.box(stand,Vector3(0,.028,-.766),Vector3(.681,.037,.348),b.black,.017)
	b.box(stand,Vector3(0,.046,-.766),Vector3(.659,.012,.329),b.iron,.006)
	b.box(stand,Vector3(0,.031,-.593),Vector3(.615,.004,.003),b.bronze,.001)
	b.box(stand,Vector3(0,.064,-.843),Vector3(.245,.039,.159),b.black,.017)
	b.box(stand,Vector3(0,.347,-.867),Vector3(.161,.568,.091),b.iron,.023)
	b.box(stand,Vector3(0,.256,-.82),Vector3(.112,.351,.012),b.black,.004)
	for x in [-.065,.065]:
		b.box(stand,Vector3(x,.26,-.817),Vector3(.005,.347,.006),b.bronze,.002)
	for x in [-.269,.269]:
		b.cyl(stand,Vector3(x,.053,-.63),.009,.004,b.bronze,-1.,8)
	for i in 3:
		b.box(stand,Vector3(0,.109+.013*i,-.809),Vector3(.073,.004,.004),b.bronze,.001)
	b.box(stand,Vector3(0,.565,-.841),Vector3(.283,.211,.098),b.iron,.016)
	monitor=b.group(stand,Vector3(0,.661,-.724))
	if not induction:monitor.rotation.x=deg_to_rad(-5.)
	b.box(monitor,Vector3(0,0,-.066),Vector3(W+.046,H+.051,.108),b.iron,.026)
	b.box(monitor,Vector3(0,-.01,-.032),Vector3(W+.068,H+.083,.055),b.black,.018)
	b.box(monitor,Vector3(0,0,-.009),Vector3(W+.014,H+.014,.013),b.rubber,.005)
	b.box(monitor,Vector3(.725,-H/2-.024,.0001),Vector3(.022,.005,.002),b.mint,.001)
	b.sign_text(monitor,Vector3(0,-H/2-.025,0),"ИНДУКЦИЯ" if induction else "ОПТИКА","INDUCTION" if induction else "OPTICS",.013,"97948f")
	for x in [-.789,.789]:
		b.face(monitor,Vector3(x,-H/2-.022,-.001),.006,.004,b.steel,8)
	for j in 9:
		b.box(monitor,Vector3(-.735+.017*j,-H*.5-.024,-.001),Vector3(.006,.013,.003),b.rubber,.001)
	var m=ShaderMaterial.new()
	m.shader=preload("res://display.gdshader")
	m.set_shader_parameter("image",tex)
	var q=QuadMesh.new()
	q.size=Vector2(W,H)
	panel=b.put(monitor,q,Vector3.ZERO,m,false)

# A clockwise indexed strip with one shared ring at each station.
func turn(parent,profile,material):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const COUNT=128
	for j in profile.size():
		var p=profile[j]
		var tangent=profile[mini(j+1,profile.size()-1)]-profile[maxi(0,j-1)]
		for k in COUNT:
			var dir=Vector3(sin(k*TAU/COUNT),0,cos(k*TAU/COUNT))
			surface.set_normal((-tangent.y*dir+Vector3.UP*tangent.x).normalized())
			surface.set_uv(Vector2(float(k)/COUNT,float(j)/(profile.size()-1)))
			surface.add_vertex(dir*p.x+Vector3.UP*p.y)
			if j==0:continue
			var a=(j-1)*COUNT+k
			var d=(j-1)*COUNT+(k+1)%COUNT
			for i in [a,d,a+COUNT,d,d+COUNT,a+COUNT]:surface.add_index(i)
	return b.put(parent,surface.commit(),Vector3.ZERO,material)

func lamp():
	var base=b.group(self,Vector3(-1.5,0,-.34))
	b.shade(base,Vector3(0,.002,0),.55,.55)
	for a in [[.015,.203,.029,b.rubber,.202],[.043,.201,.037,b.bronze,.19],[.068,.194,.015,b.brass,.184],[.084,.178,.033,b.iron,.088],[.116,.069,.049,b.bronze,.058],[.148,.048,.03,b.brass,.047]]:
		b.cyl(base,Vector3(0,a[0],0),a[1],a[2],a[3],a[4])
	for i in range(6):
		var angle=i*TAU/6.
		var radial=Vector3(cos(angle),0,sin(angle))
		var up=(Vector3.UP+radial*(.033/.09)).normalized()
		var seat=radial*.134+Vector3.UP*.08363
		b.along(b.cyl(base,seat,.010,.003,b.bronze,-1.,24),up)
		b.along(b.cyl(base,seat+.003*up,.0078,.006,b.brass,-1.,6),up)
	var points=[Vector3(0,.17,0),Vector3(-.17,.669,-.02),Vector3(.18,1.014,.01),Vector3(.285,1.045,.031)]
	for i in 3:
		var a=points[i]
		var c=points[i+1]
		var cross=(c-a).cross(Vector3.BACK).normalized()
		for sign_ in [-1,1]:
			var shift=cross*.031*sign_
			b.bar(base,a+shift,c+shift,.013,b.bronze)
			b.bar(base,a+shift,c+shift,.008,b.brass).position.z+=.009
		b.face(base,a,.054,.072,b.iron)
		b.face(base,a+Vector3.BACK*.041,.042,.016,b.bronze)
		b.face(base,a+Vector3.BACK*.054,.024,.016,b.brass,8)
		b.face(base,a+Vector3.BACK*.064,.01,.006,b.black,8)
		if i<2:
			var spring=b.group(base,a.lerp(c,.52))
			b.along(spring,c-a)
			b.cyl(spring,Vector3.ZERO,.012,.26,b.black)
			# Retain the spring cartridge between the two rails at both ends.
			for side in [-1,1]:
				var pin=spring.position+side*(c-a).normalized()*.128
				b.bar(base,pin-cross*.032,pin+cross*.032,.009,b.iron,24)
				b.face(base,pin,.012,.026,b.bronze)
				b.face(base,pin+Vector3.BACK*.015,.007,.006,b.brass,8)
			for k in 22:b.ring(spring,Vector3(0,k*.011-.117,0),.013,.0029,b.steel)
	var hood=b.group(base,Vector3(.358,.916,.057))
	hood.rotation_degrees=Vector3(-18,0,24)
	b.cyl(hood,Vector3(0,.106,0),.075,.145,b.iron,.068)
	for y in [.049,.066,.173]:b.ring(hood,Vector3(0,y,0),.073,.0032,b.bronze)
	b.ring(hood,Vector3(0,.18,0),.059,.009,b.bronze)
	for i in 12:
		var p=b.group(hood)
		p.rotation.y=i*PI/6
		b.box(p,Vector3(0,.117,.072),Vector3(.014,.064,.005),b.rubber,.002)
	var lampmetal=b.mat("55443b",.73,.27)
	# Turn the bell and rolled lip from continuous profiles. There are no
	# internal end discs, and the diffuser extends behind the rolled brass.
	var bell=[Vector2(.07,.057)]
	for j in 49:
		var t=float(j)/48.
		bell.append(Vector2(.071+.157*sin(t*PI*.5),.05-.208*t))
	bell.append(Vector2(.221,-.159))
	turn(hood,bell,lampmetal)
	b.ring(hood,Vector3(0,-.157,0),.226,.009,b.brass)
	b.ring(hood,Vector3(0,.046,0),.077,.0043,b.bronze)
	var blaze=ShaderMaterial.new()
	blaze.shader=preload("res://reflector.gdshader")
	b.cyl(hood,Vector3(0,-.1585,0),.223,.005,blaze,-1.,128).cast_shadow=0
	b.ball(hood,Vector3(0,-.158,0),Vector3(.165,.102,.165),b.lit("ffdc91",8.)).cast_shadow=0
	# A strain-relieved feedthrough behind the lamp keeps the cord on the tabletop.
	var outlet=Vector3(-.278,.0,-.606)
	b.cyl(base,outlet,.036,.006,b.bronze)
	b.cyl(base,outlet+Vector3.UP*.006,.026,.008,b.rubber)
	b.ring(base,outlet+Vector3.UP*.008,.028,.0024,b.brass)
	var last=Vector3(-.056,.009,-.12)
	var route=[last,Vector3(-.193,.009,-.417),Vector3(-.278,.009,-.281),outlet+Vector3(0,.009,.052)]
	for i in range(1,26):
		var v=route[0].bezier_interpolate(route[1],route[2],route[3],i/25.)
		b.bar(base,last,v,.009,b.rubber)
		last=v
	b.bar(base,last,outlet+Vector3.UP*.012,.009,b.rubber)
	b.ball(base,outlet+Vector3.UP*.013,Vector3.ONE*.025,b.black)

func cup():
	var p=b.group(self,Vector3(-1.198,.001,-.819))
	b.shade(p,Vector3(0,.001,0),.31,.31)
	b.cyl(p,Vector3(0,.102,0),.096,.2,b.bronze,.103)
	b.cyl(p,Vector3(0,.203,0),.1,.003,b.rubber)
	for y in [.012,.19,.205]:b.ring(p,Vector3(0,y,0),.1,.006,b.brass)
	for i in 5:
		var pen=b.group(p,Vector3(rng.randf_range(-.047,.047),.16,rng.randf_range(-.04,.04)))
		pen.rotation.z=(i-2)*.178
		pen.rotation.x=rng.randf_range(-.23,.23)
		b.cyl(pen,Vector3(0,.109,0),.008,.21,b.steel)
		b.cyl(pen,Vector3(0,.205,0),.017,.094,b.mat(["a33422","1c3e40","593e28","946337","282326"][i]),.014,8)
		b.ring(pen,Vector3(0,.165,0),.016,.002,b.brass)

func background():
	var back=b.mat("23232b")
	var walnut=b.wood
	b.box(self,Vector3(-1.57,1.15,-1.78),Vector3(5.,4.9,.13),back)
	b.box(self,Vector3(3.48,1.,-1.78),Vector3(2.,5.,.13),back)
	b.box(self,Vector3(1.7,-.48,-1.78),Vector3(1.6,1.55,.13),back)
	for i in range(-14,6):
		b.box(self,Vector3(i*.164,1.11,-1.702),Vector3(.007,3.,.012),walnut)
	b.box(self,Vector3(0,-.61,-2.14),Vector3(7,1.3,.02),walnut)
	b.box(self,Vector3(-.85,.86,-1.682),Vector3(1.48,1.82,.024),b.mat("151010"))
	var shelf=b.group(self,Vector3(-.85,.0,-1.492))
	for x in [-.73,.73]:
		b.box(shelf,Vector3(x,.84,0),Vector3(.055,1.99,.35),walnut,.006)
	for j in 4:
		var y=.112+j*.419
		b.box(shelf,Vector3(0,y,0),Vector3(1.49,.044,.36),walnut,.006)
		if j==1 or j==0:
			var x0=-.48 if j==0 else .44
			b.box(shelf,Vector3(x0,y+.153,.012),Vector3(.391,.258,.29),b.mat("59433b",.22),.013)
			b.box(shelf,Vector3(x0,y+.257,.012),Vector3(.408,.052,.31),b.bronze,.006)
			b.box(shelf,Vector3(x0,y+.156,.161),Vector3(.16,.058,.009),b.brass,.004)
			b.box(shelf,Vector3(x0,y+.156,.167),Vector3(.139,.041,.002),b.ivory)
			b.sign_text(shelf,Vector3(x0,y+.156,.169),"КОНТАКТЫ" if j==0 else "КАТУШКИ","CONTACTS" if j==0 else "COILS",.016,"38241a")
			for side in [-1,1]:
				b.face(shelf,Vector3(x0+side*.122,y+.159,.161),.013,.013,b.bronze,12)
				b.box(shelf,Vector3(x0+side*.18,y+.067,.159),Vector3(.025,.081,.013),b.bronze,.004)
		b.box(shelf,Vector3(0,y+.004,.18),Vector3(1.48,.006,.003),b.bronze)
		for edge in [-.67,.67]:
			b.box(shelf,Vector3(edge,y-.069,.147),Vector3(.045,.109,.032),b.bronze,.006)
			b.face(shelf,Vector3(edge,y-.049,.165),.012,.011,b.brass,8)
		if j in [1,2]:
			for n in 2:
				vial(shelf,Vector3(-.58+.207*n,y+.023,.055),[.261,.302,.227,.294][2*(j-1)+n],2*(j-1)+n)
		var x=-.249 if j in [0,1,2] else -.687
		var serial=0
		while x<(.205 if j==1 else .641):
			var w=rng.randf_range(.046,.098)
			var h=rng.randf_range(.246,.364)
			var book=b.group(shelf,Vector3(x+w/2,y+.023,.012+rng.randf_range(-.034,.024)))
			var col=["46332a","3a2521","32333a","544234","263833","60443c"][rng.randi()%6]
			var leather=b.mat(col,.17,.48)
			b.box(book,Vector3(0,h/2,-.01),Vector3(w-.012,h-.013,.203),b.mat("a7875b",.07,.77),.004)
			for side in [-1,1]:
				b.box(book,Vector3(side*(w*.5-.004),h/2,0),Vector3(.006,h,.231),leather,.002)
			b.box(book,Vector3(0,h/2,.106),Vector3(w-.003,h,.026),leather,.012)
			b.box(book,Vector3(0,h*.573,.12),Vector3(w*.81,h*.295,.003),b.mat(["251f1b","341f1c","171e26"][serial%3],.1,.56),.001)
			for t in [.029,.047,h*.421,h*.725,h-.05,h-.035]:
				b.box(book,Vector3(0,t,.122),Vector3(w-.007,.004,.004),b.brass if t<.05 else b.bronze,.0017)
			b.sign_text(book,Vector3(0,h*.575,.124),["ОПТ","ТОК","СВЕТ","ФАЗА"][serial%4],["OPT","AMP","LUX","WAVE"][serial%4],.011,"ac915e")
			var seal=b.box(book,Vector3(0,.085,.121),Vector3(.017,.017,.003),b.bronze,.001)
			seal.rotation.z=.785
			serial+=1
			x+=w
	for i in 3:
		var page=b.group(self,Vector3(-1.94+i*.11,.827+i*.186,-1.671+i*.004))
		page.rotation.z=-.12+i*.07
		b.box(page,Vector3.ZERO,Vector3(.37,.491,.003),b.mat("b1936d"))
		b.face(page,Vector3(0,.212,.004),.015,.02,b.bronze)
		for j in 7:
			b.box(page,Vector3(-.04,-.185+j*.014,.003),Vector3(rng.randf_range(.12,.25),.004,.001),b.bronze)
		for x in [.07,.084]:
			b.ring(page,Vector3(0,.041,.003),x,.002,b.bronze).rotation.x=PI/2

func window():
	var frame=b.mat("302524",.23,.39)
	for x in [.973,1.445,1.538,2.01,2.11,2.46]:b.box(self,Vector3(x,1.,-1.621),Vector3(.012,1.3,.019),b.bronze,.004)
	for x in [.92,1.49,2.06,2.52]:
		b.box(self,Vector3(x,1.1,-1.68),Vector3(.045,1.8,.12),frame,.005)
	for y in [.32,.99,1.68]:
		b.box(self,Vector3(1.73,y,-1.68),Vector3(1.62,.054,.12),frame,.004)
	b.box(self,Vector3(1.73,.278,-1.63),Vector3(1.84,.086,.36),b.wood,.011)
	for i in 3:
		vial(self,Vector3(1.186+i*.202,.322,-1.578),[.181,.27,.198][i],i+1)
	b.box(self,Vector3(2,1,-6.7),Vector3(7,6,.05),b.lit("152338",.69))
	for i in 19:
		var p=b.group(self,Vector3(1.24+i*.254,0,-rng.randf_range(3.6,5.9)))
		var h=rng.randf_range(.93,1.79)
		b.box(p,Vector3(0,h*.5,0),Vector3(.367,h,.28),b.mat("0b121f"))
		for j in 24:
			if rng.randf()>.44:continue
			b.box(p,Vector3(.092*(j%3-1),h-.075-.143*floor(j/3.),.145),Vector3(.032,.067,.01),b.lit(["ffad60","71adce","ffc280"][j%3],rng.randf_range(.3,3.1)))
	var rain=ShaderMaterial.new()
	rain.shader=preload("res://rain.gdshader")
	var q=QuadMesh.new()
	q.size=Vector2(1.59,1.4)
	b.put(self,q,Vector3(1.716,1.028,-1.652),rain,false)
	preload("res://botany.gd").new().plant(self,b)

func side_lab(factory,tex):
	b=factory
	rng.seed=1804
	desk()
	screen(tex,true)
	var felt=ShaderMaterial.new()
	felt.shader=preload("res://felt.gdshader")
	b.box(self,Vector3(.0,.001,0),Vector3(2.94,.003,1.97),felt,.001)
	for i in range(-14,15):
		for z in [-.95,.95]:
			b.box(self,Vector3(i*.1,.003,z),Vector3(.002,.0004,.038 if i%5==0 else .016),b.brass)
	for x in [-1.418,1.418]:
		b.box(self,Vector3(x,.003,0),Vector3(.003,.0004,1.91),b.bronze)
		for z in [-.938,.938]:b.cyl(self,Vector3(x,.005,z),.014,.006,b.brass,-1.,8)
	b.box(self,Vector3(.56,1.,-1.785),Vector3(4.18,4.,.139),b.mat("142025"))
	for i in 28:
		b.box(self,Vector3(i*.145-1.52,1.,-1.696),Vector3(.015,3.,.024),b.mat("304045",.35))
	for h in [.22,1.28]:
		b.box(self,Vector3(.51,h,-1.47),Vector3(3.92,.05,.43),b.wood,.006)
		b.box(self,Vector3(.51,h-.026,-1.26),Vector3(3.9,.015,.013),b.brass)
	b.box(self,Vector3(.58,1.238,-1.37),Vector3(3.03,.024,.05),b.lit("87eddd",2.3))
	# Analogue clock, brass index marks and a mechanical minute hand.
	var clock=b.group(self,Vector3(1.108,.88,-1.53))
	b.face(clock,Vector3.ZERO,.307,.083,b.iron,64)
	b.face(clock,Vector3(0,0,.049),.28,.018,b.mat("243338"),64)
	b.ring(clock,Vector3(0,0,.062),.284,.012,b.brass).rotation.x=PI/2
	for j in 60:
		var m=b.group(clock)
		m.rotation.z=j*TAU/60.
		b.box(m,Vector3(0,.245,.063),Vector3(.009,.041 if j%5==0 else .014,.005),b.ivory)
	for i in 2:
		var ptr=b.group(clock)
		ptr.rotation.z=[.82,-1.17][i]
		b.box(ptr,Vector3(0,.07+.022*i,.07+i*.01),Vector3(.011,.184+.062*i,.008),b.brass if i else b.ivory)
	b.face(clock,Vector3(0,0,.09),.018,.016,b.bronze)
	for i in 5:
		vial(self,Vector3(.65+i*.211,.246,-1.442),[.25,.211,.271,.216,.237][i],i)
	# Suspended mint lamp at the right and a brass inspection loupe at the left.
	for x in [1.01,1.51]:
		b.bar(self,Vector3(x,1.08,-.46),Vector3(x,2.4,-.46),.008,b.rubber)
		b.cyl(self,Vector3(x,1.064,-.46),.027,.06,b.brass)
	b.box(self,Vector3(1.26,1.004,-.46),Vector3(.782,.109,.33),b.mat("255354",.52),.038)
	b.box(self,Vector3(1.26,.953,-.46),Vector3(.755,.029,.322),b.brass,.013)
	b.box(self,Vector3(1.26,.939,-.46),Vector3(.71,.018,.27),b.lit("cefff1",4.),.008).cast_shadow=0
	for j in 8:
		b.box(self,Vector3(1.136+j*.036,1.011,-.293),Vector3(.012,.036,.004),b.black,.002)
	for i in 2:
		var drawer=b.group(self,Vector3(1.397,.103+i*.198,-.611))
		b.box(drawer,Vector3.ZERO,Vector3(.679,.19,.393),b.wood,.022)
		b.box(drawer,Vector3(0,0,.197),Vector3(.626,.139,.017),b.mat("513830",.18),.007)
		b.box(drawer,Vector3(0,0,.221),Vector3(.212,.047,.046),b.brass,.009)
		b.box(drawer,Vector3(0,0,.245),Vector3(.146,.034,.004),b.ivory,.002)
		b.sign_text(drawer,Vector3(0,0,.249),["ДЕТАЛИ","КЛЕММЫ"][i],["PARTS","CLAMPS"][i],.016,"292022")
		for x in [-.27,.27]:
			b.face(drawer,Vector3(x,0,.209),.014,.009,b.bronze,8)
			b.box(drawer,Vector3(x,0,.215),Vector3(.016,.004,.002),b.black).rotation.z=x*4.
	# The whole pedestal sits outside the raised mat. The bridge terminates
	# exactly on the outside of the frame, even when the lens tilt changes.
	for x in [1.167,1.601]:
		for z in [-.756,-.466]:
			var bottom=.0025 if x<1.47 else .0
			b.cyl(self,Vector3(x,(.009+bottom)*.5,z),.027,.009-bottom,b.rubber)
	var lens=b.group(self,Vector3(-1.672,0,-.351))
	lens.name="Loupe"
	b.shade(lens,Vector3(0,.0013,0),.44,.43)
	b.cyl(lens,Vector3(0,.009,0),.155,.018,b.rubber,-1.,96)
	turn(lens,[Vector2(.027,.09),Vector2(.042,.083),Vector2(.061,.07),Vector2(.13,.065),Vector2(.138,.06),Vector2(.156,.036),Vector2(.16,.03),Vector2(.16,.017),Vector2(.151,.012)],b.iron)
	for y in [.022,.033]:b.ring(lens,Vector3(0,y,0),.158,.0035,b.brass)
	b.ring(lens,Vector3(0,.067,0),.123,.0025,b.bronze)
	b.cyl(lens,Vector3(0,.092,0),.045,.055,b.bronze,.04)
	b.cyl(lens,Vector3(0,.332,0),.019,.481,b.brass)
	b.cyl(lens,Vector3(0,.201,0),.027,.179,b.iron)
	for y in [.093,.115,.267,.285,.535,.606]:
		b.ring(lens,Vector3(0,y,0),.039 if y<.12 else .027,.004,b.brass)
	var frame=b.group(lens,Vector3(.326,.571,0))
	frame.name="Rim"
	frame.rotation=Vector3(1.264,-.206,0)
	b.ring(frame,Vector3.ZERO,.164,.014,b.brass)
	b.ring(frame,Vector3(0,.003,0),.151,.004,b.bronze)
	var optic=b.glass("c6ebe9",.134)
	optic.cull_mode=BaseMaterial3D.CULL_BACK
	optic.metallic=.025
	optic.roughness=.21
	optic.metallic_specular=.19
	b.cyl(frame,Vector3.ZERO,.152,.009,optic,-1.,96).cast_shadow=0
	var anchor=Vector3(0,.571,0)
	var socket0=frame.transform*Vector3(-.171,0,0)
	var bridge=b.bar(lens,anchor,socket0,.014,b.bronze,36)
	bridge.name="Bridge"
	for v in [anchor,socket0]:
		b.cyl(lens,v,.032,.069,b.iron,-1.,48)
		b.cyl(lens,v+Vector3.UP*.036,.028,.009,b.brass)
		b.cyl(lens,v+Vector3.UP*.046,.016,.013,b.black,-1.,8)
		b.face(lens,v+Vector3.BACK*.029,.017,.013,b.brass)
		b.face(lens,v+Vector3.BACK*.036,.008,.004,b.rubber,8)
	for j in 3:
		var reel=b.group(self,Vector3(-1.37+j*.189,.0025,-.809))
		if j==2:reel.scale.y=.68
		b.cyl(reel,Vector3(0,.109,0),.077,.19,b.bronze)
		for i in 15:b.ring(reel,Vector3(0,.021+i*.011,0),.077,.005,b.brass)
		for y in [.0085,.205]:b.cyl(reel,Vector3(0,y,0),.093,.017,b.iron)
	key=b.spot(self,Vector3(1.245,.914,-.449),Vector3(.56,0,.28),"baffea",2.3,3.8,67.)
	key.light_size=.207
	fill=b.spot(self,Vector3(-1.66,1.6,.01),Vector3(-.57,.0,.12),"ffb66d",1.65,3.88,52.)
	fill.light_size=.158
	b.light(self,Vector3(1.22,.415,-1.162),"ffbb87",.17,1.03)
	b.light(self,Vector3(.58,.994,-1.11),"72ffec",.55,1.73)
	b.light(self,Vector3(-1.248,.57,-.62),"ff9664",.41,1.42)
	b.spot(self,Vector3(.1,1.46,1.93),Vector3(.08,.02,0),"ffdaa9",1.58,4.7,62.,false)

func vial(parent,pos,h,i):
	var v=b.group(parent,pos)
	var glass=b.glass(["8bdde7","ffe1b3","81cedf","d6b3f2","fff0c8"][i],.2)
	var solution=b.mat(["285253","803214","283e64","52365b","765632"][i],.19,.18)
	var r=.081
	var height=h-.069
	b.shade(v,Vector3(0,.001,0),.288,.265)
	b.cyl(v,Vector3(0,height*.5,0),r,height,glass).cast_shadow=0
	b.cyl(v,Vector3(0,height+.014,0),r,.028,glass,.056).cast_shadow=0
	b.ring(v,Vector3(0,.011,0),r-.005,.009,glass)
	b.ring(v,Vector3(0,height,0),r-.003,.005,glass)
	var amount=height*(.45+.32*fmod(i*1.63,1.))
	b.cyl(v,Vector3(0,.01+amount*.5,0),r-.006,amount,solution)
	b.ring(v,Vector3(0,amount+.01,0),r-.009,.003,b.mat(["7bcaca","ec9057","80bced","c0a3de","fed596"][i],.18,.19))
	b.cyl(v,Vector3(0,h-.024,0),.064,.042,b.iron)
	for y in [h-.044,h-.009,h-.002]:b.ring(v,Vector3(0,y,0),.064,.004,b.brass)
	b.cyl(v,Vector3(0,h-.002,0),.063,.008,b.bronze)
	for j in 14:
		var cut=b.group(v)
		cut.rotation.y=j*TAU/14.
		b.box(cut,Vector3(0,h-.026,.064),Vector3(.007,.023,.003),b.bronze)
	v.rotation.y=.12-.09*i
	var tag=b.group(v,Vector3(0,height*.485,r))
	b.box(tag,Vector3.ZERO,Vector3(.096,.052,.006),b.mat("a18560",.07,.6),.003)
	for j in [-1,1]:b.box(tag,Vector3(0,j*.019,.004),Vector3(.089,.003,.001),b.bronze)
	b.print3(tag,Vector3(0,0,.005),["Cu","Fe","Co","Mn","Zn"][i],.021,"271918")
