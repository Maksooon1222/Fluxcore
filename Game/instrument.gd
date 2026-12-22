extends Node3D
var b
var id
var root
var shadow
var sockets={}
var rims={}
var lamp
var moving
var glow
var bulb
var meter=[]
var online=false
var pulse=0.
var sparks=[]
var age=0.
var level
var tag
const SIZE=Vector3(.34,.152,.252)
const INPUT="55efda"
const OUTPUT="ff944a"

func make(factory,i,lab):
	b=factory
	id=i
	level=lab.desk().levels[i]
	var p=lab.desk().pos[i]
	position=Vector3(p[0],0,p[1])
	shadow=b.shade(self,Vector3(0,.002,0),.578,.43)
	root=b.group(self)
	var skin=b.mat(["4e655f","9c6a43","807066","594c79","2e5860","424570","355460","803e2e"][i],.5,.36)
	for x in [-.125,.125]:
		for z in [-.088,.088]:b.cyl(root,Vector3(x,.015,z),.029,.026,b.rubber)
	b.box(root,Vector3(0,.041,0),Vector3(.348,.044,.262),b.iron,.017)
	b.box(root,Vector3(0,.091,0),SIZE-Vector3(.0,.018,.0),skin,.028)
	b.box(root,Vector3(0,.09,.121),Vector3(.313,.125,.02),b.bronze,.009)
	b.box(root,Vector3(0,.091,.131),Vector3(.303,.116,.008),b.black,.004)
	b.box(root,Vector3(0,.155,0),Vector3(.287,.014,.206),b.iron,.006)
	for x in [-.134,.134]:
		for y in [.051,.129]:
			b.face(root,Vector3(x,y,.136),.008,.005,b.steel,8)
			b.box(root,Vector3(x,y,.139),Vector3(.01,.002,.001),b.rubber).rotation.z=1.2+x*4.
		for z in [-.096,.096]:b.cyl(root,Vector3(x,.163,z),.011,.008,b.brass,-1.,8)
	for s in [-1,1]:
		for k in 6:
			b.box(root,Vector3(s*.170,.098,k*.025-.063),Vector3(.003,.051,.011),b.rubber,.001)
	for s in [-1,1]:
		b.box(root,Vector3(.158*s,.091,.087),Vector3(.025,.127,.046),b.iron,.007)
		b.box(root,Vector3(.158*s,.091,-.084),Vector3(.025,.127,.046),b.iron,.007)
		b.box(root,Vector3(.156*s,.104,.116),Vector3(.008,.025,.004),b.brass,.001)
	b.box(root,Vector3(0,.162,.109),Vector3(.179,.006,.026),b.black,.002)
	b.sign_text(root,Vector3(0,.166,.108),"%s  /  %02d"%[lab.NAMES[i].to_upper(),level],"%s  /  %02d"%[lab.TITLES[i].to_upper(),level],.013,"dfc699",true)
	for k in 2:
		var port=i*2+k
		if not lab.has_port(port):continue
		var x=(k*2-1)*.067
		var pos=Vector3(x,.087,.134)
		var mount=b.group(root,pos)
		mount.rotation.x=-.19
		var color=INPUT if k==0 else OUTPUT
		var rim=b.lit(color,1.35)
		rims[port]=rim
		b.face(mount,Vector3(0,0,.006),.042,.015,b.steel,8)
		b.face(mount,Vector3(0,0,.016),.036,.016,b.mat("186b63" if k==0 else "ac3d1c",.35))
		b.face(mount,Vector3(0,0,.025),.029,.005,b.rubber)
		b.ring(mount,Vector3(0,0,.027),.028,.0045,rim).rotation.x=PI/2
		b.face(mount,Vector3(0,0,.027),.019,.004,b.brass)
		b.face(mount,Vector3(0,0,.03),.015,.003,b.mat("090810"))
		sockets[port]=b.group(mount,Vector3(0,0,.032))
		b.sign_text(root,Vector3(x,.135,.138),"ВХОД" if k==0 else "ВЫХОД","IN" if k==0 else "OUT",.011,color)
	# Countersunk collars and insulated case rails.
	for x in [-.153,.153]:
		b.box(root,Vector3(x,.152,0),Vector3(.014,.007,.155),b.bronze,.003)
		for z in [-.063,.063]:b.cyl(root,Vector3(x,.157,z),.004,.004,b.steel,-1.,8)
	for side in [-1,1]:
		b.box(root,Vector3(side*.133,.045,.125),Vector3(.044,.014,.026),b.iron,.003)
	var tx=0. if i>1 else (-.058 if i==0 else .058)
	if i<2:
		b.box(root,Vector3(tx,.091,.137),Vector3(.104,.066,.005),b.rubber,.002)
		tag=b.sign_text(root,Vector3(tx,.096,.141),lab.NAMES[i].to_upper(),lab.TITLES[i].to_upper(),.0124,"89e8cd" if i==0 else "ffbb72")
	for k in 4:
		meter.append(b.box(root,Vector3(tx+(k-1.5)*.018,.048 if i<2 else .077+k*.013,.14),Vector3(.011,.005,.004),b.amber if k<level else b.iron,.001))
		if i>=2:meter[-1].position.x=0.
	match i:
		0:crystal()
		1:collector()
		2:dial()
		_:extra()
	set_active(false)

