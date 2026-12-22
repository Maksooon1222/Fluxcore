extends SceneTree
var errors=0
func check(cond,label):
	if not cond:
		push_error(label)
		errors+=1
	else: print("OK ",label)

func _initialize():
	var lab=load("res://lab.gd").new()
	check(lab.cash==0 and lab.money(0)=="0 FL","New balance / currency")
	check(lab.tick(1.)==-1 and lab.total==0,"No generation without collector")
	check(not lab.connect_ports(0,2) and not lab.connect_ports(1,5) and not lab.connect_ports(4,5),"Reject wrong ports")
	check(lab.connect_ports(2,1) and not lab.connect_ports(1,4),"Reverse drag and single occupancy")
	var speed=lab.stats[0].rate
	check(not lab.buy(3) and not lab.buy(-2),"insufficient FL")
	for id in [0,1,2,3,4,5,6,7,-1,-2]:
		var shop=load("res://lab.gd").new()
		for n in (1 if id<0 else (3 if id<2 else 4)):
			shop.cash=shop.price(id)-1
			check(not shop.buy(id),"under price "+str(id))
			shop.cash+=1
			check(shop.buy(id) and shop.cash==0 and shop.total==0 and shop.value()==0,"exact price and empty inventory "+str(id))
	lab.cash=30
	check(lab.buy(2),"first delivery")
	lab.unplug(0,0)
	check(lab.insert(0,0,4) and lab.connect_ports(5,2) and lab.stats[0].rate>speed,"Speed chain")
	for k in 800:lab.tick(.05)
	check(lab.total==11 and lab.value()>=22,"Output after 40s")
	var value=lab.value()
	var balance=lab.cash
	check(lab.sell(-1)==value and lab.cash==value+balance and lab.sell(-1)==0,"Exact sale")
	check(lab.buy(0) and lab.stats[0].rate>.35,"Upgrade")
	balance=lab.cash
	lab.tick(9.)
	check(balance==lab.cash,"No automatic payouts")
	lab.unplug(1,1)
	lab.tick(.6)
	check(not lab.stats[0].on and lab.stats[0].rate==0.,"disconnect")
	var path=ProjectSettings.globalize_path("res://../QA/trial.json")
	check(lab.save(path) and lab.save(path),"Save twice with backup")
	var copy=load("res://lab.gd").new()
	check(copy.restore(path) and copy.cash==lab.cash and copy.desk().links==lab.desk().links and copy.total==lab.total and copy.desk().cords[1].ends==[5,-1],"Restore loose end")
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{}")
	f.close()
	check(copy.restore(path) and copy.cash==lab.cash,"Backup recovery")
	quit(errors)
