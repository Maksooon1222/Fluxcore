extends "res://skin.gd"
const TRACK_X=726.
const TRACK_W=241.
const MID=Vector2(720,405)
var g
var note=""
var emblem
var ttl=0.
var paused=false
var tutorial=false
var base_hits=[]
var sheet=preload("res://menu_panel.gd").new()
var badge
var badge_time=.0
var hint_time=.0
var hint_key=""
var slide_value={}
var avoid=.0
const HEAD=["Осмотр","Перемещение","Первый штекер","Отключение","Повторное подключение","Сборка цепи","Первый выпуск","Монитор"]
const HELP=["Поверните колёсико или зажмите ПКМ и сдвиньте мышь.","Зажмите ЛКМ на кристалле и переместите генератор.","ЛКМ перетащите левый штекер красного провода в оранжевый выход.","Нажмите ПКМ на подключённом штекере.","Снова вставьте свободный штекер в оранжевый выход.","Вставьте второй конец красного кабеля во вход сборщика.","Цепь работает. Дождитесь первой находки.","Щёлкните по экрану монитора левой кнопкой мыши."]


const STEPS=["Look around","Move a device","First plug","Disconnect","Reconnect","Close the circuit","First particle","Terminal"]
const TIPS=["Scroll or hold RMB and move the mouse.","Hold LMB on the crystal and move the generator.","Drag the left red plug to OUT with LMB.","Right-click the connected plug.","Plug the loose end back into the orange output.","Drag the other red plug to IN on the collector.","The circuit is live. Wait for the first particle.","Left-click the monitor screen."]

func setup(game):
	g=game
	b=game.b
	lab=g.lab
	var stack=CanvasGroup.new()
	stack.visible=false
	add_child(stack)
	stack.add_child(sheet)
	sheet.setup(self)
	if DisplayServer.get_name()!="headless":
		emblem=preload("res://emblem.gd").new()
		add_child(emblem)
		emblem.setup()
		# Both desk displays share one small render of the real menu emblem.
		badge=preload("res://emblem.gd").new()
		add_child(badge)
		badge.setup(144)
		for screen in g.screens:screen.badge=badge.get_texture()

func msg(s):
	note=s
	ttl=2.7
	queue_redraw()

func reset():
	hits.clear()
	hover=""
	heat.clear()
	pressure.clear()
	held_key=""
	queue_redraw()

func tick(dt,pos):
	var dialog="pause" if paused else g.modal
	sheet.present(dialog,dt)
	hits=sheet.hits if dialog!="" else base_hits
	if emblem and g.mode!="game" and sheet.opacity<1.:emblem.animate(g.intro_time,clock)
	badge_time+=dt
	if badge and not paused and badge_time>=(.016 if g.blend>.55 else .1):
		badge.animate(2.,clock*.78)
		badge_time=.0
	ttl=maxf(.0,ttl-dt)
	hover=over(pos)
	warm(dt)
	var in_way=pos.y>681. and pos.x>379. and pos.x<1060.
	var port=lab.guided_port()
	if (port or lab.tutorial==3) and g.wire_id<0:
		var plug=g.leads[port[0] if port else 0].plugs[port[1] if port else 0]
		var point=g.camera.unproject_position(plug.global_position)
		in_way=in_way or (point.y>678. and point.x>350. and point.x<1080.)
	avoid=lerpf(avoid,1. if in_way else 0.,1.-exp(-dt*17.))
	var key=str(lab.tutorial)+str(g.using_pc)+(g.tip() if lab.tutorial>=lab.FREE else "")
	if key!=hint_key:
		hint_time=.0
		hint_key=key
	hint_time+=dt
	for k in ["volume","rain","full","hints"]:
		var goal=float(lab.settings[k])
		slide_value[k]=lerpf(slide_value.get(k,goal),goal,1.-exp(-dt*23.))
	queue_redraw()

