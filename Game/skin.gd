extends Node2D
# Shared drawing primitives. Coordinates are logical pixels, independent of render resolution.
const INK=Color("100d0d")
const LIGHT=Color("fff0d6")
const SUB=Color("ceaf91")
const MINT=Color("80f6c6")
const GOLD=Color("ffca7b")
const LILAC=Color("ff9673")
const LINE=Color("775639")
const PANEL=Color("201813fc")
const BRASS=Color("c99358")
var b
var lab
var hits=[]
var hover=""
var heat={}
var pressure={}
var held_key=""
var finishes={}
var clock=0.
var haze=GradientTexture2D.new()

func _init():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	haze.gradient=Gradient.new()
	haze.gradient.offsets=PackedFloat32Array([0.,.39,1.])
	haze.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.48),Color(1,1,1,0)])
	haze.fill=GradientTexture2D.FILL_RADIAL
	haze.fill_from=Vector2(.5,.5)
	haze.fill_to=Vector2(.5,.0)
	haze.width=256
	haze.height=256

func l(ru,en):return lab.tr2(ru,en)
func fade(c,a):return Color(c,c.a*clampf(a,0.,1.))
func glow(p,r,c,ratio=1.):
	var v=Vector2(r,r*ratio)
	draw_texture_rect(haze,Rect2(p-v,2.*v),false,c)
func over(pos):
	for a in hits:
		if a[0].has_point(pos):return a[1]
	return ""
func touch(key):
	if key!="":pressure[key]=1.

func warm(dt):
	clock+=dt
	if held_key!="" and hover==held_key:
		pressure[held_key]=move_toward(pressure.get(held_key,.0),1.,dt*21.)
	for key in pressure.keys():
		if key!=held_key or key!=hover:
			pressure[key]=move_toward(pressure[key],.0,dt*7.7)
			if pressure[key]<=0.:pressure.erase(key)
	if hover!="":heat[hover]=minf(1.,heat.get(hover,.0)+dt*7.5)
	for key in heat.keys():
		if key!=hover:
			heat[key]-=dt*5.5
			if heat[key]<=0.:heat.erase(key)
func line(x,y,x2,y2,c,w=1.):
	draw_line(Vector2(x,y),Vector2(x2,y2),c,w,true)
func plate(r,fill,edge=Color.TRANSPARENT,cut=12.,weight=1.2):
	var p=r.position
	var q=r.end
	var points=PackedVector2Array([p+Vector2(cut,0),Vector2(q.x,p.y),q-Vector2(0,cut),q-Vector2(cut,0),Vector2(p.x,q.y),p+Vector2(0,cut)])
	draw_colored_polygon(points,fill)
	if edge.a>0:
		points.append(points[0])
		draw_polyline(points,edge,weight,true)
func txt(x,y,s,size=20,col=LIGHT,width=-1,align=0):
	var f=b.font
	size=int(size)
	while width>0 and size>11 and f.get_string_size(s,0,-1,size).x>width:size-=1
	draw_string(f,Vector2(x,y+(f.get_ascent(size)-f.get_descent(size))*.5),s,align,width,size,col)
func para(x,y,s,w,size,col=SUB):
	var row=""
	for word in s.split(" "):
		if b.font.get_string_size(row+" "+word,0,-1,size).x>w:
			txt(x,y,row,size,col)
			y+=size*1.35
			row=""
		row+=(" " if row!="" else "")+word
	txt(x,y,row,size,col)
func stroke(p,k,c,arr,w=2.):
	var v=PackedVector2Array()
	for i in range(0,arr.size(),2):v.append(p+(Vector2(arr[i],arr[i+1])-Vector2(12,12))*k)
	draw_polyline(v,c,w*k,true)

