extends "res://skin.gd"
const CATALOG=[0,1,2,3,4,5,6,7,-1,-2]
var station=0
var badge
var approach=.0
var models
var tab=0
var zoomed=false
var selected=0
var elapsed=0.
var arrive=0.
var reveal=0.
var toast=""
var ttl=0.
var lesson=-1
var lesson_time=.0
var funds=.0
var from_funds=.0
var to_funds=0
var transfer=1.
var focus_id=""

func reset_balance():
	funds=float(lab.cash)
	from_funds=funds
	to_funds=lab.cash
	transfer=1.

func update_balance(dt):
	if to_funds!=lab.cash:
		from_funds=funds
		to_funds=lab.cash
		transfer=.0
	transfer=minf(1.,transfer+dt/.48)
	funds=lerpf(from_funds,float(to_funds),smoothstep(.0,1.,transfer))

func balance():
	var flash=sin(PI*transfer)
	var accent=MINT if to_funds>from_funds else LILAC
	var tint=GOLD.lerp(accent,.72*flash)
	glow(Vector2(1439,48),173.,fade(tint,.073+.13*flash),.39)
	var a=smoothstep(.0,.24,ttl)*(1.-smoothstep(2.07,2.3,ttl))
	txt(1330,45-flash*3.-14*a,lab.money(roundi(funds)),35,tint,223,2)
	if ttl>0.:txt(1326,69+7*(1.-a),toast,20,fade(MINT,a),227,2)

var grain
var previous_tab=0
var guide=false
var tray=861.
func finish():
	var pixels=Image.create(256,256,false,Image.FORMAT_RGBA8)
	var random=RandomNumberGenerator.new()
	random.seed=822
	for j in 256:
		for i in 256:
			var v=random.randf()
			pixels.set_pixel(i,j,Color(v,v,v,1.))
	grain=ImageTexture.create_from_image(pixels)
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED

func setup(lab0,parts,id,textures):
	lab=lab0
	b=parts
	station=id
	models=textures
	if DisplayServer.get_name()!="headless":finish()
	reset_balance()

func repaint():
	queue_redraw()
	get_viewport().render_target_update_mode=SubViewport.UPDATE_ONCE

func motion(pos):
	var key=over(pos)
	if key!=hover:
		hover=key
		repaint()

func set_approach(blend,focused):
	# A short ease during the final part of the existing camera travel.
	# Leave the page in place until the monitor is receding.
	var last=approach
	var t=smoothstep(.48,1.,blend)
	approach=4.*t*(1.-t)
	if not focused and blend<=.74 and tab!=0:
		switch(0)
		arrive=.18
	if last!=approach:repaint()

func animate(dt):
	warm(dt)
	update_balance(dt)
	elapsed+=dt
	ttl=maxf(0.,ttl-dt)
	arrive+=dt
	reveal+=dt
	if lesson!=lab.tutorial:
		lesson=lab.tutorial
		lesson_time=.0
	lesson_time+=dt
	if (zoomed or (station==lab.index and tab==0)) and elapsed>=(.016 if zoomed else .125):
		repaint()
		elapsed=0.

func switch(i):
	previous_tab=tab
	tab=i
	arrive=.0
	hover=""
	ttl=0.
	repaint()

func select(i):
	selected=i
	reveal=.0
	repaint()

func message(s):
	toast=s
	ttl=2.3
	repaint()

func item(ix,p,w,h,alpha=1.):
	if ix>=models.size() or not models[ix]:return
	var tex=models[ix]
	var box=tex.get_size()
	box*=minf(w/box.x,h/box.y)
	draw_texture_rect(tex,Rect2(p-box*.5,box),false,fade(Color.WHITE,alpha))

func model(i,p,w,h,alpha=1.):
	item(i if i>=0 else 7-i,p,w,h,alpha)

func gem(p,i,h):
	var c=Color(lab.COLORS[i])
	glow(p,h*.96,fade(c,.21))
	glow(p,h*.62,fade(c,.13))
	item(10+i,p,h,h)

func decimal(s):
	return l(s.replace(".",","),s)

