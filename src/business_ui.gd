extends RefCounted
# Read-only formatting for the business control panel; the ledger owns all values.
const TABS=["Summary","Finance","Stock","Staff","Upgrade","Expand","History"]
const ACTIONS_PER_PAGE=8

static func money(n):
	var cents=int(n)
	var raw=str(absi(cents))
	var out=""
	for i in raw.length():
		if i>0 and (raw.length()-i)%3==0:out+=","
		out+=raw[i]
	return ("-$" if cents<0 else "$")+out

static func badge(b):
	if b.get("paused",false) and b.get("open",false):return "PAUSED · LOW CASH"
	return "OPEN" if b.get("open",false) else "CLOSED"

static func branches(ledger):
	var owned=[]
	for i in ledger.SHOPS:
		var row=branch(ledger,i)
		if not row.is_empty():owned.append(row)
	return owned

static func branch(ledger,i):
	if ledger.has_method("report"):return ledger.report(i)
	var b=ledger.shop(i)
	if b.is_empty():return {}
	# Compatibility for checking this UI before the upgraded ledger is loaded.
	var row=b.duplicate()
	row.category=ledger.catalog[i][1]
	row.ready=0
	row.price=ledger.price(i)
	row.prepared_price=row.price
	row.prepared_units=0
	row.profit=b.sales-b.cost
	return row

static func state_text(b):
	if not b.get("open",false):return "Closed · no trading"
	if b.get("paused",false):return "Low cash · trading paused"
	if b.get("manager",false):return "Manager is trading here"
	return "Trade in person, or assign a manager"

static func current_name(b,ledger,i):
	return str(b.get("name",ledger.catalog[i][0]))

static func stats(bs):
	var sums={"sales":0,"cost":0,"profit":0,"capital":0,"cashflow":0,"staff":0,"managers":0}
	for b in bs:
		for key in ["sales","cost","profit","capital","cashflow","staff"]:
			sums[key]+=int(b.get(key,0))
		sums.managers+=int(b.get("manager",false))
	return sums

static func history(bs):
	# Group branch journals by calendar day; don't fill missing days with guesses.
	var totals={}
	for b in bs:
		for day in b.get("recent",[]):
			var i=int(day.day)
			if not totals.has(i):
				totals[i]={"day":i,"sales":0,"cost":0,"capital":0,"units":0}
			for key in ["sales","cost","capital","units"]:
				totals[i][key]+=int(day.get(key,0))
	var keys=totals.keys()
	keys.sort()
	var rows=[]
	for j in range(maxi(0,keys.size()-7),keys.size()):
		var v=totals[keys[j]]
		rows.append(["Day "+str(v.day),money(v.sales),money(v.cost),money(v.sales-v.cost),money(v.capital),str(v.units)])
	return rows

static func price_rows(c):
	return [["Lease",money(c[2])],["Freehold",money(c[3])],["First listing",str(c[6])+" · "+money(c[5])]]