func icon(p,name0,size,c):
	var k=size/24.
	var paths=[]
	match name0:
		"play":
			draw_colored_polygon(PackedVector2Array([p+Vector2(-5,-8)*k,p+Vector2(8,0)*k,p+Vector2(-5,8)*k]),c)
		"new":
			paths=[[12,1,22,6.6,22,17.4,12,23,2,17.4,2,6.6,12,1],[7,12,17,12],[12,7,12,17]]
		"close":paths=[[5,5,19,19],[5,19,19,5]]
		"quit":
			paths=[[11,4,11,2,3,2,3,22,11,22,11,20],[8,12,22,12],[16,6,22,12,16,18]]
		"pause":paths=[[8,4,8,20],[16,4,16,20]]
		"menu":paths=[[1,11,12,2,23,11],[4,9,4,21,9,21,9,14,15,14,15,21,20,21,20,9]]
		"next":paths=[[7,3,16,12,7,21]]
		"back":paths=[[11,4,3,12,11,20],[4,12,22,12]]
		"gear":
			var teeth=PackedVector2Array()
			for i in 8:
				for v in [Vector2(-.39,8.2),Vector2(-.235,8.2),Vector2(-.144,10.6),Vector2(.144,10.6),Vector2(.235,8.2)]:
					teeth.append(p+Vector2.from_angle(PI*.25*i+v.x)*v.y*k)
			teeth.append(teeth[0])
			draw_polyline(teeth,c,1.57*k,true)
			draw_circle(p,3.55*k,c,false,1.7*k,true)
		"power":paths=[[14,1,4,14,11,14,10,23,20,10,13,10,14,1]]
		"box":paths=[[2,7,12,1.8,22,7,22,17,12,22,2,17,2,7,12,12,22,7],[12,12,12,22],[7,4.5,17,9.5]]
		"store":paths=[[2,10,5,3,19,3,22,10,22,12,17,13,12,11,7,13,2,12,2,10],[4,13,4,21,20,21,20,13],[10,21,10,16,14,16,14,21]]
		"stats":
			draw_arc(p,10*k,-PI*.18,PI*1.59,45,c,k*1.8,true)
			paths=[[6,13,10,13,12,8,15,16,17,12,22,12]]
		"move":paths=[[1,12,23,12],[12,1,12,23],[5,8,1,12,5,16],[19,8,23,12,19,16],[8,5,12,1,16,5],[8,19,12,23,16,19]]
		"plug":paths=[[8,2,8,8],[16,2,16,8],[5,8,19,8,19,12,15,17,9,17,5,12,5,8],[12,17,12,23]]
		"mouse":paths=[[9,2,15,2,19,6,19,17,15,22,9,22,5,17,5,6,9,2],[12,3,12,10],[5,10,19,10]]
		"screen":paths=[[2,4,22,4,22,17,2,17,2,4],[12,17,12,21],[6,21,18,21]]
		"tidy":paths=[[2,3,22,3],[4,7,4,16,9,16,9,7,4,7],[15,7,15,21,20,21,20,7,15,7]]
		"lock":
			draw_arc(p-Vector2(0,2*k),5*k,PI,TAU,24,c,2*k,true)
			paths=[[4,10,20,10,20,21,4,21,4,10],[12,14,12,18]]
		"rain":paths=[[7,3,3,13],[14,2,6,22],[20,5,14,20],[22,14,19,22]]
		"audio":
			paths=[[2,9,6,9,12,4,12,20,6,15,2,15,2,9]]
			for r in [6,10]:draw_arc(p,r*k,-.8,.8,20,c,1.9*k,true)
		"help":paths=[[3,7,8,4,12,6,16,4,21,7,21,20,16,18,12,20,8,18,3,20,3,7],[12,6,12,20]]
		"sell":paths=[[3,6,21,6,17,2],[21,18,3,18,7,22],[5,10,5,14],[12,10,12,14],[19,10,19,14]]
		"check":paths=[[2,12,9,19,22,5]]
		"skip":paths=[[3,4,15,12,3,20,3,4],[20,4,20,20]]
	for a in paths:stroke(p,k,c,a,1.68)

func heading(x,y,s,size=41,col=LIGHT,width=-1,align=0):
	txt(x,y+2,s,size,fade(Color.BLACK,col.a*.45),width,align)
	txt(x,y,s,size,col,width,align)

func diamond(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)]),c)

