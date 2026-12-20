extends RefCounted
# No scene dependencies. One trading interval represents 30 minutes.
const SHOPS=[0,1,2,11,12,13]
const RIDES=["Roadster","Motorcycle","Launch","Yacht"]
const COST=[690,325,950,3500]
const LOGOS=["SUN","WAVE","PALM","ARC"]
const COLORS=["147f78","da543a","474a9b","ad4570","264359"]
const DEFAULT_PATH="user://hotso-1.json"
const PREP_BATCH := 5
const PREP_COST := 2
const PREP_BONUS := 6
const HISTORY_DAYS := 7
const HQ_REFIT_PRICE := 850
const COST_KEYS := ["supplies","rent","wages","overhead","hiring","upgrades","preparation","legacy"]
var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://resources/locations.json"))
var state={
	"version":1,"cash":35,"name":"Alex","brand":"SOL","logo":0,"color":0,"rep":0,
	"day":1,"minute":570,"weather":0,"permits":false,"stores":{},"homes":{},
	"rides":[],"wardrobe":[],"hq":0,"job":-1,"jobs":0,"base":5,
	"look":[4,1,1,0,0,0,0,0],"clock":0.0
}
var required_v1_keys := state.keys()

func _init():
	for row in catalog:
		for i in range(2,mini(6,row.size())):row[i]=int(row[i])

func shop(i):
	return state.stores.get(str(i),{})

func count():
	var total=0
	for b in state.stores.values():
		if b.open:total+=1
	return total

func spend(n):
	if n<0 or state.cash<n:return false
	state.cash-=n
	return true

func price(i):
	var b=shop(i)
	return int(catalog[i][5])+int(b.level)*4+mini(6,int(state.rep/15))

func empty_costs(previous_cost: int = 0) -> Dictionary:
	var result := {}
	for key in COST_KEYS:
		result[key] = 0
	result.legacy = previous_cost
	return result

func finance(b: Dictionary) -> Dictionary:
	# Keep untouched v1 branch records byte compatible. The old costs are real,
	# but their split is unknown; start the breakdown at the first new event.
	if !b.has("finance"):
		b.finance = {"costs":empty_costs(int(b.cost)), "capital":0, "days":{}}
	return b.finance

func record_day(b: Dictionary, cost: int, capital: int, sale: int, units: int, prepared: int) -> void:
	var days: Dictionary = finance(b).days
	var day := str(state.day)
	if !days.has(day):
		days[day] = {"day":int(state.day),"sales":0,"cost":0,"capital":0,"units":0,"prepared_units":0}
	var row: Dictionary = days[day]
	row.sales += sale
	row.cost += cost
	row.capital += capital
	row.units += units
	row.prepared_units += prepared

func note_cost(b: Dictionary, key: String, amount: int) -> void:
	if amount <= 0:
		return
	var f := finance(b)
	f.costs[key] += amount
	b.cost += amount
	record_day(b,amount,0,0,0,0)

func note_capital(b: Dictionary, amount: int) -> void:
	if amount <= 0:
		return
	var f := finance(b)
	f.capital += amount
	record_day(b,0,amount,0,0,0)

func prune_days(b: Dictionary) -> void:
	if b.has("finance"):
		var days: Dictionary = b.finance.days
		for date in days.keys():
			if int(date) < int(state.day)-HISTORY_DAYS+1 or int(date) > int(state.day):
				days.erase(date)

func report(i: int) -> Dictionary:
	var b: Dictionary = shop(i)
	if b.is_empty():
		return {}
	var f: Dictionary = b.get("finance",{})
	# UI gets detached values, so it cannot change the authoritative ledger.
	var costs: Dictionary = f.get("costs",empty_costs(int(b.cost))).duplicate()
	var history: Dictionary = f.get("days",{})
	var recent: Array[Dictionary] = []
	for day in range(maxi(1,int(state.day)-HISTORY_DAYS+1),int(state.day)+1):
		if history.has(str(day)):
			recent.append(history[str(day)].duplicate())
	var capital := int(f.get("capital",0))
	var regular := int(price(i))
	return {
		"name":b.name,"category":catalog[i][1],"tenure":b.tenure,"open":b.open,
		"stock":b.stock,"fabric":b.fabric,"ready":int(b.get("ready",0)),
		"prep_enabled":b.has("ready"),
		"staff":b.staff,"manager":b.manager,"paused":b.paused,"level":b.level,
		"price":regular,"prepared_price":regular+PREP_BONUS if catalog[i][1]=="Cafe" else 0,
		"units":b.units,"prepared_units":int(b.get("prepared_units",0)),
		"sales":b.sales,"cost":b.cost,"profit":b.sales-b.cost,"capital":capital,
		"cashflow":b.sales-b.cost-capital,"costs":costs,"recent":recent
	}

func rename_business(i: int, value: String) -> String:
	if i not in SHOPS or (i>=10 and !state.permits):
		return "Unavailable"
	var b: Dictionary = shop(i)
	if b.is_empty():
		return "Acquire premises first"
	for j in value.length():
		var code := value.unicode_at(j)
		if code < 32 or (code>=127 and code<=159) or code in [0x2028,0x2029,0x202a,0x202b,0x202c,0x202d,0x202e,0x2066,0x2067,0x2068,0x2069]:
			return "Use a single-line business name"
	var name := value.strip_edges()
	if name.is_empty() or name.length()>24:
		return "Use 1 to 24 characters"
	b.name = name
	return "Saved"

