extends RefCounted

const NAMES=["Генератор","Сборщик","Импульсник","Призма","Буфер","Эхо","Инвертор","Усилитель"]
const TITLES=["Generator","Collector","Pulser","Prism","Buffer","Echo","Inverter","Amplifier"]
const TEXT_RU=[
	"Питает контур и задаёт базовый темп генерации. Подключите оранжевый выход к входу первого модуля.",
	"Завершает цепь. Направляет готовые частицы на общий склад. Улучшение повышает скорость и шанс редких находок.",
	"Сокращает время цикла, но снижает шанс редких находок. Поставьте перед призмой, чтобы усилить отбор.",
	"Отбирает редкие частицы за счёт скорости. Между импульсником и «Эхом» даёт два эффекта усиления.",
	"Снижает расход энергии всей цепи. Перед импульсником дополнительно ускоряет поток на 14%.",
	"Повторяет импульс, расходуя дополнительную энергию. Сразу после призмы повышает шанс редких находок.",
	"Преобразует часть потока в энергию. Помогает вернуть эффективность, когда цепи не хватает мощности.",
	"Ускоряет поток ценой энергии и части редких находок. Подходит для быстрой сборки обычных частиц."]
const TEXT_EN=[
	"Powers the circuit and sets its base speed. Patch the orange output into the first module.",
	"Ends the circuit and sends particles to shared storage. Upgrades improve speed and the odds of rare finds.",
	"Shortens the cycle at the expense of rarity. Place before a prism to improve selection.",
	"Slows production to select rarer particles. Place between a pulser and an echo to trigger two synergies.",
	"Reduces power draw across the circuit. Place directly before a pulser for an additional 14% speed boost.",
	"Repeats the pulse using extra energy. After a prism it improves the odds of rare finds.",
	"Converts part of the stream into power. Restores efficiency when demand exceeds supply.",
	"Speeds up the stream in exchange for power and rarity. Ideal for collecting common particles quickly."]
const COST=[[0,18,520,1920],[0,78,465,1690],[14,165,720,2400],[152,390,1250,3400],[285,640,1730,3900],[890,1440,3200,6200],[610,1320,2950,4900],[1340,2250,4430,7400]]
const RES=["Пыль материи","Светозерно","Квантовый цветок","Фазовое ядро","Осколок ночи"]
const RARE=["Обычный","Необычный","Редкий","Эпический","Легендарный"]
const PRICE=[2,5,32,175,820]
const COLORS=["c1c7d1","77e1ca","86beff","c5a0ff","ffbf70"]
const FILE="user://workshop3.json"
const PRIOR="user://workshop2.json"
const PRIOR_IMPORTED="user://continuation2.json"
const LEGACY="user://workshop.json"
const IMPORT="user://continuation3.json"
const FREE=18
const WALK_OUT=19
const WALK_BACK=20
const DONE=21
const PORT_STEP={2:[0,0,1],4:[0,0,1],5:[0,1,2],12:[0,1,4],13:[1,0,5],14:[1,1,2]}
var cash=0
var items=[0,0,0,0,0]
var total=0
var sold=0
var desks=[]
var index=0
var settings={"volume":.60,"rain":.50,"quality":2,"full":false,"hints":true,"resolution":0,"language":"ru"}
var stats=[]
var changed=true
var tutorial=0
var slot=FILE
var rng=RandomNumberGenerator.new()

func _init():
	desks.append(starter())
	calculate()

func tr2(ru,en):return en if settings.language=="en" else ru
func title(i):
	if i==-1:return tr2("Кабель","Patch cable")
	if i==-2:return tr2("Стол «Индукция»","Induction bench")
	return tr2(NAMES[i],TITLES[i])
func description(i):
	if i==-1:return tr2("Соединяет выход и вход двух приборов. За каждый конец можно взяться отдельно.","Connects an output to an input on another device. Move each plug independently.")
	if i==-2:return tr2("Второй рабочий стол с инвертором. После покупки выйдите из монитора и нажмите D. Обе установки работают одновременно.","A second bench with an inverter. Leave the terminal and press D to move there. Both circuits run simultaneously.")
	return tr2(TEXT_RU[i],TEXT_EN[i])
