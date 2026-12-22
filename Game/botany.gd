extends RefCounted
var b
var root
var rng=RandomNumberGenerator.new()
var greens=[]
var blades=[]
var stalk

# Cordate leaf surface. Each side folds along the midrib. Base lobes curl
# back towards the petiole, with a taper, twist and a drooping drip tip.
func surface(u,t,phase):
	var a=absf(u)
	var lobe=exp(-pow((t-.155)*6.5,2.))
	var wave=sin(21.*t+phase+u*1.7)
	var breadth=pow(maxf(.00001,sin(PI*pow(t,.73))),.72)*(.396-.166*t)
	var x=u*breadth*(1.+.041*wave+.08*u*cos(phase))+.068*sin(t*PI)*sin(phase)
	var y=-t+.164*pow(a,1.36)*lobe-.024*wave*a*a*sin(PI*t)
	var z=.172*sin(PI*t)-.19*t*t*t+.052*a*sin(PI*t)+.085*u*sin(t*4.+phase)+.013*sin(t*31.+phase)*a
	z+=.017*exp(-a*12.)*sin(t*PI)
	return Vector3(x,y,z)

func blade(phase):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 21:
		for col in 13:
			var u=(col-6.)/6.
			var t=row/20.
			var point=surface(u,t,phase)
			var tangent=surface(u+.01,t,phase)-surface(u-.01,t,phase)
			var axis=surface(u,minf(1.,t+.003),phase)-surface(u,maxf(.0,t-.003),phase)
			var normal=axis.cross(tangent).normalized()
			if row==0 or row==20:normal=Vector3.BACK
			st.set_normal(normal)
			st.set_uv(Vector2(.5+u*.5,t))
			st.add_vertex(point)
			if row>0 and col>0:
				var n=row*13+col
				for i in [n-14,n-13,n,n-14,n,n-1]:st.add_index(i)
	return st.commit()

func stem(a,d,r):
	b.bar(root,a,d,r,stalk,8)

func leaf(p,angle,tilt,length0,yaw):
	var o=b.put(root,blades[rng.randi()%blades.size()],p,greens[rng.randi()%greens.size()])
	o.rotation=Vector3(tilt,yaw,angle)
	o.scale=Vector3.ONE*length0

func plant(where,parts):
	b=parts
	root=where
	rng.seed=417
	stalk=b.mat("536331",.08,.56)
	for i in 7:blades.append(blade(i*.913))
	for i in 5:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://foliage.gdshader")
		mat.set_shader_parameter("green",Color(["3a742f","526e26","497932","2a6540","607b37"][i]))
		mat.set_shader_parameter("seed",i*1.79)
		greens.append(mat)
	for i in 3:
		var base=Vector3(1.045+.113*i,1.71,-1.34+.035*i)
		var prev=base
		for j in range(1,[39,27,19][i]):
			var v=base+Vector3(.049*sin(j*.32+i)+.026*cos(j*.53),-.031*j,.045*sin(j*.47)+.023*i)
			stem(prev,v,.005-.000065*j)
			prev=v
			if j%3!=1:continue
			var side=1. if j%6==1 else -1.
			var petiole=v+Vector3(.047*side,.019,.016)
			var next=petiole+Vector3(.022*side,-.009,.019)
			stem(v,petiole,.0028)
			stem(petiole,next,.0023)
			leaf(next,side*rng.randf_range(.26,1.13),rng.randf_range(-.36,.3),rng.randf_range(.124,.183)*(1.-.006*j),rng.randf_range(-.62,.62))
	var foot=Vector3(1.979,.322,-1.567)
	var pottery=b.mat("865037",.14,.42)
	b.shade(root,foot+Vector3.UP*.002,.37,.31)
	b.cyl(root,foot+Vector3.UP*.014,.131,.028,pottery,.14)
	b.cyl(root,foot+Vector3.UP*.11,.092,.183,pottery,.131)
	b.ring(root,foot+Vector3.UP*.19,.131,.013,pottery)
	b.ring(root,foot+Vector3.UP*.159,.123,.0025,b.brass)
	b.cyl(root,foot+Vector3.UP*.202,.121,.005,b.mat("231512"))
	for i in 17:
		var angle=i*2.39996
		var d=Vector3(cos(angle),0,sin(angle))
		var a=foot+Vector3.UP*.203+d*.039
		var h=rng.randf_range(.08,.33)
		var l=rng.randf_range(.064,.207)
		var last=a
		for k in range(1,6):
			var t=k*.2
			var v=a+d*l*pow(t,1.7)+Vector3.UP*h*sin(t*1.83)
			stem(last,v,.0038)
			last=v
		leaf(last,cos(angle)*rng.randf_range(.88,1.67),-.42*sin(angle),rng.randf_range(.148,.231),rng.randf_range(-.9,.9))
	b.light(root,Vector3(1.48,1.06,-.946),"ffcf91",.15,1.03)
	b.light(root,Vector3(2.07,.978,-1.324),"a4ceff",.19,1.13)
