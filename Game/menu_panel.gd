extends "res://skin.gd"
# Keep the last frame of the outgoing menu while it fades. Interaction
# returns to the underlying view as soon as the menu is dismissed.
var owner_hud
var g
var kind=""
var tutorial=false
var amount=0.
var opacity=0.
var lift=0.

func setup(hud):
	owner_hud=hud
	g=hud.g
	b=hud.b
	heat=hud.heat
	pressure=hud.pressure

func present(next,dt):
	var showing=next!=""
	amount=move_toward(amount,1. if showing else 0.,dt/(.215 if showing else .155))
	opacity=smoothstep(.0,1.,amount)
	lift=12.*(1.-opacity)
	get_parent().visible=opacity>0.
	var alpha=smoothstep(.18,1.,opacity) if kind in ["settings","confirm"] or next in ["settings","confirm"] else opacity
	get_parent().self_modulate=Color(1.,1.,1.,alpha)
	get_parent().position=Vector2(0,lift)
	if showing:
		kind=next
		clock=owner_hud.clock
		tutorial=owner_hud.tutorial
		lab=g.lab
		queue_redraw()

func _draw():
	hits.clear()
	if kind=="":return
	if kind=="confirm":confirm_dialog()
	else:panel()
	for hit in hits:hit[0].position.y+=lift

func frame_box(r):
	enamel(r.grow(5.),28.,28.,fade(INK,.84))
	enamel(r,24.,24.,Color.WHITE,"panel",BRASS,1.4)
	enamel(r.grow(-6.),19.,19.,Color.TRANSPARENT,"",fade(LINE,.48),1.)
	var pos=r.position+Vector2(61,62)
	glow(pos,92,fade(MINT,.114))
	dial(pos,35,.76,clock*.08)
	crystal(pos,44)

func confirm_dialog():
	frame_box(Rect2(383,250,674,310))
	heading(503,311,l("Начать заново?","Start again?"),31)
	para(431,379,l("Весь прогресс текущей мастерской будет удалён без возможности отмены. Язык, звук и графика сохранятся.","All progress in this workshop will be permanently deleted. Language, audio and graphics settings will be kept."),576,20)
	btn(Rect2(425,464,281,57),l("Отмена","Cancel"),"close","back",21,true)
	btn(Rect2(728,464,286,57),l("Удалить и начать","Delete and start"),"confirm","new",20,true)

func panel():
	var in_game=g.mode=="game"
	var training=in_game and lab.tutorial not in [lab.FREE,lab.DONE]
	var two_files=not in_game and g.has_legacy and not tutorial
	var foot=657
	var r=Rect2(338,44,764,722)
	frame_box(r)
	heading(458,104,l("Управление","Controls") if tutorial else (l("Пауза","Paused") if in_game else l("Настройки","Settings")),33)
	btn(Rect2(765,80,219,46),l("Настройки","Settings") if tutorial else l("Управление","Controls"),"help","gear" if tutorial else "help",18)
	btn(Rect2(1006,80,46,46),"","resume" if in_game else "dismiss","close",24)
	rule(382,159,1055,LINE)
	if tutorial:help_list(training)
	else:settings_list(training or two_files)
	if training:
		btn(Rect2(556,572,328,44),l("Пропустить обучение","Skip tutorial"),"skip","skip",18)
	if two_files:
		txt(390,589,l("Сохранение","Save slot"),20)
		for j in 2:
			var r0=Rect2(726+j*168,568,160,40)
			var active=lab.slot==g.paths[j]
			if active:
				enamel(r0,9.,9.,Color("193127"),"",fade(MINT,.69),1.2)
				txt(r0.position.x,588,str(j+1),19,MINT,r0.size.x,1)
			else:btn(r0,str(j+1),"slot","",19)
	rule(384,foot-24,1053,LINE)
	if in_game:
		btn(Rect2(384,foot,326,59),l("Главное меню","Main menu"),"main","menu",22,true)
		btn(Rect2(730,foot,326,59),l("Выйти из игры","Quit game"),"quit","quit",22,true)
	else:btn(Rect2(512,foot,416,59),l("В главное меню","Back to main menu"),"close","back",22,true)