func rule(x,y,end,c=LINE):
	line(x+4,y,end-4,y,c,1.3)
	for px in [x,end]:diamond(Vector2(px,y),3.7,c.lightened(.18))

func dial(p,r,alpha,spin,progress=1.):
	var c=fade(BRASS,alpha)
	draw_arc(p,r,-PI*.5,-PI*.5+TAU*progress,180,c,1.35,true)
	for j in 4:
		var a=spin+j*PI*.5
		draw_arc(p,r*.935,a+.08,a+.08+1.41*progress,50,fade(GOLD,.56*alpha),1.6,true)
		var d=Vector2.from_angle(a)
		diamond(p+d*r*.935,4.4,fade(GOLD,alpha))
	for j in int(96.*progress):
		var dir=Vector2.from_angle(-PI*.5+j*TAU/96.)
		draw_line(p+dir*r*1.025,p+dir*r*(1.109 if j%12==0 else (1.084 if j%4==0 else 1.055)),fade(c,1. if j%4==0 else .7),1.6 if j%4==0 else 1.,true)

# Rounded enamel switches. All actions share the same materials, lighting
# direction and travel. Cache the small one-dimensional material ramps.
func ramp(kind):
	if finishes.has(kind):return finishes[kind]
	var swatches={
		"metal":["ffe2aa","c69463","815434","65472e","ab7950"],
		"cap":["483426","36261b","291e17","221811","362318"],
		"pressed":["221610","302117","392819","392920","442e20"],
		"coin":["fff1c8","edc889","c89560","b08154","dba972"],
		"panel":["36251b","241b15","211912","1e1612","291d16"]
	}
	var colors=PackedColorArray()
	for hex in swatches[kind]:colors.append(Color(hex))
	var ramp_tex=GradientTexture2D.new()
	ramp_tex.width=4
	ramp_tex.height=128
	ramp_tex.fill_to=Vector2(0,1)
	ramp_tex.gradient=Gradient.new()
	ramp_tex.gradient.offsets=PackedFloat32Array([0.,.16,.52,.86,1.])
	ramp_tex.gradient.colors=colors
	finishes[kind]=ramp_tex
	return ramp_tex

func contour(r,left,right):
	var path=PackedVector2Array()
	for j in 4:
		var radius=minf(left if j in [0,3] else right,r.size.y*.499)
		var center=Vector2(r.position.x+radius if j in [0,3] else r.end.x-radius,r.position.y+radius if j<2 else r.end.y-radius)
		var count=13 if radius>13 else 7
		for i in count+1:
			var a=PI+(j+float(i)/count)*PI*.5
			path.append(center+Vector2.from_angle(a)*radius)
	return path

func enamel(r,left,right,color,finish="",edge=Color.TRANSPARENT,weight=1.):
	var path=contour(r,left,right)
	if finish=="":
		draw_colored_polygon(path,color)
	else:
		var uv=PackedVector2Array()
		for q in path:uv.append(Vector2(.5,.005+.99*(q.y-r.position.y)/r.size.y))
		draw_colored_polygon(path,color,uv,ramp(finish))
	if edge.a>0:
		path.append(path[0])
		draw_polyline(path,edge,weight,true)

func bezel(p,r,key,h,down,alpha):
	var tint=fade(Color.WHITE,alpha)
	draw_circle(p,r+2.6,fade(Color("160f0c"),alpha),true,-1,true)
	draw_circle(p,r+2.6,fade(BRASS.lerp(MINT,h),alpha*.53),false,1.,true)
	draw_circle(p+Vector2(0,1.7),r,fade(Color("52311c"),alpha),true,-1,true)
	enamel(Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),r,r,tint,"coin",fade(Color("f4d396"),alpha*.75))
	if h>0.:draw_circle(p,r,fade(MINT,alpha*h*.86),true,-1,true)
	draw_circle(p,r-2.,fade(Color("482b18"),alpha*.41),false,.85,true)
	var ink=Color("2a1b10").lerp(Color("12291f"),h)
	icon(p+Vector2(0,.82),key,r*1.12,fade(Color("fff7d1"),alpha*(.51-.25*down)))
	icon(p,key,r*1.12,fade(ink,alpha))

