extends SceneTree
const Lab=preload("res://lab.gd")
# Two purchase plans. Each purchase must be paid for in FL. No offline payout.
const PATHS=[
	[2,0,1,-1,3,2,-1,4,0,1,-1,6,2,-1,5,4,0,-1,7,-2],
	[2,0,1,2,-1,4,0,1,2,-1,7,0,4,-1,3,-2]
]
func wire_up(lab,plan):
	var d=lab.desk()
	var order=[0]
	for k in ([6,4,2,3,5,7] if plan==0 else [4,2,7,3,5,6]):
		if d.levels[k]>0 and order.size()<d.cords.size():order.append(k)
	order.append(1)
	for i in d.cords.size():
		d.cords[i].ends=[2*order[i]+1,2*order[i+1]] if i<order.size()-1 else [-1,-1]
	lab.calculate()
	lab.tidy()

func simulate(seed0,scenario):
	var plan=scenario%2
	var game=Lab.new()
	game.rng.seed=seed0
	var route=PATHS[plan]
	wire_up(game,plan)
	var next=0
	var milestones={}
	var supply=0
	var ticks=0
	var longest=0
	var last=0
	for batch in range(720):
		var cash=game.cash
		game.tick(10.)
		if cash!=game.cash:push_error("Unexpected automatic payout")
		ticks+=10
		game.sell(-1)
		while next<route.size():
			var id=route[next]
			if not game.buy(id):break
			longest=maxi(longest,ticks-last)
			last=ticks
			next+=1
			if id==-2:
				game.index=1
				wire_up(game,plan)
				game.index=0
			else:wire_up(game,plan)
			if id not in milestones:milestones[id]=ticks
		if ticks==600:supply=game.total
	return [milestones.get(3,-1),milestones.get(7,-1),milestones.get(-2,-1),supply,longest,game.total]

func _initialize():
	for plan in 2:
		var times=[[],[],[],[],[],[]]
		for seed0 in range(50):
			var result=simulate(7200+seed0,plan)
			for i in times.size():times[i].append(result[i])
		print("PLAN ",plan,"  50 x 120 minutes")
		for i in times.size():
			times[i].sort()
			print(["prism seconds","amp seconds","desk II seconds","items at 10m","longest gap seconds","items at 120m"][i]," min/median/max ",times[i][0]," ", times[i][25]," ",times[i][49])
	var base=Lab.new()
	base.rng.seed=4321
	base.connect_ports(1,2)
	for l in range(1000):base.tick(500.)
	print("Base distribution ",base.total," ",base.items)
	quit()