func buy_stock(i):
	var b=shop(i)
	var cost=int(catalog[i][4])*10
	if !spend(cost):return false
	note_cost(b,"supplies",cost)
	if catalog[i][1]=="Apparel":b.fabric+=10
	else:b.stock+=10
	return true

func prepare(b: Dictionary) -> bool:
	var batch := mini(int(b.stock),PREP_BATCH)
	if batch<=0 or !spend(batch*PREP_COST):
		return false
	b.stock -= batch
	b.ready = int(b.get("ready",0))+batch
	note_cost(b,"preparation",batch*PREP_COST)
	return true

func trade(i):
	var b=shop(i)
	if !b.open:return
	var rent := 2 if b.tenure=="Lease" else 0
	var wages := 2*int(b.staff)+(3 if b.manager else 0)
	var overhead := 1
	if !spend(rent+wages+overhead):
		b.paused=true
		return
	note_cost(b,"rent",rent)
	note_cost(b,"wages",wages)
	note_cost(b,"overhead",overhead)
	b.paused=false
	var ready := int(b.get("ready",0))
	if b.manager and b.stock+b.fabric+ready<4:buy_stock(i)
	if b.manager and b.fabric>0:
		b.stock+=b.fabric
		b.fabric=0
	# Old Café managers retain the standard-stock loop until the first manual
	# prep. Recipes never make stock from nothing and use the same cash pool.
	if b.manager and catalog[i][1]=="Cafe" and b.has("ready") and ready<3:
		prepare(b)
		ready = int(b.ready)
	var sold=mini(b.stock+ready,1+b.level+b.staff+(1 if state.rep>=30 else 0))
	if sold==0:return
	var from_prepared := mini(sold,ready)
	var sale=sold*price(i)+from_prepared*PREP_BONUS
	state.cash+=sale
	b.sales+=sale
	b.stock-=sold-from_prepared
	if from_prepared>0:
		b.ready-=from_prepared
		b.prepared_units=int(b.get("prepared_units",0))+from_prepared
	b.units+=sold
	record_day(b,0,0,sale,sold,from_prepared)
	state.rep=mini(state.rep+sold,100)

func tick(local_id):
	state.minute+=30
	if state.minute>=1440:
		state.minute=0
		state.day+=1
		for b in state.stores.values():
			prune_days(b)
	state.weather=[0,0,1,2,0,0,0,1][(int(state.minute/180)+state.day+4)%8]
	for i in SHOPS:
		var b=shop(i)
		if !b.is_empty() and (b.manager or local_id==i):trade(i)
		elif !b.is_empty() and b.open:
			var rent := 2 if b.tenure=="Lease" else 0
			var wages := 2*int(b.staff)
			b.paused=!spend(rent+wages)
			if !b.paused:
				note_cost(b,"rent",rent)
				note_cost(b,"wages",wages)
	unlock()

func advance(seconds,local_id):
	state.clock+=seconds
	while state.clock>=6.:
		state.clock-=6.
		tick(local_id)

func unlock():
	if count()>=2 and state.rep>=20:state.permits=true