func resource(i):return tr2(RES[i],["Matter dust","Lightseed","Quantum bloom","Phase core","Night shard"][i])
func rarity(i):return tr2(RARE[i],["Common","Uncommon","Rare","Epic","Legendary"][i])
func bench(i):return tr2(["Оптика","Индукция"][i],["Optics","Induction"][i])
func money(amount):
	var n=str(int(amount))
	var s=""
	while n.length()>3:
		s=" "+n.right(3)+s
		n=n.left(-3)
	return n+s+" FL"

func guided_port():
	return PORT_STEP.get(tutorial,[])

func cord(i):
	# A physical lead has two ends. A negative port leaves that end on the table.
	var x=[-.63,.44,-.13,.97,-1.11,.26,-.36][i]
	var z=[.669,.669,.813,.827,.825,.917,.917][i]
	var gap=.172 if i<2 else .138
	return {"ends":[-1,-1],"feet":[[x-gap,z],[x+gap,z]]}

func starter(second=false):
	var d={"levels":[1,1,0,0,0,0,0,0],"pos":[[-.54,.085],[.56,.075],[.0,.085],[1.,.1],[-1.035,.13],[.35,-.303],[0.,-.28],[-.33,-.28]],"cords":[cord(0),cord(1)],"links":[],"progress":.0,"count":0}
	if second:
		d.levels[6]=1
		d.pos[0]=[.77,.16]
		d.pos[1]=[-.68,.012]
		d.pos[6]=[.01,.115]
	return d

func desk():return desks[index]

func has_port(port,d=null):
	if d==null:d=desk()
	return port>=0 and port<2*NAMES.size() and port!=0 and port!=3 and d.levels[port>>1]>0

func attached(port,d=null):
	if d==null:d=desk()
	if port>=0:
		for i in d.cords.size():
			var e=d.cords[i].ends.find(port)
			if e>=0:return [i,e]
	return []

func valid(a,c,d=null):
	if d==null:d=desk()
	if not has_port(c,d) or not attached(c,d).is_empty():return false
	if a<0:return true
	if not has_port(a,d) or a%2==c%2 or a>>1==c>>1:return false
	var cur=(a if a%2==0 else c)>>1
	var src=(a if a%2==1 else c)>>1
	for step in NAMES.size():
		if cur==src:return false
		var found=false
		for edge in d.links:
			if edge[0]==cur*2+1:
				cur=edge[1]>>1
				found=true
				break
		if not found:return true
	return false

func insert(i,end,port):
	var wire=desk().cords[i]
	if wire.ends[end]>=0 or not valid(wire.ends[1-end],port):return false
	wire.ends[end]=port
	calculate()
	return true

func unplug(i,end):
	desk().cords[i].ends[end]=-1
	calculate()

func connect_ports(a,c):
	if a<0 or not attached(a).is_empty() or not valid(a,c):return false
	for w in desk().cords:
		if w.ends==[-1,-1]:
			w.ends=[a,c]
			calculate()
			return true
	return false

func rebuild(d):
	d.links=[]
	for w in d.cords:
		var e=w.ends
		if not -1 in e:d.links.append([e[0],e[1]] if e[0]%2 else [e[1],e[0]])