func btn(r,s,key,symbol="",size=20,display=false,alpha=1.,enabled=true):
	if enabled:hits.append([r,key])
	var h=smoothstep(.0,1.,heat.get(key,.0))
	var down=smoothstep(.0,1.,pressure.get(key,.0))
	var lift=(1.-down)*h*1.5
	var icon_only=s=="" and symbol!=""
	var radius=r.size.y*.5
	var left=radius if symbol!="" else radius*.36
	var right=radius if icon_only else radius*.36
	var depth=3.4 if r.size.y>=56 else 2.4
	var face=Rect2(r.position+Vector2(0,depth*down-lift),r.size)
	var c=face.get_center()
	var bed=Rect2(r.position+Vector2(0,depth),r.size)
	enamel(bed.grow(2.),left+2,right+2,fade(INK,alpha*.8))
	enamel(bed,left,right,fade(Color("54351f"),alpha),"",fade(Color("8e5e3a"),alpha*.69))
	enamel(face,left,right,fade(Color.WHITE,alpha),"metal",fade(Color("96633e"),alpha*.78),1.2)
	var inside=face.grow(-1.65)
	enamel(inside,left-1.65,right-1.65,fade(Color.WHITE,alpha),"cap",fade(Color("422b1b"),alpha*.59),.85)
	if down>.0:enamel(inside,left-1.65,right-1.65,fade(Color.WHITE,alpha*down),"pressed")
	if h>.0:
		enamel(inside,left-1.65,right-1.65,fade(Color("46bf94"),alpha*.14*h),"",fade(MINT,h*alpha*.83),1.6)
		glow(c,face.size.x*.54,fade(MINT,.085*h*alpha),face.size.y/face.size.x)
	var ink=fade(LIGHT.lerp(Color("b2ffe3"),h),alpha)
	if icon_only:
		icon(c,symbol,size,ink)
		return
	var shift=.0
	if symbol!="":
		var hub=face.position+Vector2(radius+2,radius)
		bezel(hub,radius*.665,symbol,h,down,alpha)
		shift=radius*.64
	var width=face.size.x-2.*(radius*2.+7.-shift if symbol!="" else 12.)
	var x=c.x+shift-width*.5
	if display:heading(x,c.y-1,s,size,ink,width,1)
	else:
		txt(x,c.y+1,s,size,fade(Color.BLACK,alpha*.59),width,1)
		txt(x,c.y-.5,s,size,ink,width,1)

# Lightning-shaped gap between two halves of a cut crystal.
func crystal(p,size,phase=1.,alpha=1.):
	var k=size/100.
	var coords=[[-36,-19,7,-53,-9,-8],[-36,-19,-9,-8,-27,12],[-36,-19,-27,12,-32,23],[-27,12,-9,-8,5,-8],[-27,12,5,-8,-17,39],[36,19,-7,53,9,8],[36,19,9,8,27,-12],[36,19,27,-12,32,-23],[27,-12,9,8,-5,8],[27,-12,-5,8,17,-39]]
	var hues=["deffef","87ffd4","259581","50e2b2","199174","20ac88","4bdfad","c8ffdd","80fac2","ffeab3"]
	for i in coords.size():
		var a=coords[i]
		var verts=PackedVector2Array()
		var u=1.-smoothstep(.0,.83,phase-float(i%5)*.04)
		var rot=(i*2.39+1.1)
		for j in [0,2,4]:
			var v=Vector2(a[j],a[j+1]).rotated(sin(rot)*1.7*u)+Vector2.from_angle(rot)*u*(110.+(i%4)*19.)
			verts.append(p+k*v)
		var col=fade(Color(hues[i]),alpha)
		draw_colored_polygon(verts,col)
		verts.append(verts[0])
		draw_polyline(verts,fade(LIGHT,.38*alpha),maxf(.65,k*.55),true)

