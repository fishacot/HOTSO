extends RefCounted
## Read-only summaries for the property screen. A row only tracks a physical
## destination; purchase, recall, move, furnish and refit remain interactions.

const FAMILY_HOME := 5
const GARAGE := 3
const HQ := 10
const MARINA := 16
const HQ_MAX := 3

static func rows(game) -> Array:
	var l = game.ledger
	var m: Dictionary = l.state
	var view: Array[Dictionary] = []
	for id in l.catalog.size():
		var d: Array = l.catalog[id]
		if id == FAMILY_HOME:
			view.append(_track(d[0], "Current base" if m.base == id else "Family home", id))
		elif d[1] == "Residence":
			var key := str(id)
			var status := "$%d" % int(d[3])
			if key in m.homes:
				status = "%s · Furnished %d/2" % ["Base" if m.base == id else "Owned", int(m.homes[key])]
			elif id >= HQ and not m.permits:
				status += " · Bridge locked"
			view.append(_track(d[0], status, id))
	for i in l.RIDES.size():
		var title: String = l.RIDES[i]
		var owned: bool = title in m.rides
		var watercraft: bool = i >= 2
		var berth := "West Marina" if watercraft else "Motor Pool"
		view.append(_track(title,
			"Owned · %s" % berth if owned else "$%d · Motor Pool" % int(l.COST[i]),
			MARINA if owned and watercraft else GARAGE))
	var hq_level := int(m.hq)
	var status := "HQ %d/%d" % [hq_level, HQ_MAX]
	if hq_level == 0:
		status = "$%d" % int(l.catalog[HQ][3])
		if not m.permits:
			status += " · Bridge locked"
	elif hq_level < HQ_MAX:
		status += " · Refit $%d" % int(l.HQ_REFIT_PRICE)
	view.append(_track(l.catalog[HQ][0], status, HQ))
	return view

static func summary(game) -> Array[String]:
	var l = game.ledger
	var m: Dictionary = l.state
	return [
		"Home base: %s" % l.catalog[int(m.base)][0],
		"Motor Pool: buy or recall. %d/%d owned." % [m.rides.size(), l.RIDES.size()],
		hq_benefit(int(m.hq))
	]

static func hq_benefit(level: int) -> String:
	match level:
		0: return "HQ level 1 enables remote management."
		1: return "Remote management on. Refits add decor."
		2: return "Remote management on. Final refit adds decor."
		_: return "Remote management on. HQ fully fitted."

static func _track(title: String, status: String, id: int) -> Dictionary:
	return {"label": "%s · %s" % [title, status], "id": "track:%d" % id}
