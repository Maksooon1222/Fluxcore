extends SceneTree
var Lab=load("res://lab.gd")
var lab=Lab.new()
var checks=0
var count=0
var errors=0

func verify(ok,info):
	checks+=1
	if not ok:
		errors+=1
		if errors<10:push_error(str(info))

func enumerate(prefix,remaining):
	var d=lab.desk()
	var prev=0
	for w in d.cords:w.ends=[-1,-1]
	lab.calculate()
	for k in prefix:
		verify(lab.connect_ports(2*prev+1,2*k),prefix)
		verify(not lab.stats[lab.index].on and lab.stats[lab.index].rate==0.,prefix)
		prev=k
	verify(lab.connect_ports(2*prev+1,2),prefix)
	var stats=lab.stats[lab.index]
	verify(stats.on and stats.rate>0 and stats.eff<=1.,prefix)
	var sum=0.
	for p in stats.probs:
		verify(p>=0 and p<=1,prefix)
		sum+=p
	verify(absf(sum-1.)<.00001,prefix)
	for i in d.links.size():
		var pair=d.cords[i].ends.duplicate()
		for e in 2:
			lab.unplug(i,e)
			verify(not lab.stats[lab.index].on,prefix)
			verify(lab.insert(i,e,pair[e]),prefix)
			verify(lab.stats[lab.index].on,prefix)
	count+=1
	for k in remaining:
		var rest=remaining.duplicate()
		rest.erase(k)
		enumerate(prefix+[k],rest)

func _initialize():
	lab.cash=1000000
	lab.total=5000
	for k in 2:
		if k>0:
			verify(lab.buy(-2),"desk")
			lab.index=1
		for i in [2,3,4,5,6,7,-1,-1,-1,-1,-1]:
			if i==6 and k==1:continue
			verify(lab.buy(i),i)
		var d=lab.desk()
		verify(not lab.buy(-1),"extra cable")
		verify(lab.connect_ports(5,6) and not lab.connect_ports(7,4),"ring")
		for level in range(1,5):
			enumerate([],[2,3,4,5,6,7])
			for i in 8:verify(lab.buy(i)==(level<4),"level %d"%level)
		for w in d.cords:w.ends=[-1,-1]
		lab.calculate()
		for edge in [[1,12],[13,8],[9,4],[5,6],[7,10],[11,14],[15,2]]:verify(lab.connect_ports(edge[0],edge[1]),edge)
		lab.tidy()
		verify(d.pos[0][0]<d.pos[4][0] and d.pos[4][0]<d.pos[2][0],"tidy")
	verify(not lab.buy(-2),"max")
	for j in 600:lab.tick(1./60)
	var expected=floori(lab.stats[0].rate*10.)
	for d in lab.desks:verify(d.count==expected,[d.count,expected])
	verify(lab.total==5000+2*expected,"simultaneous output")
	var path=ProjectSettings.globalize_path("res://../QA/full.json")
	verify(lab.save(path),"save")
	var copy=Lab.new()
	verify(copy.restore(path) and copy.total==lab.total and copy.index==1 and copy.desk().links==lab.desk().links and copy.stats==lab.stats,"full load")
	print("Checked ",count," routes. ",checks," checks. ",errors," errors. Output ",lab.total-5000)
	quit(errors)