# Eight custom brass and enamel letters. All outlines, including the optical
# breaks in O and R, share the same two chamfer angles at both display sizes.
const GLYPHS=[
[0,48,0,0,46,0,46,10,12,10,12,20,37,20,33,30,12,30,12,48],
[0,0,12,0,12,38,44,38,44,48,0,48],
[0,0,12,0,12,34,16,38,31,38,35,34,35,0,47,0,47,39,38,48,9,48,0,39],
[-2,0,13,0,24,15,35,0,49,0,31,23,50,48,35,48,23,32,12,48,-3,48,16,23],
[47,0,47,10,16,10,12,14,12,34,16,38,47,38,47,48,9,48,0,39,0,9,9,0],
[21,0,39,0,48,9,48,39,39,48,9,48,0,39,0,9,9,0,19,0,19,10,16,10,12,14,12,34,16,38,32,38,36,34,36,14,32,10,21,10],
[0,0,39,0,47,8,47,25,39,33,34,33,49,48,33,48,18,32,18,23,32,23,35,20,35,13,32,10,12,10,12,48,0,48],
[0,0,46,0,46,10,12,10,12,19,39,19,35,29,12,29,12,38,46,38,46,48,0,48]]
func wordmark(p,w,progress=1.,alpha=1.):
	var k=w/466.
	for i in 8:
		var reveal=smoothstep(i*.067,i*.067+.49,progress)
		if reveal<=0:continue
		var path=GLYPHS[i]
		var pts=PackedVector2Array()
		var colors=PackedColorArray()
		var tint=LIGHT if i<4 else MINT
		var side=Color("88502a") if i<4 else Color("09634c")
		var glint=pow(.5+.5*cos(clock*1.52-i*.65),7.)
		for j in range(0,path.size(),2):
			var y=path[j+1]-24.
			var x=path[j]-y*.181-232.5+i*56.+(27 if i>=4 else 0)
			pts.append(p+k*Vector2(x,y+24.*(1.-reveal)))
			var col=side.lerp(tint,.81-.008*y).lerp(Color.WHITE,.39*glint)
			colors.append(fade(col,alpha*reveal))
		var opacity=alpha*reveal
		if w>300:
			for layer in [6.,4.,2.,1.]:
				var offset=Vector2(-.37*layer,layer)*k
				draw_set_transform(offset)
				draw_colored_polygon(pts,fade(side.lightened((6.-layer)*.055),opacity))
			draw_set_transform(Vector2.ZERO)
			draw_polygon(pts,colors)
			pts.append(pts[0])
			draw_polyline(pts,fade(tint.lightened(.38),opacity*.78),1.25*k,true)
			for j in pts.size()-1:
				if absf(pts[j].y-pts[j+1].y)<.01:
					draw_line(pts[j],pts[j+1],fade(Color.WHITE,opacity*(.33+.46*glint)),1.63*k,true)
		else:
			draw_colored_polygon(pts,fade(tint,opacity))
			pts.append(pts[0])
			draw_polyline(pts,fade(tint,opacity*.72),.67,true)
		if i==5 or i==6:
			# Close the polygon cut inside the counter, with an enamel bridge.
			var bridge=PackedVector2Array()
			var shades=PackedColorArray()
			for v in ([Vector2(17,0),Vector2(23,0),Vector2(23,10),Vector2(17,10)] if i==5 else [Vector2(10,23),Vector2(19,23),Vector2(19,32),Vector2(10,32)]):
				var y=v.y-24.
				var col=side.lerp(tint,.81-.008*y).lerp(Color.WHITE,.39*glint)
				shades.append(fade(col if w>300 else tint,opacity))
				bridge.append(p+k*Vector2(v.x-y*.181-232.5+i*56.+27.,y+24.*(1.-reveal)))
			draw_polygon(bridge,shades)
			if w>300:
				for j in [0,2]:
					draw_line(bridge[j],bridge[j+1],fade(tint.lightened(.38),opacity*.78),1.25*k,true)
					draw_line(bridge[j],bridge[j+1],fade(Color.WHITE,opacity*(.33+.46*glint)),1.63*k,true)
