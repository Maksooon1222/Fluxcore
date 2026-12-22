extends SceneTree
# Explicitly read-only compatibility check for locally available earlier releases.
const Lab=preload("res://lab.gd")
func equal_numbers(a,c):
	if a.size()!=c.size():return false
	for i in a.size():
		if a[i] is Array:
			if not equal_numbers(a[i],c[i]):return false
		elif a[i]!=c[i]:return false
	return true

func _initialize():
	var errors=0
	for path in [Lab.LEGACY,Lab.PRIOR,Lab.PRIOR_IMPORTED,Lab.FILE,Lab.IMPORT]:
		if not FileAccess.file_exists(path):continue
		var bytes=FileAccess.get_file_as_bytes(path)
		var data=JSON.parse_string(bytes.get_string_from_utf8())
		var lab=Lab.new()
		var valid=lab.restore(path)
		print("load ", valid," cash ",lab.cash==data.cash," items ",equal_numbers(lab.items,data.items)," total ",lab.total==data.total," sold ",lab.sold==data.sold)
		if not valid or lab.cash!=data.cash or not equal_numbers(lab.items,data.items) or lab.total!=data.total or lab.sold!=data.sold or lab.desks.size()!=mini(2,data.desks.size()):
			push_error("import "+path)
			errors+=1
			continue
		for i in lab.desks.size():
			var d=data.desks[i]
			if not equal_numbers(d.levels,lab.desks[i].levels.slice(0,d.levels.size())) or not equal_numbers(d.links,lab.desks[i].links) or d.count!=lab.desks[i].count:
				push_error("state "+path)
				errors+=1
		if bytes!=FileAccess.get_file_as_bytes(path):errors+=1
		print("READ ONLY ",path," desks ",lab.desks.size()," errors ",errors)
	quit(errors)