func _draw():
	base_hits.clear()
	# At the terminal the physical screen fills the lens. Composite its native
	# texture after room tonemapping and DOF for clean type at every quality.
	if g.mode=="game" and g.blend>.975 and DisplayServer.get_name()!="headless":
		draw_texture_rect(g.ui.get_viewport().get_texture(),Rect2(0,0,1440,810),false,fade(Color.WHITE,smoothstep(.975,.999,g.blend)))
	if g.mode!="game":
		if sheet.opacity<1.:opening()
		if ttl>0:notice_banner()
	elif not paused:desk()
	if sheet.opacity>0.:
		draw_rect(Rect2(0,0,1440,810),fade(INK,.58*smoothstep(.0,.74,sheet.opacity)))
		glow(MID,635,fade(BRASS,.139*sheet.opacity))

func crown(p,r,a,t,u):
	var arc=smoothstep(.03,1.26,t)
	var settle=1.-arc
	var iris=r*(1.+settle*.8)
	glow(p,iris*2.35,fade(Color("ec9638"),a*.21),.89)
	glow(p,iris*1.35,fade(INK,a*.93))
	glow(p,iris,fade(MINT,a*.21))
	dial(p,iris,.89*a,.32*sin(clock*.47)+.78+1.86*settle,arc)
	for i in 2:
		var s=1.-i*2.
		var rot=s*.21*clock+PI*i
		draw_arc(p,iris*.838,rot,rot+1.36*arc,39,fade(MINT,.58*a),1.6,true)
		var pin=p+Vector2.from_angle(rot+1.36*arc)*iris*.838
		draw_circle(pin,2.,fade(LIGHT,a),true,-1,true)
		glow(pin,15.,fade(MINT,.37*a))
		var tail=iris*(1.15+1.1*arc)
		var far=iris*(1.15+1.86*arc)
		var near=iris*1.15
		line(p.x+near*s,p.y,p.x+far*s,p.y,fade(BRASS,a*.82),1.5)
		line(p.x+(near+14)*s,p.y-7,p.x+tail*s,p.y-7,fade(BRASS,a*.6))
		line(p.x+(near+14)*s,p.y+7,p.x+tail*s,p.y+7,fade(BRASS,a*.6))
		diamond(Vector2(p.x+far*s,p.y),4.,fade(GOLD,a))
		diamond(Vector2(p.x+near*s,p.y),5.,fade(GOLD,a))
		for k in 6:
			var x=p.x+(tail+12+k*7)*s
			if absf(x-p.x)<far-11:line(x,p.y-3,x,p.y+3,fade(BRASS,a*.79))
	if u<1.:
		var opacity=a*(1.-u)
		for j in 3:
			var angle=clock*(.145 if j%2 else -.135)+j*2.09
			draw_arc(p,iris*(1.36+j*.12),angle,angle+arc*1.92,84,fade(BRASS,.41*opacity),1.35,true)
			diamond(p+Vector2.from_angle(angle)*iris*(1.36+j*.12),4,fade(GOLD,.79*opacity))

