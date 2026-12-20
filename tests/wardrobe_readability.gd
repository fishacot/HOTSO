# Isolate user:// when running: this boots the real project, then disables saving.
# godot --headless --path . --script res://tests/wardrobe_readability.gd
extends SceneTree
var failures=[]
var checked=0

func check(ok,message):
	checked+=1
	if not ok:failures.append(message)

func _initialize():
	call_deferred("exercise")

func exercise():
	var g=load("res://scenes/hotso.tscn").instantiate()
	root.add_child(g)
	g.QA=true
	await physics_frame
	g.transition("closet")
	var ui=g.ui
	var labels=ui.LOOK_LABELS
	var styles=ui.LOOK_FINISHES
	var palette_slots=ui.LOOK_SLOTS
	var original=g.look.duplicate()
	check(labels.size()==8 and styles.size()==8 and palette_slots.size()==8,"all eight rows")
	var counts=[5,7,5,5,6,5,2,4]
	var count_options=0
	for row in range(8):
		check(styles[row].size()==counts[row],"choice count "+str(row))
		check(g.actions[row][1]=="look","action "+str(row))
		var seen={}
		for i in counts[row]:
			var index=int(g.look[row])
			var name=str(styles[row][index])
			count_options+=1
			check(not name.is_empty() and not seen.has(name),"unique finish "+str(row)+"/"+name)
			seen[name]=true
			var slot=int(palette_slots[row])
			if slot>=0:
				var source=[g.model.SKIN,g.model.TOP,g.model.HAIR,g.model.LEG,[],[],[],["fff8e9","ff6747","69ffe0","ffca4c"]]
				var actual=g.model.paint.get_shader_parameter("swatch")
				check(actual!=null and actual[slot].is_equal_approx(Color(source[row][index])),"swatch "+str(row)+"/"+str(index))
			check(ui.plain.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<195,"name span "+name)
			check(ui.strong.get_string_size(labels[row],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<125,"label span "+str(row))
			g.choose(row)
		check(g.look[row]==original[row],"wrap restored "+str(row))
	check(g.look==original and g.actions[8][1]=="name" and g.actions[9][1]=="back","name, exit and appearance unchanged")
	print("WARDROBE_READABILITY options=",count_options," checks=",checked," failures=",failures)
	await g.shutdown(0 if failures.is_empty() else 1)
