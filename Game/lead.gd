extends Node3D
# A retracting patch lead. The ferrules meter out the sheath. The moving span
# has a guided centreline, damped inertia and unilateral contact constraints.
const N=35
const R=.009
const SWATCH=["bb4227","246d68","b98438","644f78","323038","33618c","7e3437"]
var b
var line=ImmediateMesh.new()
var pts=PackedVector3Array()
var vel=PackedVector3Array()
var plugs=[]
var wire
var material
var settled=0
var lamps=[]
var flash=[0.,0.]
var packet
var speed=.0
var phase=.0
var idx
var bodies=[]
var directions=[Vector3.RIGHT,Vector3.LEFT]
var start_points=[Vector3.ZERO,Vector3.ZERO]
var fresh=true
var lift=-1
var goal=Vector3.ZERO
var magnet=-1
var dirty=true
var footprint=[]
var flow=1.
var under=[]
var bounds=Rect2()
var previous_span=0.
var drums=[]

func setup(factory,data,i,devices):
	b=factory
	wire=data
	idx=i
	phase=.227*i
	bodies=devices
	material=b.mat(SWATCH[i],.08,.46)
	b.put(self,line,Vector3.ZERO,material)
	packet=b.ball(self,Vector3.ZERO,Vector3.ONE*.021,b.lit("ffda9d",1.9))
	packet.cast_shadow=0
	packet.visible=false
	for k in 2:
		var g=b.group(self)
		plugs.append(g)
		var led=b.lit("ffc48a",.09)
		lamps.append(led)
		b.face(g,Vector3(0,0,-.021),.009,.044,b.brass)
		b.face(g,Vector3(0,0,-.035),.0095,.004,b.black)
		b.face(g,Vector3(0,0,-.003),.016,.008,b.steel)
		b.face(g,Vector3(0,0,.026),.021,.052,material)
		b.face(g,Vector3(0,0,.01),.022,.006,led)
		var drum=b.group(g,Vector3(0,0,.035))
		drums.append(drum)
		b.face(drum,Vector3.ZERO,.024,.022,b.iron,14)
		b.face(drum,Vector3(0,0,.004),.0246,.003,b.bronze,14)
		b.box(drum,Vector3(.0,.024,0),Vector3(.006,.002,.018),b.brass,.0006)
		b.face(g,Vector3(0,0,.049),.022,.005,b.brass)
		for j in 4:b.face(g,Vector3(0,0,.056+.007*j),.018-j*.0017,.007,b.rubber)
	pts.resize(N)
	vel.resize(N)

func port(k):
	return bodies[k>>1].sockets[k].position if not is_inside_tree() else to_local(bodies[k>>1].sockets[k].global_position)

func rest(k):
	var f=wire.feet[k]
	return Vector3(f[0],.023,f[1])

func quick_settle():
	dirty=true
	settled=0