static func data(ledger,i,tab,context="",property_summary=[]):
	var m=ledger.state
	var is_branch=i>=0 and i in ledger.SHOPS
	var c=ledger.catalog[i] if is_branch else []
	var b=branch(ledger,i) if is_branch else {}
	var bs=[b] if is_branch and not b.is_empty() else ([] if is_branch else branches(ledger))
	var sums=stats(bs)
	var rows=[]
	var cards=[]
	var hint=""
	var table=[]
	var name=current_name(b,ledger,i) if is_branch else "Company overview"
	if context=="properties":name="Property & vehicles"
	elif context=="expansion":name="Branch expansion"

	if is_branch and b.is_empty():
		var locked=i>=11 and not m.permits
		rows=price_rows(c)
		if i>=11:rows.append(["Trading takeover",money(c[3]+450)])
		if locked:
			rows.append(["Crossing","Locked · 2 open shops and 20 reputation"])
		return {"name":name,"cards":[["STATUS","Available" if not locked else "Locked"],["TYPE",c[1]],["AREA","AZURE" if i>=11 else "SOL BAY"]],
			"rows":rows,"hint":"Visit a location to lease or buy it. Buying a location does not open it.","history":[]}

	match tab:
		0:
			if context=="properties":
				cards=[["HOMES OWNED",str(m.homes.size())],["VEHICLES",str(m.rides.size())+"/"+str(ledger.RIDES.size())],
					["HEADQUARTERS",str(m.hq)+"/3" if m.hq else "Not owned"]]
				for j in property_summary.size():
					var caption=["Home base","Vehicles","Headquarters"][j]
					rows.append([caption,str(property_summary[j]).trim_prefix(caption+": ").trim_prefix("Motor Pool: ")])
				hint="Pick a destination to track it. Purchase, recall, move or refit on site."
			elif is_branch:
				cards=[["STATUS",badge(b)],["TENURE",str(b.tenure)],["TIER",str(int(b.level)+1)+"/3"]]
				rows=[["Business type",str(b.category)],["Trading mode",state_text(b)],["Current sale price",money(b.price)],["Items sold",str(b.units)]]
				if str(b.category)=="Cafe":rows.append(["Prepared items sold",str(int(b.get("prepared_units",0)))])
				hint="Daily results and recorded spending are in Finance and History."
			else:
				cards=[["BRANCHES",str(bs.size())],["OPEN",str(ledger.count())],["REPUTATION",str(m.rep)+"/100"]]
				for row in bs:rows.append([row.name,badge(row)+" · "+str(row.category)])
				hint=("Select a branch to manage it from headquarters." if m.hq else "Select a branch to open its read-only report, then choose Track this branch.")
				if bs.is_empty():rows.append(["First branch","Lease or buy a shop in Sol Bay."])
		1:
			cards=[["SALES",money(sums.sales)],["OPERATING COSTS",money(sums.cost)],["OPERATING PROFIT",money(sums.profit)]]
			if ledger.has_method("report"):
				rows=[["Recorded acquisition",money(sums.capital)],["After recorded acquisition",money(sums.cashflow)]]
			if is_branch:
				var costs=b.get("costs",{})
				for pair in [["Supplies","supplies"],["Preparation","preparation"],["Rent and overhead","rent","overhead"],
						["Wages and hiring","wages","hiring"],["Upgrades","upgrades"],["Prior costs, uncategorized","legacy"]]:
					var total=int(costs.get(pair[1],0))
					if pair.size()>2:total+=int(costs.get(pair[2],0))
					rows.append([pair[0],money(total)])
			else:
				for row in bs:rows.append([row.name,money(row.profit)+" operating"])
			hint="Operating profit excludes acquisitions. Older purchases may not be recorded."
		2:
			if is_branch:
				var category=str(b.category)
				var product="Standard servings" if category=="Cafe" else ("Finished clothing" if category=="Apparel" else "Sellable items")
				cards=[[product.to_upper(),str(b.stock)],["SALE PRICE",money(b.price)]]
				if category=="Cafe":
					cards.append(["PREPARED SERVINGS",str(b.get("ready",0))])
					var has_prep=ledger.has_method("report")
					var batch=int(ledger.PREP_BATCH) if has_prep else 5
					var unit_cost=int(ledger.PREP_COST) if has_prep else 2
					var bonus=int(ledger.PREP_BONUS) if has_prep else 6
					var prep_enabled=bool(b.get("prep_enabled",false))
					rows=[["Prepared sale price",money(b.get("prepared_price",b.price))+" · +"+money(bonus)+" vs standard"],
						["Prep batch","Up to %d servings · %s each"%[batch,money(unit_cost)]],
						["Preparation","Manager auto-prep enabled" if prep_enabled and b.manager else ("Manual prep enabled" if prep_enabled else "First manual prep unlocks auto-prep")]]
					hint="Prepared specials sell first. Managers auto-prep after the first manual batch."
				elif category=="Apparel":
					cards.append(["FABRIC",str(b.fabric)])
					hint="Sew fabric into clothing before selling it."
				else:
					hint="Retail stock is ready to sell. Reorder when items run low."
				rows.append(["Supplier pack",money(c[4]*10)+" per 10"])
				rows.append(["Items sold to date",str(b.units)])
			else:
				for row in bs:
					var text=str(row.stock)+" standard stock"
					if row.category=="Cafe":text+=" · "+str(row.get("ready",0))+" prepared"
					if row.category=="Apparel":text=str(row.stock)+" finished · "+str(row.fabric)+" fabric"
					rows.append([row.name,text])
				hint="Branch stock is separate. Open a branch to order or prepare supplies."
		3:
			cards=[["EMPLOYEES",str(sums.staff)],["MANAGERS",str(sums.managers)],["TEAM CAP",str(3 if is_branch else bs.size()*3)]]
			if is_branch:
				rows=[["Trade mode",state_text(b)],["Hire fee",money(25)],["Per-interval wages",money(b.staff*2+(3 if b.manager else 0))]]
				hint="A manager is an existing employee. Managers sell and reorder while you're away."
			else:
				for row in bs:
					rows.append([row.name,str(row.staff)+" staff · "+("manager" if row.manager else "manual")])
				hint="Open each branch to hire staff or assign a manager."
		4:
			if is_branch:
				cards=[["CURRENT TIER",str(int(b.level)+1)+"/3"],["CURRENT SALE PRICE",money(b.price)]]
				rows=[["Current product",str(c[6+int(b.level)])]]
				if b.level<2:
					rows.append(["Next product",str(c[7+int(b.level)])])
					rows.append(["Next upgrade",money(180*(b.level+1))])
				else:rows.append(["Next upgrade","Fully upgraded"])
				hint="Upgrades improve the branch's product range and sale price."
			else:
				for row in bs:rows.append([row.name,"Tier "+str(int(row.level)+1)+"/3"])
				hint="Open each branch for its next upgrade and cost."
		5:
			cards=[["CROSSING","OPEN" if m.permits else "LOCKED"],["HEADQUARTERS","Level "+str(m.hq) if m.hq else "Not owned"],["HOMES",str(m.homes.size())]]
			rows=[["Sol Bay and Azure","Connected" if m.permits else str(ledger.count())+"/2 open shops · "+str(m.rep)+"/20 reputation"],
				["Headquarters","Remote management enabled" if m.hq else "Azure Hall · "+money(ledger.catalog[10][3])],
				["Acquired shops",str(branches(ledger).size())+"/"+str(ledger.SHOPS.size())]]
			if is_branch:rows.append(["Freehold",money(c[3]) if b.tenure=="Lease" else "Already owned"])
			hint="Use the property directory and map to visit premises and homes."
		6:
			table=history(bs)
			if table.is_empty():rows=[["No daily records","Trades and expenses appear after activity."]]
			hint="Up to 7 observed days. Profit excludes acquisition costs."
	if rows.is_empty() and table.is_empty():
		rows.append(["No owned branches","Lease or buy your first shop in Sol Bay."])
	return {"name":name,"cards":cards,"rows":rows,"hint":hint,"history":table}