func header():
	draw_rect(Rect2(0,0,1600,94),Color("0f0b0a96"))
	rule(42,94,1558,BRASS)
	var hub=Vector2(62,47)
	glow(hub,58,fade(MINT,.16))
	dial(hub,31.,.84,.78+.32*sin(clock*.47))
	if badge:
		draw_texture_rect(badge,Rect2(hub-Vector2.ONE*33.,Vector2.ONE*66.),false)
	else:crystal(hub,42)
	wordmark(Vector2(210,48),190)
	balance()
	var names=l(["Статистика","Инвентарь","Магазин"],["Statistics","Inventory","Store"])
	var shift=smoothstep(.0,.32,arrive)
	var x0=375.+lerpf(previous_tab,tab,shift)*301.
	glow(Vector2(x0+135,47),167,fade(MINT,.085),.33)
	for i in 3:
		var key="tab"+str(i)
		var x=375+i*301
		var a=smoothstep(.0,1.,heat.get(key,.0))
		var c=MINT if tab==i else LIGHT.lerp(MINT,a)
		var r=Rect2(x,12,270,69)
		hits.append([r,key])
		if a>.0:glow(r.get_center(),147,fade(MINT,.096*a),.38)
		var offset=(270-b.font.get_string_size(names[i],0,-1,28).x-48)*.5
		var y=47-2*a+3*pressure.get(key,.0)
		icon(Vector2(x+offset+15,y),["stats","box","store"][i],32,c)
		txt(x+offset+48,y-1,names[i],28,c,214)

func _draw():
	hits.clear()
	draw_rect(Rect2(0,0,1600,900),Color("100c0b"))
	glow(Vector2(110,40),1030,Color("9e582e4e"),.88)
	glow(Vector2(1406,888),934,Color("733b242e"),.76)
	glow(Vector2(946,373),793,Color("593c222b"))
	if grain:draw_texture_rect(grain,Rect2(0,0,1600,900),true,Color(1.,.84,.62,.022))
	if station>=lab.desks.size():
		dial(Vector2(800,450),194,.64,.0)
		crystal(Vector2(800,450),230,.99,.77)
		return
	guide=zoomed and station==lab.index and not advice().is_empty()
	tray=800. if guide else 864.
	header()
	var slide=1.-smoothstep(.0,.28,arrive)
	draw_set_transform(Vector2((30. if previous_tab<=tab else -30.)*slide,10.*approach))
	match tab:
		0:stats(lab.stats[station],lab.desks[station])
		1:inventory()
		2:store_view()
	draw_set_transform(Vector2.ZERO)
	if slide+approach>.0:draw_rect(Rect2(0,97,1600,804),fade(INK,.77*slide+.15*approach))
	if guide:tutor()

func advice():
	var t=lab.tutorial
	if t==8:return ["tab1","box",l("Откройте инвентарь. Здесь хранятся находки с обоих столов.","Open Inventory to see the particles from both benches.")]
	if t==9:
		if tab!=1:return ["tab1","box",l("Вернитесь в инвентарь.","Return to Inventory.")]
		return ["sellall","sell",l("Продайте первую находку. Можно продать один вид или весь запас.","Sell your first find. You can sell one type or all of them.")]
	if t in [10,16]:
		var id=2 if t==10 else 0
		if lab.cash<lab.price(id):
			if tab!=1:return ["tab1","box",l("Откройте инвентарь, чтобы продать новые находки.","Open Inventory to sell more finds.")]
			if lab.value()+lab.cash<lab.price(id):
				return ["","power",l("Идёт сбор. Дождитесь новых находок для покупки импульсника.","Wait for more particles to buy the pulser.") if t==10 else l("Дождитесь новых находок для улучшения генератора.","Wait for more particles to upgrade the generator.")]
			return ["sellall","sell",l("Продайте накопленные находки.","Sell the particles you collected.")]
		if tab!=2:return ["tab2","store",l("Откройте магазин оборудования.","Open the equipment store.") if t==10 else l("Цикл стал короче. Откройте магазин для улучшения генератора.","The cycle is shorter. Open the store to upgrade the generator.")]
		if selected!=id:return ["select"+str(id),"store",l("Выберите импульсник в каталоге справа.","Select the pulser in the catalog on the right.") if id==2 else l("Выберите генератор, чтобы увидеть эффект улучшения.","Select the generator to preview the upgrade.")]
		return ["buy"+str(id),"power",l("Купите импульсник, чтобы ускорить контур.","Buy the pulser to speed up the circuit.") if id==2 else l("Улучшите генератор. Он станет мощнее и быстрее.","Upgrade the generator to increase speed and power.")]
	if t in [11,17,lab.WALK_OUT,lab.WALK_BACK]:
		return ["","mouse",l("Нажмите правую кнопку мыши, чтобы вернуться к столу.","Right-click to leave the terminal and return to the desk.")]
	return []