func analyse(d):
	var path=[0]
	for k in NAMES.size():
		var found=false
		for edge in d.links:
			if edge[0]==path.back()*2+1:
				path.append(edge[1]>>1)
				found=true
				break
		if not found or path.back()==1:break
	var on=path.back()==1
	var lv=d.levels
	var demand=10.+lv[1]
	var cap=14.+6.*lv[0]
	var speed=(.145+.055*lv[0])*(.84+.16*lv[1])
	var luck=1.+(lv[1]-1)*.12
	var combos=[]
	for j in range(1,path.size()):
		var i=path[j]
		var n=lv[i]
		var prev=path[j-1]
		match i:
			2:
				speed*=1.22+.16*n
				luck*=.9
				demand+=6+n*2
				if prev==4:
					speed*=1.14
					combos.append(tr2("Разгон","Overdrive"))
			3:
				demand+=4+n*2
				luck+=1.05+.68*n
				speed*=.91
				if prev==2:
					luck+=.8
					combos.append(tr2("Спектр","Spectrum"))
			5:
				demand+=13+n*2
				speed*=1.16+.135*n
				if prev==3:
					luck+=1.15
					combos.append(tr2("Резонанс","Resonance"))
			6:
				cap+=6+n*4
				speed*=.89
			7:
				speed*=1.29+.15*n
				demand+=11+n*3
				luck*=.66
	if 4 in path:
		demand*=.86-.06*lv[4]
		speed*=.96
	var eff=minf(1.,cap/demand)
	var rate=speed*eff if on else 0.
	var probs=[0.,.122+.009*(luck-1.),.007*luck,.00065*luck,.00005*luck]
	probs[0]=1.-probs[1]-probs[2]-probs[3]-probs[4]
	var worth=0.
	for j in 5:worth+=probs[j]*PRICE[j]
	return {"on":on,"rate":rate,"path":path,"watts":demand if on else 0.,"eff":eff if on else 0.,"probs":probs,"income":rate*worth,"cap":cap,"combo":" + ".join(combos)}

func calculate():
	stats.clear()
	for d in desks:
		rebuild(d)
		stats.append(analyse(d))
	changed=true

func tick(dt):
	var event=-1
	for k in desks.size():
		var d=desks[k]
		d.progress+=stats[k].rate*dt
		while d.progress>=.999999999:
			d.progress=maxf(.0,d.progress-1.)
			d.count+=1
			total+=1
			var r=rng.randf()
			for i in 5:
				r-=stats[k].probs[i]
				if r<=0 or i==4:
					items[i]+=1
					if k==index:event=maxi(event,i)
					break
			changed=true
	return event

func value():
	var v=0
	for i in 5:v+=items[i]*PRICE[i]
	return v

func sell(i):
	var v=0
	for j in 5:
		if i<0 or j==i:
			v+=items[j]*PRICE[j]
			items[j]=0
	sold+=v
	cash+=v
	changed=true
	return v

func price(i):
	if i==-1:return 25+15*(desk().cords.size()-2)
	if i==-2:return 3950 if desks.size()==1 else 0
	var l=desk().levels[i]
	return COST[i][l] if l<4 else 0

func blocked(i):
	if price(i)==0:return tr2("Стол открыт","Bench unlocked") if i==-2 else tr2("Максимальный уровень","Maximum level")
	if i==-1 and desk().cords.size()>=7:return tr2("Достигнут предел","Cable limit reached")
	if cash<price(i):return tr2("Не хватает ","Need another ")+money(price(i)-cash)
	return ""

func buy(i):
	var d=desk()
	var cost=price(i)
	if blocked(i)!="":return false
	if i==-2:desks.append(starter(true))
	elif i==-1:d.cords.append(cord(d.cords.size()))
	else:
		if d.levels[i]==0:
			var spot=free_spot()
			if spot.is_empty():
				d.levels[i]=1
				tidy()
				d.levels[i]=0
			else:d.pos[i]=spot
		d.levels[i]+=1
	cash-=cost
	calculate()
	return true

func free_spot():
	var d=desk()
	for z in [.09,-.32,.36,-.10]:
		for x in [.0,.97,-.97,.38,-.38,.71,-.71,1.14,-1.14,.18,-.18,.53,-.53,.89,-.89]:
			var ok=true
			for i in d.levels.size():
				if d.levels[i]<1:continue
				if absf(float(d.pos[i][0])-x)<.305 and absf(float(d.pos[i][1])-z)<.423:
					ok=false
					break
			if ok:return [x,z]
	return []

func tidy():
	var d=desk()
	var order=stats[index].path.duplicate()
	order.erase(1)
	for j in [6,4,2,3,5,7]:
		if d.levels[j]>0 and j not in order:order.append(j)
	order.append(1)
	var gap=minf(.59,2.24/(order.size()-1.))
	for k in order.size():
		d.pos[order[k]]=[gap*(k-(order.size()-1)*.5),.09]
	for i in d.cords.size():
		d.cords[i].feet=cord(i).feet