func crystal():
	var base=b.group(root,Vector3(0,.16,0))
	b.cyl(base,Vector3(0,.015,0),.134,.034,b.bronze,.122,12)
	b.ring(base,Vector3(0,.034,0),.111,.009,b.brass)
	b.cyl(base,Vector3(0,.051,0),.101,.032,b.iron)
	glow=b.lit("23d9ac",1.3)
	b.ring(base,Vector3(0,.069,0),.075,.006,glow)
	b.cyl(base,Vector3(0,.152,0),.098,.206,b.glass("63d7de",.102)).cast_shadow=0
	for k in range(4):
		var g=b.group(base)
		g.rotation.y=k*PI/2+PI/4
		for h in [.051,.254]:
			b.box(g,Vector3(0,h,.113),Vector3(.043,.047,.049),b.bronze,.007)
			b.face(g,Vector3(0,h,.141),.012,.013,b.steel,6)
		b.cyl(g,Vector3(0,.152,.12),.009,.193,b.brass,-1.,8)
		b.cyl(g,Vector3(0,.152,.12),.005,.19,b.steel).position.z+=.006
	b.cyl(base,Vector3(0,.263,0),.121,.036,b.iron,.116,16)
	b.ring(base,Vector3(0,.239,0),.106,.006,b.brass)
	b.ring(base,Vector3(0,.282,0),.108,.007,b.brass)
	b.cyl(base,Vector3(0,.299,0),.093,.031,b.bronze,.051,16)
	b.cyl(base,Vector3(0,.323,0),.044,.018,b.black)
	b.ring(base,Vector3(0,.329,0),.039,.003,b.brass)
	b.cyl(base,Vector3(0,.334,0),.026,.004,glow)
	for i in 12:
		var tab=b.group(base)
		tab.rotation.y=i*TAU/12.
		b.box(tab,Vector3(0,.261,.119),Vector3(.012,.023,.005),b.brass if i%3==0 else b.rubber,.002)
		b.box(tab,Vector3(0,.05,.101),Vector3(.014,.009,.006),glow,.002)
	moving=b.group(base,Vector3(0,.152,0))
	for j in 3:
		var shard=b.group(moving,Vector3((j-1)*.042,-abs(j-1)*.019,0))
		shard.rotation.z=(1-j)*.49
		if j!=1:shard.scale=Vector3.ONE*.67
		for side in [-1,1]:
			var tri=b.cyl(shard,Vector3(0,side*.039,0),.043,.079,glow if side==1 else b.lit("00a99f",.83),.0005,5)
			if side<0:tri.rotation.x=PI
			tri.rotation.y=PI/5. if side<0 else 0.
		for k in 5:
			var a=k*TAU/5.
			var v=Vector3(sin(a)*.043,0,cos(a)*.043)
			for side in [-1,1]:b.bar(shard,v,Vector3(0,side*.079,0),.0014,b.mint,5)
	for k in 10:
		var mote=b.ball(base,Vector3.ZERO,Vector3.ONE*.005,b.mint)
		mote.cast_shadow=0
		sparks.append(mote)
	lamp=b.light(root,Vector3(0,.329,.122),"28ffca",.21,.636)