func transact(i,action):
	var m=state
	var b=shop(i)
	var key=str(i)
	if i>=10 and !m.permits:return "Bridge locked"
	if i<0 or i>=catalog.size():return "Unknown location"
	var d=catalog[i]
	var fail="Insufficient cash"
	match action:
		"pickup":
			if i!=4 or m.job!=-1:return "Finish the current delivery"
			m.job=[1,0,2][int(m.jobs)%3]
			return "Deliver to "+catalog[m.job][0]
		"deliver":
			if i!=m.job:return "Wrong destination"
			m.job=-1
			m.jobs+=1
			m.cash+=165
			return "Delivery complete   +$165"
		"rent","buy","takeover":
			if i not in SHOPS:return "Unavailable"
			if !b.is_empty():
				if action!="buy" or b.tenure!="Lease":return "Already held"
				if !spend(d[3]):return fail
				b.tenure="Owned"
				note_capital(b,d[3])
				return "Freehold purchased"
			var takeover=action=="takeover"
			if takeover and (!m.permits or i<11):return "No sale listing"
			var entry_cost: int = d[2] if action=="rent" else d[3]+(450 if takeover else 0)
			if !spend(entry_cost):return fail
			m.stores[key]={"name":d[0],"tenure":"Lease" if action=="rent" else "Owned","open":takeover,
				"stock":20 if takeover else 0,"fabric":0,"level":1 if takeover else 0,"staff":1 if takeover else 0,
				"manager":takeover,"sales":0,"cost":0,"units":0,"paused":false}
			note_capital(m.stores[key],entry_cost)
		"open","stock","make","prep","hire","fire","manager","upgrade","close":
			if b.is_empty():return "Acquire premises first"
			match action:
				"open":
					if b.open:return "Already open"
					b.open=true
				"close":b.open=false
				"stock":
					if !buy_stock(i):return fail
				"make":
					if d[1]!="Apparel":return "Clothing workshop only"
					if b.fabric==0:return "Buy fabric first"
					b.stock+=b.fabric
					b.fabric=0
				"prep":
					if d[1]!="Cafe":return "Cafés only"
					if b.stock<=0:return "Buy café stock first"
					if !prepare(b):return fail
				"hire":
					if b.staff>=3:return "Team full"
					if !spend(25):return fail
					b.staff+=1
					note_cost(b,"hiring",25)
				"fire":
					if b.staff<1:return "No employees"
					b.staff-=1
					if !b.staff:b.manager=false
				"manager":
					if !b.staff:return "Hire an employee first"
					b.manager=!b.manager
				"upgrade":
					if b.level>=2:return "Fully upgraded"
					var cost=180*(b.level+1)
					if !spend(cost):return fail
					note_cost(b,"upgrades",cost)
					b.level+=1
		"home":
			if d[1]!="Residence" or key in m.homes:return "Unavailable"
			if !spend(d[3]):return fail
			m.homes[key]=0
			m.base=i
		"move":
			if i!=5 and key not in m.homes:return "Buy this home first"
			m.base=i
		"decorate":
			if key not in m.homes or m.homes[key]>=2:return "Unavailable"
			if !spend(150):return fail
			m.homes[key]+=1
		"hq":
			if i!=10 or m.hq>=3:return "Unavailable"
			if !spend(d[3] if m.hq==0 else HQ_REFIT_PRICE):return fail
			m.hq+=1
		"watch","outfit":
			if i not in [2,13] or action in m.wardrobe:return "Unavailable"
			if !spend(240 if action=="watch" else 90):return fail
			m.wardrobe.append(action)
			if action=="outfit":
				m.look[6]=1
				m.look[7]=3
		_:
			if i!=3 or action not in RIDES or action in m.rides:return "Unavailable"
			if !spend(COST[RIDES.find(action)]):return fail
			m.rides.append(action)
			return "Ready at "+("West Marina" if RIDES.find(action)>1 else "Motor Pool")
	unlock()
	return "Saved"

func save(path=DEFAULT_PATH):
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if !f:return false
	f.store_string(JSON.stringify(state))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if !ok:return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

func restore(path=DEFAULT_PATH):
	if !FileAccess.file_exists(path):return false
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if !(data is Dictionary) or data.get("version")!=1 or !data.has_all(required_v1_keys):return false
	if !(data.stores is Dictionary) or !(data.look is Array) or data.look.size()!=8:return false
	# JSON numbers load as floats. Restore discrete counters and indices.
	for k in data:
		if typeof(state.get(k))==TYPE_INT:data[k]=int(data[k])
	for b in data.stores.values():
		if !(b is Dictionary):return false
		for k in b:
			if typeof(b[k])==TYPE_FLOAT:b[k]=int(b[k])
		for k in ["ready","prepared_units"]:
			if b.has(k) and (!(b[k] is int) or b[k]<0):
				b.erase(k)
		if b.has("finance") and !normalize_finance(b,int(data.day)):
			b.erase("finance")
	for k in data.homes:data.homes[k]=int(data.homes[k])
	data.look=data.look.map(func(v):return int(v))
	if data.has("monogram") and !valid_monogram(data.monogram):
		data.erase("monogram")
	state=data
	return true


func valid_monogram(value: Variant) -> bool:
	if !(value is String) or value.length()>3:
		return false
	for j in value.length():
		var code: int = value.unicode_at(j)
		if !(code>=48 and code<=57 or code>=65 and code<=90):
			return false
	return true

func normalize_finance(b: Dictionary, save_day: int) -> bool:
	# Optional bookkeeping is disposable if malformed; ownership, stock, and
	# all original counters remain authoritative and are never rewritten here.
	if !(b.finance is Dictionary):
		return false
	var f: Dictionary = b.finance
	if !(f.get("costs") is Dictionary) or !(f.get("days") is Dictionary):
		return false
	if !(f.get("capital") is float or f.get("capital") is int) or f.capital<0:
		return false
	f.capital = int(f.capital)
	var costs := empty_costs()
	var total := 0
	for key in COST_KEYS:
		var value = f.costs.get(key,0)
		if !(value is float or value is int) or value<0:
			return false
		costs[key] = int(value)
		total += costs[key]
	if total != int(b.get("cost",-1)):
		return false
	f.costs = costs
	var days: Dictionary = f.days
	for date in days.keys():
		var row = days[date]
		if !(row is Dictionary) or !str(date).is_valid_int() or str(int(date))!=date or int(date)<maxi(1,save_day-HISTORY_DAYS+1) or int(date)>save_day:
			days.erase(date)
			continue
		var normalized := {"day":int(date)}
		for key in ["sales","cost","capital","units","prepared_units"]:
			var value = row.get(key,0)
			if !(value is float or value is int) or value<0:
				normalized.clear()
				break
			normalized[key] = int(value)
		if normalized.is_empty():
			days.erase(date)
		else:
			days[date] = normalized
	return true