func update_wire(dt):
	phase=fposmod(phase+dt*speed*flow,1.)
	packet.visible=speed>0.
	if packet.visible:
		var f=phase*(N-1)
		packet.position=pts[int(f)].lerp(pts[int(f)+1],f-int(f))
	var sleeping=true
	for k in 2:
		var p=wire.ends[k]
		var free=p<0
		var dest=rest(k) if free else port(p)
		var dir=Vector3.RIGHT if k==0 else Vector3.LEFT
		if not free:
			dir=Vector3(0,.19,.982)
		if k==lift:
			dest=goal
			dir=Vector3(0,.19,.982) if magnet>=0 else Vector3(.35 if k==0 else -.35,-.28,.82).normalized()
		var o=plugs[k]
		var t=1. if fresh else 1.-exp(-dt*(34. if k==lift else 26.))
		var v=o.position.lerp(dest,t)
		if not fresh:v=o.position.move_toward(v,dt*4.4)
		var z=directions[k].slerp(dir,t).normalized()
		if v.distance_squared_to(dest)<.0000006:v=dest
		if z.distance_squared_to(dir)<.00001:z=dir
		var x=Vector3.UP.cross(z).normalized()
		directions[k]=z
		o.transform=Transform3D(Basis(x,z.cross(x).normalized(),z),v)
		var pin=v+z*.078
		if pin.distance_squared_to(start_points[k])>.00000001:sleeping=false
		start_points[k]=pin
		flash[k]=maxf(0.,flash[k]-dt*3.4)
		lamps[k].emission_energy_multiplier=(.97 if k==lift else .12)+3.*flash[k]
	if settled>.47:
		for lower in under:
			if lower==self:break
			if lower.settled<=.47 and bounds.intersects(lower.bounds):
				dirty=true
				break
	if not sleeping or dirty:settled=0
	if settled>.47:return
	settled+=dt
	var a=start_points[0]
	var c=start_points[1]
	var span=a.distance_to(c)
	for reel in drums:reel.rotate_z((span-previous_span)*14.)
	previous_span=span
	var amount=clampf(span*.333,.018,.148)
	var ta=a+directions[0]*amount
	var tc=c+directions[1]*amount
	var slack=clampf(.037+.087*span,.044,.156)
	var room=maxf(.0,1.012-maxf(a.z,c.z))
	slack=minf(slack,room)
	var guide=PackedVector3Array()
	guide.resize(N)
	for j in N:
		var t=float(j)/(N-1.)
		var u=sin(t*PI)
		var q=a.bezier_interpolate(ta,tc,c,t)
		q.z+=(u*.72+u*u*.28)*slack
		q.y=maxf(R,q.y-u*u*(.11+.23*span))
		q.z=minf(1.02,q.z)
		guide[j]=q
	# Clear cases along the path. Only the overlapping part of a run is routed.
	# Pick the near side for common front-panel connections.
	footprint.clear()
	for unit in bodies:
		if not unit:continue
		var v=unit.position
		if v.x<minf(a.x,c.x)-.36 or v.x>maxf(a.x,c.x)+.36:continue
		var rect=Rect2(v.x-.154,v.z-.122,.308,.259)
		footprint.append(rect)
		var first=-1
		var last=-1
		for j in range(1,N-1):
			if rect.has_point(Vector2(guide[j].x,guide[j].z)):
				if first==-1:first=j
				last=j
		if first>=0:
			var before=guide[first-1]
			var after=guide[last+1]
			var side=1 if (a.z+c.z)*.5>=v.z else -1
			var zedge=rect.end.y+.023 if side==1 else rect.position.y-.023
			if (before.x-v.x)*(after.x-v.x)>0 and absf(before.z-after.z)>.17:
				var xedge=v.x+(.177 if before.x>v.x else -.177)
				for j in range(first,last+1):guide[j].x=xedge
			else:
				for j in range(first,last+1):guide[j].z=zedge
	for repeat in 5:
		for j in range(1,N-1):
			guide[j]=clip_point(guide[j].lerp((guide[j-1]+guide[j+1])*.5,.53))
	var step=minf(dt,.04)
	var decay=exp(-step*33.)
	for j in N:
		var q=guide[j]
		if fresh or j==0 or j==N-1:
			pts[j]=q
			vel[j]=Vector3.ZERO
		else:
			var diff=pts[j]-q
			var damp=vel[j]+diff*33.
			pts[j]=clip_point(q+(diff+damp*step)*decay)
			vel[j]=(vel[j]-damp*(33.*step))*decay
	for rep in 3:
		for j in range(1,N-1):
			var avg=(pts[j-1]+pts[j+1])*.5
			var t=.72 if (pts[j]-avg).length_squared()>.00032 else .13
			pts[j]=clip_point(pts[j].lerp(avg,t))
	# Preserve a bend at an outside corner, even if a long segment straddles it.
	for rect in footprint:
		for j in range(1,N):
			var p=pts[j-1]
			var q=pts[j]
			if maxf(p.x,q.x)<rect.position.x or minf(p.x,q.x)>rect.end.x:continue
			if maxf(p.z,q.z)<rect.position.y or minf(p.z,q.z)>rect.end.y:continue
			var mid=p.lerp(q,.5)
			if not rect.has_point(Vector2(mid.x,mid.z)):continue
			var edge=rect.end.y+.002 if mid.z>rect.get_center().y else rect.position.y-.002
			if absf(p.z-edge)>absf(q.z-edge) and j>1:
				pts[j-1].z=edge
			elif j<N-1:pts[j].z=edge
	# Resolve crossing leads in a fixed layer order. Only rebuild while a lead moves.
	bounds=Rect2(Vector2(pts[0].x,pts[0].z),Vector2.ZERO)
	for v in pts:bounds=bounds.expand(Vector2(v.x,v.z))
	bounds=bounds.grow(.026)
	var heights=PackedFloat32Array()
	heights.resize(N)
	for lower in under:
		if lower==self:break
		if lower.fresh or not bounds.intersects(lower.bounds):continue
		for i in range(2,N-2):
			var q=pts[i]
			if not lower.bounds.has_point(Vector2(q.x,q.z)):continue
			for j in range(1,N):
				var u=lower.pts[j-1]
				var v=lower.pts[j]
				if q.x<minf(u.x,v.x)-.021 or q.x>maxf(u.x,v.x)+.021 or q.z<minf(u.z,v.z)-.021 or q.z>maxf(u.z,v.z)+.021:continue
				var closest=Geometry3D.get_closest_point_to_segment(q,u,v)
				var d=Vector2(q.x-closest.x,q.z-closest.z).length()
				if d<.021 and absf(closest.y-q.y)<.024:
					heights[i]=maxf(heights[i],closest.y+sqrt(.000441-d*d))
	for i in range(1,N-1):
		pts[i].y=maxf(pts[i].y,maxf(heights[i],maxf(heights[i-1],heights[i+1])*.74))
	fresh=false
	dirty=false
	draw_tube()

func clip_point(q):
	q.y=maxf(R,q.y)
	q.z=clampf(q.z,-.54,1.028)
	if q.y>.23:return q
	for r in footprint:
		if not r.has_point(Vector2(q.x,q.z)):continue
		var mid=r.get_center()
		var dx=q.x-mid.x
		var dz=q.z-mid.y
		if absf(dx)-r.size.x*.5>absf(dz)-r.size.y*.5:
			q.x=r.end.x+.0002 if dx>=0 else r.position.x-.0002
		else:q.z=r.end.y+.0002 if dz>=0 else r.position.y-.0002
	return q

func draw_tube():
	line.clear_surfaces()
	line.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var axis=Vector3.UP
	var normals=[]
	for j in N:
		var tangent=(pts[mini(j+1,N-1)]-pts[maxi(j-1,0)]).normalized()
		if tangent.length_squared()<.2:tangent=Vector3.RIGHT
		var side=tangent.cross(axis).normalized()
		if side.length_squared()<.2:side=tangent.cross(Vector3.BACK if absf(tangent.z)<.9 else Vector3.UP).normalized()
		axis=side.cross(tangent).normalized()
		normals.append([axis,side])
	for i in N-1:
		for j in 11:
			var phi=j*TAU/10.
			for k in [i,i+1]:
				var n=normals[k][0]*cos(phi)+normals[k][1]*sin(phi)
				line.surface_set_normal(n)
				line.surface_add_vertex(pts[k]+R*n)
	line.surface_end()