func collector():
	for row in [[.177,.097,.03,b.bronze],[.199,.078,.021,b.brass],[.224,.062,.032,b.black],[.26,.051,.053,b.bronze]]:
		b.cyl(root,Vector3(0,row[0],0),row[1],row[2],row[3])
	for k in 5:b.ring(root,Vector3(0,.234+k*.012,0),.053,.004,b.brass)
	bulb=ShaderMaterial.new()
	bulb.shader=preload("res://bulb.gdshader")
	b.ball(root,Vector3(0,.385,0),Vector3(.192,.212,.192),bulb).cast_shadow=0
	b.cyl(root,Vector3(0,.305,0),.05,.049,bulb,.076).cast_shadow=0
	glow=b.lit("ffb64a",.42)
	for side in [-1,1]:
		b.bar(root,Vector3(.009*side,.267,0),Vector3(.036*side,.398,0),.0023,b.steel)
		# Fine helical tungsten filament suspended on the glass stem.
		var a=Vector3(.036*side,.398,0)
		for j in range(1,33):
			var t=j/32.
			var turn=t*TAU*7.
			var next=Vector3((1.-t)*.036*side,.398-.041*sin(PI*t)+.0027*sin(turn),.0027*cos(turn))
			b.bar(root,a,next,.0018,glow,7).cast_shadow=0
			a=next
	b.cyl(root,Vector3(0,.307,0),.012,.074,b.glass("fff6db",.42))
	lamp=b.light(root,Vector3(0,.382,.026),"ffa644",.0,.95)
	for x in [-.103,.103]:
		for j in 4:b.box(root,Vector3(x,.163,.028*j-.042),Vector3(.041,.005,.011),b.rubber,.002)

func dial():
	b.cyl(root,Vector3(0,.174,0),.107,.023,b.bronze)
	b.cyl(root,Vector3(0,.19,0),.103,.014,b.iron)
	glow=b.lit("ff8242",.55)
	for i in 23:
		var mark=b.group(root,Vector3(0,.2,0))
		mark.rotation.y=(i-11)*.23+PI
		b.box(mark,Vector3(0,0,.089),Vector3(.005,.004,.021 if i%4==0 else .011),glow if i<14 else b.steel)
	moving=b.group(root,Vector3(0,.237,0))
	b.cyl(moving,Vector3.ZERO,.071,.084,b.black)
	for j in 32:
		var r=j*TAU/32.
		b.cyl(moving,Vector3(.07*cos(r),0,.07*sin(r)),.004,.074,b.iron,-1.,6)
	b.cyl(moving,Vector3(0,.044,0),.064,.006,b.bronze)
	b.cyl(moving,Vector3(0,.049,0),.057,.006,b.iron)
	b.box(moving,Vector3(0,.054,.041),Vector3(.008,.003,.042),b.ivory)
	b.sign_text(moving,Vector3(0,.056,-.015),"Гц","Hz",.023,"bea68a",true)