func tutor():
	var prompt=advice()
	if prompt.is_empty():return
	if focus_id!=prompt[2]:
		focus_id=prompt[2]
		lesson_time=.0
	var phase=.45+.55*smoothstep(.0,.21,lesson_time)
	var key=prompt[0]
	for hit in hits:
		if hit[1]==key:
			var outline=hit[0].grow(5.+sin(clock*5.)*2)
			if key.begins_with("select"):
				plate(outline,fade(GOLD,.065*phase),fade(GOLD,phase),13.,2.8)
			else:
				enamel(outline,17. if key.begins_with("tab") else outline.size.y*.5,17.,fade(GOLD,.046*phase),"",fade(GOLD,phase),2.1)
	draw_rect(Rect2(0,815,1600,85),Color("140f0c"))
	rule(42,815,1558,BRASS)
	var offset=0 if lab.tutorial<lab.FREE else -155
	if lab.tutorial<lab.FREE:txt(16,857,"%02d / 18"%(lab.tutorial+1),22,GOLD,188,1)
	icon(Vector2(222+offset,857),prompt[1],31,fade(GOLD,phase))
	txt(255+offset+10*(1-phase),856,prompt[2],24,fade(LIGHT,phase),1280-offset)


func stats(s,d):
	var c=MINT if s.on else GOLD
	var extra=tray-800.
	var y0=353+extra*.51
	var p=Vector2(266,y0+16)
	heading(55,151,l("Контур генератора","Generator circuit"),41)
	var status=l("В работе","Active") if s.on else l("Разомкнут","Open circuit")
	glow(Vector2(650,152),19,fade(c,.48))
	draw_circle(Vector2(650,152),6,c,true,-1,true)
	txt(668,151,status,25,c,161)
	var r=165+extra*.30
	glow(p,r*1.72,fade(c,.082))
	glow(p,r*1.51,Color("d07c3b38"),.71)
	draw_circle(p,r-10,Color("0c0b0a5b"),true,-1,true)
	var start=PI*.678
	var length=1.644*PI
	draw_arc(p,r-11,start,start+length,151,fade(BRASS,.64),1.2,true)
	draw_arc(p,r,start,start+length,151,Color("654a34"),8.0,true)
	for j in 71:
		var v=Vector2.from_angle(start+length*j/70.)
		draw_line(p+v*(r+9),p+v*(r+(21. if j%5==0 else 15.)),fade(GOLD,.87 if j%5==0 else .49),2.1 if j%5==0 else 1.2,true)
	if s.on and d.progress>.0001:
		var angle=start+length*clampf(d.progress,0.,1.)
		draw_arc(p,r,start,angle,148,fade(c,.16),16.,true)
		draw_arc(p,r,start,angle,148,c,7.,true)
		var q=p+Vector2.from_angle(angle)*r
		glow(q,34,fade(c,.61))
		draw_circle(q,6,LIGHT,true,-1,true)
	var h=r*1.43
	glow(p+Vector2(0,h*.46),r*.69,Color("0b0807ed"),.17)
	glow(p-Vector2(0,h*.15),r*.65,fade(MINT,.18))
	model(0,p-Vector2(0,8),h,h)
	txt(p.x-100,p.y+r-19,("%d %%"%int(d.progress*100)) if s.on else l("Пауза","Idle"),36,c,200,1)
	var amounts=[decimal("%.1f / %d "%[s.watts,s.cap])+l("Вт","W"),"%d %%"%roundi(s.eff*100.),decimal("%.2f "%(1./s.rate))+l("с","s") if s.on else "—"]
	var metrics=l(["Потребление","Эффективность","Длительность цикла"],["Power draw","Efficiency","Cycle time"])
	for i in 3:
		var y=y0+(i-1)*(113+extra*.24)
		txt(538,y-12,metrics[i],24,SUB,270)
		txt(536,y+30,amounts[i],36,[GOLD if s.watts>s.cap else LIGHT,c,LIGHT][i],283)
		if i<2:line(538,y+67,790,y+67,LINE)
	var base=572+extra*.75
	line(846,137,846,base-30,LINE,1.35)
	diamond(Vector2(846,y0),5,BRASS)
	heading(901,151,l("Шанс находки","Drop chance"),41)
	var gap=(base-210.)/5.
	for i in 5:
		var y=193+(i+.5)*gap
		if i>0:line(900,y-gap*.5,1544,y-gap*.5,fade(LINE,.68))
		gem(Vector2(944,y),i,gap*.84)
		txt(1014,y,lab.resource(i),27,LIGHT,310)
		txt(1324,y,decimal("%.3f %%"%(s.probs[i]*100.)) if s.on else "—",28,GOLD,218,2)
	rule(42,base,1558,BRASS)
	signal_path(s,d,base)