func opening():
	var t=g.intro_time
	var u=smoothstep(1.88,3.54,t)
	var base_alpha=smoothstep(.35,1.,g.menu_mix)
	var a=base_alpha*(1.-smoothstep(.0,.57,sheet.opacity))
	if a<=0:return
	var exit_shift=(1.-base_alpha)*-40.-6.*sheet.opacity
	var p=Vector2(720,lerpf(320.,128.,u)+exit_shift)
	draw_rect(Rect2(0,0,1440,810),fade(INK,(1.-u)*a))
	glow(MID,587,fade(INK,.92*a),1.19)
	glow(p,557,fade(Color("743917"),a*.24))
	var ignition=smoothstep(.0,.51,t)
	var flash=exp(-absf(t-1.22)*6.)
	for j in 66:
		var theta=j*2.39+clock*.032
		var distance=54.+fmod(397.+37.*j+clock*(11.+5.*(j%3)),397.)
		var v=p+Vector2.from_angle(theta)*distance*Vector2(1.7,.98)
		draw_circle(v,.62+.41*(j%3),fade(GOLD if j%4 else MINT,(.36+.24*sin(j*77.+clock*2.))*ignition*a),true,-1,true)
	var r=lerpf(136.,77.,u)
	crown(p,r,ignition*a,t,u)
	var size=r*1.32*(1.+flash*.08)
	if emblem:
		var span=Vector2.ONE*size*1.41
		draw_texture_rect(emblem.get_texture(),Rect2(p-span*.5,span),false,fade(Color.WHITE,a*ignition))
	else:crystal(p,size,smoothstep(.02,1.14,t),a*ignition)
	glow(p,639,fade(MINT,flash*a*.56),.031)
	glow(p,218,fade(Color.WHITE,flash*a*.25),.11)
	var pos=Vector2(720,lerpf(590.,269.,u)+exit_shift)
	glow(pos,427,fade(INK,.66*a),.23)
	wordmark(pos,lerpf(699.,526.,u),smoothstep(.72,1.92,t),a)
	if u<=.43:return
	var show=smoothstep(.43,1.,u)*a
	var actions=["continue","start","settings","quit"] if g.has_save else ["start","settings","quit"]
	var titles={"continue":l("Продолжить","Continue"),"start":l("Новая игра","New game"),"settings":l("Настройки","Settings"),"quit":l("Выход","Quit")}
	var symbols={"continue":"play","start":"new","settings":"gear","quit":"quit"}
	for i in actions.size():
		var key=actions[i]
		var phase=smoothstep(i*.09,.73+i*.09,smoothstep(.43,1.,u))*a
		if phase<=.001:continue
		var y0=341+i*83+(1.-phase)*(6. if sheet.opacity>0. else 22.)+(29 if not g.has_save else 0)
		var box=Rect2(511,y0,418,63)
		btn(box,titles[key],key,symbols[key],26,true,phase,g.mode=="main" and g.modal=="")
	var y=715 if g.has_save else 670
	glow(Vector2(720,y),232,fade(INK,.95*show),.37)
	for side in [-1,1]:rule(720+side*111,y,720+side*191,fade(BRASS,show))
	diamond(Vector2(720,y),4.4,fade(GOLD,show))
	for i in 2:
		var id=["ru","en"][i]
		var on=lab.settings.language==id
		var c=MINT if on else SUB.lerp(LIGHT,heat.get(id,.0))
		var x=630+i*102
		txt(x,y,id.to_upper(),21,fade(c,show),78,1)
		if on:glow(Vector2(x+39,y),47,fade(MINT,.13*show),.56)
		if g.mode=="main" and g.modal=="":hits.append([Rect2(x,y-24,78,50),id])

func notice_banner():
	var w=b.font.get_string_size(note,0,-1,18).x+71
	var x=720.-w*.5
	var a=smoothstep(.0,.25,ttl)
	plate(Rect2(x,26,w,44),fade(PANEL,a),fade(MINT,a*.5),10.)
	txt(x,48,note,18,fade(MINT,a),w,1)

func guide(v,r,color):
	var p=g.camera.unproject_position(v)
	var radius=r+2.*sin(clock*5.)
	draw_arc(p,radius,0,TAU,50,Color("1b120dcc"),5.,true)
	draw_arc(p,radius,0,TAU,50,Color(color),2.,true)
	var tip=p-Vector2(0,radius+6.+2.*sin(clock*5.))
	draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(-7,-9),tip+Vector2(7,-9)]),Color(color))