func extra():
	var g=b.group(root,Vector3(0,.162,0))
	if id==6:
		glow=b.lit("6ac9ff",.52)
		for j in 3:
			var row=b.group(g,Vector3((j-1)*.088,.0,0))
			b.cyl(row,Vector3(0,.032,0),.043,.056,b.bronze,.037,12)
			b.cyl(row,Vector3(0,.105,0),.036,.1,b.glass("94c5ff",.24))
			b.ball(row,Vector3(0,.152,0),Vector3(.072,.067,.072),b.glass("a1dfff",.31))
			for k in 4:
				b.ring(row,Vector3(0,.068+k*.022,0),.027,.004,glow)
			b.cyl(row,Vector3(0,.101,0),.009,.095,b.brass)
			b.cyl(row,Vector3(0,.189,0),.014,.016,b.iron)
			b.ring(row,Vector3(0,.047,0),.042,.005,b.brass)
	elif id==7:
		glow=b.lit("ff8253",.15)
		for k in 9:
			b.box(g,Vector3((k-4)*.03,.065,-.047),Vector3(.015,.133,.085),b.iron,.004)
		var frame=b.group(g,Vector3(0,.09,.04))
		frame.rotation.x=-.25
		b.box(frame,Vector3.ZERO,Vector3(.257,.158,.066),b.bronze,.018)
		b.box(frame,Vector3(0,0,.033),Vector3(.235,.134,.009),b.black,.004)
		b.box(frame,Vector3(0,0,.04),Vector3(.215,.112,.006),b.ivory,.002)
		for j in 19:
			var mark=b.group(frame,Vector3(0,-.077,.046))
			mark.rotation.z=(j-9)*.081
			b.box(mark,Vector3(0,.113,0),Vector3(.003,.018 if j%3==0 else .009,.003),b.black if j<15 else glow)
		moving=b.group(frame,Vector3(0,-.039,.052))
		b.box(moving,Vector3(0,.047,0),Vector3(.004,.1,.004),b.mat("a3220e"))
		b.face(frame,Vector3(0,-.041,.055),.012,.01,b.iron)
		b.box(frame,Vector3(0,0,.061),Vector3(.221,.117,.007),b.glass("edddac",.16),.003)
	elif id==3:
		glow=b.lit("c78aff",.32)
		b.cyl(g,Vector3(0,.018,0),.107,.035,b.bronze,.084,8)
		b.cyl(g,Vector3(0,.039,0),.079,.023,b.black)
		b.ring(g,Vector3(0,.052,0),.072,.004,glow)
		for j in range(3):
			var x=(j-1)*.058
			var h=.168 if j==1 else .127
			b.box(g,Vector3(x,h*.5+.047,0),Vector3(.047,h,.069),b.glass("ab84ff",.45),.006)
			b.box(g,Vector3(x,h*.5+.047,0),Vector3(.027,h-.011,.036),glow,.004)
			b.box(g,Vector3(x,h+.043,0),Vector3(.048,.011,.068),b.brass,.004)
	elif id==4:
		glow=b.lit("64dffe",.26)
		for x in [-.073,.073]:
			b.cyl(g,Vector3(x,.089,0),.061,.171,b.black)
			b.cyl(g,Vector3(x,.096,0),.058,.173,b.iron)
			for k in range(11):
				b.ring(g,Vector3(x,.038+k*.01,0),.06,.005,b.bronze if k%4!=0 else glow)
			b.cyl(g,Vector3(x,.155,0),.064,.024,b.brass)
			b.cyl(g,Vector3(x,.186,0),.041,.019,b.rubber)
			b.cyl(g,Vector3(x,.206,0),.02,.022,b.brass,-1.,8)
		b.box(g,Vector3(0,.206,0),Vector3(.145,.013,.018),b.bronze,.003)
	elif id==5:
		glow=b.lit("90baff",.4)
		b.cyl(g,Vector3(0,.021,0),.089,.041,b.iron,.067,12)
		b.cyl(g,Vector3(0,.052,0),.044,.027,b.bronze)
		moving=b.group(g,Vector3(0,.148,0))
		for j in range(3):
			var part=b.group(moving)
			part.rotation=Vector3(1.47,.38+j*.91,-.39+j*.41)
			b.ring(part,Vector3.ZERO,.106-j*.014,.008,b.brass if j!=1 else b.steel)
			b.ring(part,Vector3.ZERO,.098-j*.014,.003,glow)
		b.ball(moving,Vector3.ZERO,Vector3.ONE*.083,glow)

func set_active(on):
	online=on
	if moving and id==2:moving.rotation.y=3.88 if online else .61

func animate(dt,progress):
	age+=dt
	pulse=move_toward(pulse,.0,dt*3.1)
	if id==0:
		for i in sparks.size():
			var a=i*13.4+age*(1. if online else .32)
			var h=fmod(i*.172+age*(.57 if online else .16),1.)
			sparks[i].position=Vector3(.078*cos(a),.067+h*.16,.078*sin(a))
			sparks[i].scale=Vector3.ONE*.005*sin(h*PI)
		moving.rotation.y+=dt*(1.15 if online else .34)
		moving.position.y=.148+.009*sin(age*2.7)
		glow.emission_energy_multiplier=(1.27 if online else .42)+.17*sin(age*2.9)
		lamp.light_energy=.165*glow.emission_energy_multiplier
	elif id==1:
		glow.emission_energy_multiplier=9.+pulse*9. if online else .09
		bulb.set_shader_parameter("charge",(.79+pulse*.53) if online else .0)
		lamp.light_energy=(.56+.19*pulse+.12*progress) if online else 0.
	else:
		if id==5 and online:moving.rotate_y(1.83*dt)
		if id==7:moving.rotation.z=lerpf(moving.rotation.z,-.46+.28*sin(age*6.) if online else .84,1.-exp(-dt*8.))
		glow.emission_energy_multiplier=(1.1+progress*.58) if online else .13