func cable(a,z,c):
	var points=PackedVector2Array()
	var sag=minf(42.,a.distance_to(z)*.23)
	for i in 49:
		var t=i/48.
		points.append(a.lerp(z,t)+Vector2(0,4*sag*t*(1.-t)))
	for layer in [[13.,Color("160e0a")],[9.,Color("632610")],[5.3,Color("bd5422")],[1.8,Color("faad65")]]:
		draw_polyline(points,layer[1],layer[0],true)
		for j in points.size():points[j].y-=.82
	for q in [a,z]:
		draw_circle(q,7.8,Color("372319"),true,-1,true)
		draw_circle(q,5.9,GOLD,true,-1,true)
		draw_circle(q,3.8,Color("9d4622"),true,-1,true)
	for j in [23,25]:
		var q=points[j]+Vector2(0,2.4)
		draw_line(q-Vector2(0,5),q+Vector2(0,5),GOLD,3.6,true)
	if c==MINT:
		var t=fmod(clock*.53,1.)
		var dot=a.lerp(z,t)+Vector2(0,4*sag*t*(1.-t))
		glow(dot,18,fade(c,.72))
		draw_circle(dot,3.6,LIGHT,true,-1,true)

func signal_path(s,d,base):
	var n=s.path.size()
	var mid=(base+tray)*.5
	heading(56,mid-16,l("Путь сигнала","Signal path"),34,LIGHT,271)
	if s.combo!="":para(57,mid+28,s.combo,237,19,MINT)
	elif not s.on:para(57,mid+29,l("Нет связи со сборщиком","Collector disconnected"),235,20,GOLD)
	else:
		line(58,mid+25,227,mid+25,LINE,1.7)
		icon(Vector2(235,mid+25),"next",13,BRASS)
	var w=minf(411.,1240./n)
	var pos=Vector2.ZERO
	for j in n:
		var id=s.path[j]
		var x=935.+(j-(n-1)*.5)*w
		if n==1:x=487.
		var maxw=minf(w*.71,(tray-base)*.66)
		var h=(tray-base)*.713
		var bottom=tray-46
		var dims=models[id].get_size() if models.size()>id else Vector2.ONE
		dims*=minf(maxw/dims.x,h/dims.y)
		var p=Vector2(x,bottom-dims.y*.5)
		glow(Vector2(x,bottom-12),maxw*.97,Color("c2783d55"),.23)
		glow(Vector2(x,bottom-5),maxw*.61,Color("040302de"),.14)
		model(id,p,maxw,h)
		var socket=Vector2(x,bottom)-Vector2(.065,.221)*dims.x
		if j>0:cable(pos,socket-Vector2(.212*dims.x,0),MINT if s.on else GOLD)
		pos=socket+Vector2(.112*dims.x,1)
		txt(x-w*.47,tray-14,lab.title(id)+"  ·  "+str(d.levels[id]),23,LIGHT,w*.94,1)