func instructions(t):
	if t<8:return [l(HEAD,STEPS)[t],l(HELP,TIPS)[t],["mouse","move","plug","plug","plug","plug","power","screen"][t]]
	match t:
		12:return [l("Новый участок цепи","Extend the circuit"),l("Перетащите красный штекер из сборщика во вход импульсника.","Drag the red plug from the collector to the pulser input."),"plug"]
		13:return [l("Второй кабель","Second cable"),l("Вставьте выделенный штекер в оранжевый выход импульсника.","Drag the highlighted plug to the orange pulser output."),"plug"]
		14:return [l("Замкните цепь","Close the circuit"),l("Подключите свободный конец к бирюзовому входу сборщика.","Connect the other end to the teal collector input."),"plug"]
		15:return [l("Проверка контура","Check the circuit"),l("Откройте монитор и проверьте путь сигнала и время цикла.","Open the terminal and check the signal path and cycle time."),"stats"]
		lab.WALK_OUT:return [l("Стол «Индукция»","Induction bench"),l("Нажмите D или →, чтобы перейти ко второму столу.","Press D or → to walk to your second bench."),"next"]
		lab.WALK_BACK:return [l("Возвращение","Return trip"),l("Нажмите A или ←. Обе установки работают одновременно.","Press A or ←. Both benches can run at the same time."),"back"]
	return [l("Монитор","Terminal"),l("Щёлкните по экрану, чтобы продолжить обучение.","Click the screen to continue the tutorial."),"screen"]

func desk():
	if g.using_pc or g.blend>.09 or g.walking:return
	var t=lab.tutorial
	var target=lab.guided_port()
	if g.wire_id>=0:
		for o in g.devices:
			if not o:continue
			for k in o.sockets.keys():
				if g.compatible(k):guide(g.socket(k),22 if k==g.over_port else 18,MINT if k%2==0 else GOLD)
	var learning=t not in [lab.FREE,lab.DONE]
	if learning:
		if target and g.wire_id<0:guide(g.leads[target[0]].plugs[target[1]].global_position,21,GOLD)
		match t:
			1:guide(g.devices[0].root.to_global(Vector3(0,.29,0)),50,GOLD)
			3:
				if g.wire_id<0:guide(g.leads[0].plugs[0].global_position,21,GOLD)
			6:guide(g.devices[1].to_global(Vector3(0,.37,0)),39,MINT)
			7,8,9,10,11,15,16,17:guide(g.room.monitor.global_position,43,MINT)
		var data=instructions(t)
		var a=smoothstep(.0,.32,hint_time)
		var y=739+(1.-a)*12
		var c=GOLD if t<6 or target else MINT
		var x=406.+avoid*355. if target or t==3 else 406.
		plate(Rect2(x,y-37,628,82),fade(PANEL,.96*a),fade(c,.48*a),14.)
		icon(Vector2(x+45,y+3),data[2],35,fade(c,a))
		txt(x+89,y-13,data[0],19,fade(c,a))
		txt(x+89,y+17,data[1],17,fade(LIGHT,a),520)
		var n=t+1 if t<lab.FREE else t-lab.FREE
		var count=18 if t<lab.FREE else 2
		txt(x+464,y-12,"%02d / %02d"%[n,count],17,fade(SUB,a),138,2)
		var ratio=lab.desk().progress if t==6 else .0
		draw_arc(Vector2(x+45,y+3),27.,-PI*.5,-PI*.5+TAU*(n-1+maxf(.17,ratio))/count,60,fade(c,.83*a),1.7,true)
	else:
		var s=g.tip()
		if s!="":
			var w=b.font.get_string_size(s,0,-1,17).x+51
			var a=smoothstep(.0,.16,hint_time)*(1.-avoid*.9)
			plate(Rect2(720-w/2.,742,w,44),fade(PANEL,.93*a),fade(LINE,a),11.)
			txt(720-w/2.,764,s,17,fade(LIGHT,a),w,1)
	if ttl>0:notice_banner()
	if (lab.settings.hints or learning) and (avoid<.45 or (not target and t!=3)):
		btn(Rect2(1242,742,174,44),l("Esc   Пауза","Esc   Pause"),"pause","pause",16)
