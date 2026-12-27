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
	for method in ["keys","touch","straight","reduced"]:
		g.reduced=method=="reduced"
		g.start(false)
		g.music.stop()
		for i in 180:
			var n=g.notes[i]
			if i>0 and g.notes[i-1].time==n.time:continue
			frame_at(n.start)
			var order=[i+1,i] if n.kind=="chord" else [i]
			for j in order:
				if method!="keys":
					var at:Vector2=g.table.tail(j) if n.kind=="slide" else g.table.point(j)
					contact(j%2,at,true)
				else:key(KEY_D if j%2==0 else KEY_K,true)
				check(g.kernel.status(j)>0,method+" down "+str(j+1))
			if n.kind=="slide":
				var drawn:Vector2=g.table.tail(i)
				var original:Vector2=g.table.point(i)
				for k in range(1,9):
					var u:=k/8.
					frame_at(lerpf(n.start,n.time,u))
					if method!="keys":
						var e:=InputEventScreenDrag.new()
						e.index=i%2
						e.position=g.table.tail(i).lerp(g.table.point(i),u*.92)
						if method=="straight":e.position=drawn.lerp(original,u*.92)
						send(e)
				if method=="keys":key(KEY_SPACE,true);key(KEY_SPACE,false)
			frame_at(n.time+.002)
			for j in order:
				if method!="keys":contact(j%2,g.table.point(j),false)
				else:key(KEY_D if j%2==0 else KEY_K,false)
			check(g.kernel.next()==i+order.size(),method+" place "+str(i+1))
		check(g.stats==[180,0,0,0],method+" "+str(g.stats))
		check(g.table.black_count+g.table.white_count==167,method+" final position")
		print(method," ",g.stats," ",g.score()," ",g.table.black_count," black ",g.table.white_count," white")
		g.go_menu()
	g.reduced=false
	g.start(false,4)
	check(g.begin==77 and g.t==58.,"Practice start")
	g.music.stop()
	frame_at(60.04)
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=g.table.point(77)
	send(click)
	frame_at(60.05)
	check(g.stats[0]==1,"Mouse tap at L11")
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