func inventory():
	heading(54,159,l("Общий склад","Shared storage"),46)
	txt(725,159,l("Стоимость","Value"),25,SUB,180,2)
	txt(926,159,lab.money(lab.value()),31,GOLD,278)
	btn(Rect2(1240,126,310,64),l("Продать всё","Sell all"),"sellall","sell",24,true)
	var h=tray-237
	for i in 5:
		var x=49+i*304
		var p=Vector2(x+144,236+h*.276)
		var c=Color(lab.COLORS[i])
		var qty=lab.items[i]
		var rect=Rect2(x,231,286,h)
		var a=heat.get("sell"+str(i),.0)
		plate(rect,Color("1d1613c9").lerp(c,.06*a),LINE.lerp(c,.25+.6*a),18.,1.4)
		glow(p,155,fade(c,.093+.05*a))
		dial(p,112,.53+.3*a,PI*.25)
		var size=159.+(h-563)*.28
		gem(p+Vector2(0,3*sin(clock*1.16+i)-4*a),i,size)
		var y=231+h*.526
		txt(x+8,y,lab.resource(i),26,LIGHT,270,1)
		txt(x+10,y+38,lab.rarity(i),22,c,266,1)
		rule(x+21,y+74,x+265,fade(BRASS,.59))
		txt(x+12,y+107,str(qty)+"  ×  "+lab.money(lab.PRICE[i]),23,SUB,263,1)
		txt(x+12,y+143,lab.money(lab.PRICE[i]*qty),30,GOLD if qty else SUB,263,1)
		if qty:btn(Rect2(x+21,tray-87,244,60),l("Продать","Sell"),"sell"+str(i),"sell",24,true)
		else:txt(x+20,tray-58,l("Нет в наличии","Out of stock"),21,fade(SUB,.71),246,1)
func effects(i,n):
	var speed=l("Темп","Speed")
	var rarity=l("Редкость","Rarity")
	var power=l("Мощность","Power")
	var draw=l("Расход","Draw")
	var watts=l(" Вт"," W")
	match i:
		0:return l("Базовый цикл %.2f с","Base cycle %.2f s")%(1./(.145+.055*n))+"    •    "+power+" +%d"%(14+6*n)+watts
		1:return speed+" ×%.2f    •    "%(.84+.16*n)+rarity+" ×%.2f    •    %d"%[1.+(n-1)*.12,10+n]+watts
		2:return speed+" +%d%%    •    "%(22+16*n)+rarity+" −10%%    •    +%d"%(6+2*n)+watts
		3:return l("Редкие +%.2f п.п.","Rare +%.2f pp")%((1.05+.68*n)*.7)+"    •    "+speed+" −9%%    •    +%d"%(4+2*n)+watts
		4:return draw+" −%d%%    •    "%(14+6*n)+speed+" −4%"
		5:return speed+" +%.1f%%    •    "%(16.+13.5*n)+draw+" +%d"%(13+n*2)+watts
		6:return power+" +%d"%(6+4*n)+watts+"    •    "+speed+" −11%"
		7:return speed+" +%d%%    •    "%(29+15*n)+rarity+" −34%%    •    +%d"%(11+n*3)+watts
		-1:return l("Свободный выход  →  свободный вход","Free output  →  free input")
	return l("Независимая цепь и инвертор","Independent circuit and inverter")


func store_view():
	heading(724,153,l("Оборудование","Equipment"),43)
	line(678,133,678,tray-4,LINE,1.35)
	diamond(Vector2(678,(tray+133)*.5),4,BRASS)
	var step=(tray-193.)/5.
	for j in CATALOG.size():
		var id=CATALOG[j]
		var key="select"+str(id)
		var x=723+j%2*425
		var y=200+int(j/2.)*step
		var r=Rect2(x,y,408,step-14)
		var h=r.size.y
		var current=id==selected
		var a=heat.get(key,.0)
		var c=MINT if current else LIGHT
		hits.append([r,key])
		var edge=MINT if current else LINE.lerp(GOLD,.27+a*.73)
		plate(r,Color("193127") if current else Color("211814").lerp(Color("432c1d"),.75*a),edge,13.,1.9 if current else 1.24)
		if current:
			diamond(Vector2(x+388,y+h*.5),5,MINT)
		var p=Vector2(x+77,y+h*.49)
		glow(p,97,fade(MINT if current else BRASS,.149+.09*a),.66)
		glow(p+Vector2(0,h*.37),62,Color("090604e3"),.17)
		model(id,p,132,h*(.877+a*.07))
		txt(x+156,p.y-20,lab.title(id),26,c,221)
		var cost=lab.price(id)
		if cost>0 and (id!=-1 or lab.desk().cords.size()<7):txt(x+156,p.y+22,lab.money(cost),25,GOLD,224)
		else:icon(Vector2(x+168,p.y+22),"check",25,MINT)
	inspect_item(selected)

