# SPDX-License-Identifier: MPL-2.0
extends SceneTree
# Exercise the real input handlers with Godot events, including moving board projections.
const Scene=preload("res://game/Main.tscn")
var g
var failures:=[]
var events:=0
func _initialize():call_deferred("run")
func check(ok:bool,label:String):
	if not ok:
		failures.append(label)
		push_error(label)
func send(e:InputEvent):
	if e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseButton:
		e.position=g.to_screen(e.position)
	g._input(e)
	events+=1
func key(k:int,down:bool):
	var e:=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=down
	send(e)
func contact(j:int,p:Vector2,down:bool):
	var e:=InputEventScreenTouch.new()
	e.index=j
	e.position=p
	e.pressed=down
	send(e)
func frame_at(t:float):
	g.t=t
	for ev in g.kernel.advance(t):g.hit(ev)
	g.refresh()
func run():
	g=Scene.instantiate()
	root.add_child(g)
	g.set_process(false)
	key(KEY_ENTER,true)
	check(g.mode==g.PLAY and not g.auto,"Enter")
	frame_at(.55)
	key(KEY_ESCAPE,true)
	check(g.mode==g.PAUSE and g.music.stream_paused,"Pause")
	key(KEY_ENTER,true)
	check(g.mode==g.PLAY and not g.music.stream_paused,"Resume")
	g.go_menu()
	for method in ["touch","frozen","reduced"]:
		g.reduced=method=="reduced"
		g.start(false)
		g.music.stop()
		for i in 180:
			var n=g.notes[i]
			if i>0 and g.notes[i-1].time==n.time:continue
			frame_at(n.start)
			var order=[i+1,i] if n.kind=="chord" else [i]
			for j in order:
				contact(j%2,g.contact_point(j),true)
				check(g.kernel.status(j)>0,method+" down "+str(j+1))
			if n.kind=="flick":
				var pad:Vector2=g.contact_point(i)
				frame_at(n.start+.1)
				contact(i%2,pad+g.flicks[100+i%2].unit*78.,false)
			if n.kind=="slide":
				var original:PackedVector2Array=g.table.route(i)
				for k in range(1,17):
					var u:=k/16.
					frame_at(lerpf(n.start,n.time,u))
					var e:=InputEventScreenDrag.new()
					e.index=i%2
					e.position=g.table.sliding_point(i,u)
					if method=="frozen":e.position=g.Routes.sample(original,u)
					send(e)
			frame_at(n.time+.002)
			for j in order:
				if n.kind!="flick":contact(j%2,g.table.point(j),false)
			check(g.kernel.next()==i+order.size(),method+" place "+str(i+1))
		check(g.stats==[180,0,0,0],method+" "+str(g.stats))
		check(g.table.black_count+g.table.white_count==167,method+" final position")
		print(method," ",g.stats," ",g.score()," ",g.table.black_count," black ",g.table.white_count," white")
		g.go_menu()
	g.reduced=false
	g.start(false,4)
	check(g.begin==77 and g.t==57.,"Practice start")
	g.music.stop()
	frame_at(59.)
	contact(1,g.table.point(77),true)
	frame_at(59.93)
	check(g.stats[0]==0,"Charge before landing")
	frame_at(60.01)
	contact(1,g.table.point(77),false)
	check(g.stats[0]==1,"Seal at L11")
	g.go_menu()
	g.start(false)
	frame_at(128.)
	check(g.stats==[0,0,0,180],"Misses")
	g.go_menu()
	await create_timer(.7).timeout
	g.queue_free()
	await process_frame
	await create_timer(.12).timeout
	print("Input events ",events," failures ",failures.size())
	quit(int(not failures.is_empty()))