func snapshot():
	return {"format":4,"cash":cash,"items":items,"total":total,"sold":sold,"desks":desks,"index":index,"settings":settings,"tutorial":tutorial}

func save(path=""):
	if path=="":path=slot
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(snapshot()))
	f.close()
	var dir=DirAccess.open(path.get_base_dir())
	var name=path.get_file()
	if dir.file_exists(name) and dir.rename(name,name+".bak")!=OK:return false
	return dir.rename(name+".tmp",name)==OK

func replace_progress():
	if slot.is_empty():return false
	var f=FileAccess.open(slot+".reset",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(snapshot()))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok:return false
	var dir=DirAccess.open(slot.get_base_dir())
	var name=slot.get_file()
	if not dir:return false
	for suffix in [".bak",".previous",".previous.bak",".previous.tmp",".tmp"]:
		if dir.file_exists(name+suffix) and dir.remove(name+suffix)!=OK:return false
	return dir.rename(name+".reset",name)==OK

func restore(path=FILE):
	for file in [path,path+".bak"]:
		if not FileAccess.file_exists(file):continue
		var data=JSON.parse_string(FileAccess.get_file_as_string(file))
		if typeof(data)!=TYPE_DICTIONARY or int(data.get("format",0)) not in [1,2,3,4]:continue
		if not data.has_all(["desks","index","cash","total","sold","items","settings"]):continue
		if not data.desks is Array or not data.items is Array or not data.settings is Dictionary:continue
		if data.desks.is_empty() or data.items.size()!=5:continue
		var ok=true
		var mine=data.desks.slice(0,2)
		for d in mine:
			if not d is Dictionary or not d.has_all(["levels","pos","links","progress","count"]):
				ok=false
				break
			if data.format==1 and d.levels.size()==6:
				d.levels.append_array([0,0])
				d.pos.append_array([[0.,-.31],[.39,-.31]])
				d.cords=[]
				for i in clampi(int(d.cables),2,5):
					var w=cord(i)
					if i<d.links.size():w.ends=d.links[i]
					d.cords.append(w)
				d.erase("cables")
			if d.levels.size()!=8 or d.pos.size()!=8 or not d.has("cords") or d.cords.size()>7:
				ok=false
				break
			for i in 8:
				if not d.pos[i] is Array or d.pos[i].size()!=2:
					ok=false
					break
				d.levels[i]=clampi(int(d.levels[i]),1 if i<2 else 0,4)
				d.pos[i][0]=clampf(d.pos[i][0],-1.15,1.15)
				d.pos[i][1]=clampf(d.pos[i][1],-.32,.36)
			var wires=d.cords
			d.cords=[]
			d.links=[]
			for w in wires:
				if not w is Dictionary or not w.has_all(["ends","feet"]) or w.ends.size()!=2 or w.feet.size()!=2:
					ok=false
					break
				for j in 2:
					w.ends[j]=int(w.ends[j])
					if not w.feet[j] is Array or w.feet[j].size()!=2:ok=false
				var a=w.ends[0]
				var c=w.ends[1]
				if (a!=-1 and not valid(-1,a,d)) or (c!=-1 and not valid(a,c,d)):ok=false
				d.cords.append(w)
				rebuild(d)
			d.erase("order")
			d.count=int(d.count)
		if not ok:continue
		desks=mine
		index=clampi(int(data.index),0,desks.size()-1)
		cash=int(data.cash)
		total=int(data.total)
		sold=int(data.sold)
		for j in 5:items[j]=int(data.items[j])
		settings.merge(data.settings,true)
		settings.quality=clampi(int(settings.quality),0,2)
		settings.resolution=clampi(int(settings.resolution),0,4)
		tutorial=clampi(int(data.get("tutorial",DONE)),0,DONE)
		if int(data.format)<4 and tutorial>=12:tutorial=DONE
		calculate()
		return true
	return false