func inspect_item(i):
	var lv=lab.desk().levels[i] if i>=0 else 0
	var motion_left=1.-smoothstep(.0,.27,reveal)
	var h=tray-482
	var p=Vector2(359,115+h*.49)
	glow(p,374,Color("df863439"),.689)
	glow(p,226,Color("ffb55b20"))
	for j in 2:
		var theta=j*PI
		for radius in [h*.567,h*.595]:
			draw_arc(p,radius,theta-.795,theta+.795,71,fade(BRASS,.43),1.25,true)
		for k in 21:
			var v=Vector2.from_angle(theta+(k-10)*.071)
			draw_line(p+v*h*.598,p+v*(h*.598+(13 if k%5==0 else 6)),fade(GOLD,.64 if k%5==0 else .44),1.4,true)
		diamond(p+Vector2.from_angle(theta)*(h*.6+28.),5.7,GOLD)
	var base=Vector2(359,105+h)
	glow(base,316,Color("f39b5266"),.222)
	for rr in [218.,185.,153.]:
		var ellipse=PackedVector2Array()
		for j in 145:ellipse.append(base+Vector2.from_angle(j*TAU/144.)*Vector2(rr,.165*rr))
		draw_polyline(ellipse,fade(BRASS,.61 if rr>200 else .32),1.45 if rr>200 else 1.07,true)
	glow(base,201,Color("090400e8"),.16)
	if i in [0,1,3,5,6]:glow(p-Vector2(0,h*.17),123,fade([MINT,GOLD,LIGHT,Color("d692ff"),MINT,LIGHT,MINT][i],.17))
	model(i,p+Vector2(0,20.*motion_left),424,h*.974,1.-motion_left*.66)
	var y=tray-316
	heading(56,y,lab.title(i),45,LIGHT,392 if i>=0 else 559)
	if i>=0:
		var spec=l("Ур. ","Lv. ")+str(mini(4,lv+1))
		if lv>0 and lv<4:spec=l("Ур. ","Lv. ")+str(lv)+" → "+str(lv+1)
		txt(454,y+4,spec,26,MINT,173,2)
	para(58,y+57,lab.description(i),573,22,LIGHT.lerp(SUB,.37))
	rule(60,tray-174,627,LINE)
	var specs=decimal(effects(i,mini(4,lv+1))).split("    •    ")
	var w=574./specs.size()
	for j in specs.size():
		var x=58+j*w
		if j>0:line(x,tray-152,x,tray-111,LINE)
		var data=specs[j]
		var k=0
		while k<data.length() and not data[k] in "0123456789−+×":k+=1
		if k>0 and k<data.length():
			txt(x+5,tray-149,data.substr(0,k).strip_edges(),20,SUB,w-10,1)
			txt(x+5,tray-115,data.substr(k),26,MINT,w-10,1)
		else:txt(x+5,tray-131,data,24,MINT,w-10,1)
	rule(60,tray-89,627,LINE)
	var reason=lab.blocked(i)
	var price=lab.price(i)
	var tag=l("Улучшить","Upgrade") if lv else l("Купить","Buy")
	if price>0 and (i!=-1 or lab.desk().cords.size()<7):txt(58,tray-37,lab.money(price),36,GOLD,210)
	var action=Rect2(277,tray-71,353,68)
	if reason=="" and (lab.tutorial>=lab.FREE or (lab.tutorial==10 and i==2) or (lab.tutorial==16 and i==0)):
		btn(action,tag,"buy"+str(i),"power" if lv else "store",26,true)
	else:
		enamel(action,34.,12.,Color("271e18"),"",LINE,1.4)
		icon(Vector2(309,tray-37),"lock",25,SUB)
		txt(340,tray-38,reason if reason!="" else tag,22,SUB,274,1)