func help_list(compact):
	var keys=l(["ПКМ + мышь","Колесо","ЛКМ на корпусе","ЛКМ на штекере","ПКМ на штекере","Esc или ПКМ","ЛКМ на экране / Tab","A / D   •   S / W","Пробел","ПКМ в мониторе","F11"],["RMB + mouse","Scroll","LMB on device","LMB on plug","RMB on plug","Esc or RMB","LMB on screen / Tab","A / D   •   S / W","Space","RMB in terminal","F11"])
	var desc=l(["Осмотреть стол","Изменить масштаб","Переместить прибор","Взять, вставить или положить","Отключить один конец","Отменить перенос","Приблизить монитор","Перейти между открытыми столами","Вернуть исходный ракурс","Вернуться к столу","Сменить режим окна"],["Look around","Zoom","Move device","Pick up, insert or put down","Disconnect a plug","Cancel move","Open terminal","Move between unlocked benches","Reset camera","Return to desk","Toggle full screen"])
	for i in 11:
		var y=188+i*35 if compact else 192+i*40
		txt(389,y,keys[i],18,SUB)
		txt(650,y,desc[i],18,LIGHT,397)

func settings_list(compact):
	var s=lab.settings
	for i in 2:
		var k=["volume","rain"][i]
		var y=207+i*59
		var h=heat.get(k,.0)
		var a=owner_hud.slide_value.get(k,s[k])
		var c=SUB.lerp(MINT,h)
		icon(Vector2(407,y),"audio" if i==0 else "rain",24,c)
		txt(440,y,l(["Общая громкость","Шум дождя"],["Master volume","Rain volume"])[i],20)
		line(owner_hud.TRACK_X,y,owner_hud.TRACK_X+owner_hud.TRACK_W,y,INK,7.)
		var p=Vector2(owner_hud.TRACK_X+a*owner_hud.TRACK_W,y)
		line(owner_hud.TRACK_X,y,p.x,y,c,4.)
		glow(p,27+h*11,fade(c,.32))
		draw_circle(p,12.,INK,true,-1,true)
		draw_circle(p,9.5,c,true,-1,true)
		draw_circle(p,6.6,LINE,false,1.,true)
		txt(977,y,"%d%%"%roundi(100.*s[k]),21,c,77,2)
		hits.append([Rect2(owner_hud.TRACK_X-14,y-20,owner_hud.TRACK_W+28,40),k])
	rule(384,306,1053,LINE)
	for i in 4:
		var k=["quality","full","resolution","hints"][i]
		var y=352+i*59 if compact else 361+i*72
		txt(390,y,l(["Качество графики","Полный экран","Размер окна","Подсказки"],["Graphics quality","Full screen","Window size","Hints"])[i],20)
		var c=heat.get(k,.0)
		if i%2==1:
			var a=owner_hud.slide_value.get(k,float(s[k]))
			var r=Rect2(973,y-15,80,30)
			enamel(r,15.,15.,INK.lerp(Color("225441"),a),"",SUB.lerp(MINT,maxf(a,c)),1.4)
			draw_circle(Vector2(989+a*48,y),10.5,LIGHT.lerp(MINT,a),true,-1,true)
			txt(794,y,l("Вкл.","On") if s[k] else l("Выкл.","Off"),18,MINT if s[k] else SUB,157,2)
			hits.append([Rect2(731,y-21,324,42),k])
		else:
			var res=g.SIZES[s.resolution]
			var v=l(["Экономное","Среднее","Высокое"],["Low","Medium","High"])[s.quality] if i==0 else "%d × %d"%[res.x,res.y]
			btn(Rect2(726,y-22,328,44),v,k,"",19)
			icon(Vector2(1020+5*c,y),"next",18,SUB.lerp(MINT,c))
