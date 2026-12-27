# SPDX-License-Identifier: MPL-2.0
extends Node
const Routes=preload("res://game/routes.gd")
const Board = preload("res://game/board.gd")
const Overlay = preload("res://game/ink.gd")
const MobileInk = preload("res://game/mobile_ink.gd")
const TouchReplay = preload("res://game/touch_replay.gd")
const BG = preload("res://game/shaders/landscape.gdshader")
const PAINT = [preload("res://art/pine.png"),preload("res://art/storm.png"),preload("res://art/cranes.png"),preload("res://art/moon.png")]
const WORLD=[preload("res://art/world1.png"),preload("res://art/world2.png"),preload("res://art/world3.png")]
const TONES = [preload("res://assets/stage/hit0.wav"),preload("res://assets/stage/hit1.wav"),preload("res://assets/stage/hit2.wav")]
const ENCORE=preload("res://game/shaders/encore.gdshader")
var screen_fx:ColorRect
var impact_fx:ShaderMaterial
var cue_list:=PackedInt32Array()
const ECHO=preload("res://game/shaders/echo.gdshader")
const ROOT="res://assets/stage/"
static var chosen:=0
var number:=4
var details:Dictionary
var total:=180
var duration:=128.
var hero:=77
var peak:=60.
var end_at:=126.
var STARTS:Array
var NAMES:Array
var artwork:Texture2D
var flicks:={}
var score_key:="scores"
func asset(stem:String,ext:String)->String:
	return ROOT+stem+("" if number==4 else str(number))+"."+ext

func contact_point(i:int)->Vector2:
	match notes[i].kind:
		"slide":return table.route(i)[0]
		"flick":return table.launch_pad(i)
	return table.point(i)

const SCENES=[
	[0,1,2,1,2,1,0,2,3], [0,1,2,1,3,0,2,1,3], [0,1,3,1,2,3,0,2,3],
	[0,1,0,3,2,1,0,2,3], [0,1,0,2,1,2,0,1,3]]
func scene_art(index:int)->Texture2D:
	if number==4:return PAINT[index]
	return artwork if index==0 else WORLD[index-1]
enum {MENU, PLAY, PAUSE, RESULT, GUIDE, SETTINGS, PRACTICE}
var mode:=MENU
var notes:Array
var kernel=RhythmKernel.new()
var table
var art:TextureRect
var ink
var echo:ShaderMaterial
var spectrum:PackedByteArray
var bass:=0.
var music:=AudioStreamPlayer.new()
var players:Array[AudioStreamPlayer]=[]
var t:=0.
var wall:=0.
var act:=0
var blend:=1.
var auto:=false
var reduced:=false
var strict:=false
var offset:=0
var volume:=85
var stats:=[0,0,0,0]
var combo:=0
var high:=0
var scores:=[0,0]
var recent:Array=[]
var begin:=0
var training:=-1
var resume_mode:=MENU
var capture:=""
var stills:=[]
var still_dir:=""
var still_step:=0
var frame:=0
var fps:=60
var output:StreamPeerTCP
var diagnostic:=false
var jump:=0
var mouse:=Vector2(-200,-200)
var pointers:={}
var swipe_paths:={}
var target_history:={}
var live_offset:=0
var live_strict:=false
var mobile:=false
var canvas:=Vector2i(1600,900)
var margin:=0.
var phone_scale:=1.
var replay

# Keep the authored board coordinates. Wide devices see additional space on
# both sides and use it for the HUD. The same transform handles input.
func to_screen(p:Vector2)->Vector2:
	return (p+Vector2(margin,0.))*phone_scale

func from_screen(p:Vector2)->Vector2:
	return p/phone_scale-Vector2(margin,0.)

func configure_screen():
	var args:=OS.get_cmdline_user_args()
	mobile=true
	if not OS.has_feature("android") and "--phone" not in args and "--touch-window" not in args:return
	var window:=get_window()
	var ratio:=maxf(16./9.,float(window.size.x)/window.size.y)
	if "--phone" in args:ratio=20./9.
	var h:=1080 if "--phone" in args else mini(1080,window.size.y)
	canvas=Vector2i(roundi(h*ratio),h)
	phone_scale=h/900.
	margin=(canvas.x/phone_scale-1600.)*.5
	window.content_scale_size=canvas
	window.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	print("Touch canvas ",canvas," logical margin ",margin)


func _ready():
	if chosen==0:
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--match="):chosen=clampi(int(arg.trim_prefix("--match=")),1,5)
		if chosen==0:chosen=4 if DisplayServer.get_name()=="headless" else 1
	number=chosen
	details=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"match%d.json"%number))
	total=int(details.total)
	duration=details.duration
	hero=int(details.hero)-1
	STARTS=details.starts
	NAMES=details.names
	if number!=4:
		artwork=load("res://art/act%d.png"%number)
		score_key="scores_%d"%number
	spectrum=FileAccess.get_file_as_bytes(asset("bands","dat"))
	notes=JSON.parse_string(FileAccess.get_file_as_string(asset("chart","json")))
	peak=notes[hero].time
	end_at=notes[-1].time
	var problem:String=kernel.load_record(FileAccess.get_file_as_string(ROOT+"game%d.sgf"%number),notes)
	if not problem.is_empty():
		push_error(problem)
		get_tree().quit(2)
		return
	load_preferences()
	configure_screen()
	art=TextureRect.new()
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.size=canvas
	art.material=ShaderMaterial.new()
	art.material.shader=BG
	art.material.set_shader_parameter("crop_y",1600./(1600.+2.*margin))
	add_child(art)
	var stage:=SubViewport.new()
	stage.size=canvas
	stage.transparent_bg=true
	stage.own_world_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	stage.msaa_3d=Viewport.MSAA_2X
	add_child(stage)
	table=Board.new()
	stage.add_child(table)
	table.path=FileAccess.get_file_as_bytes(asset("camera","dat")).to_float32_array()
	table.hero=hero
	table.peak=peak
	table.number=number
	if number!=4:table.palette=details.colors.split(" ")
	table.setup(notes,kernel)
	table.screen_scale=phone_scale
	table.screen_margin=margin
	var surface:=TextureRect.new()
	surface.texture=stage.get_texture()
	echo=ShaderMaterial.new()
	echo.shader=ECHO
	surface.material=echo
	surface.size=canvas
	add_child(surface)
	impact_fx=ShaderMaterial.new()
	impact_fx.shader=ENCORE
	impact_fx.set_shader_parameter("aspect",float(canvas.x)/canvas.y)
	impact_fx.set_shader_parameter("theme",float(number))
	impact_fx.set_shader_parameter("tint",Color(["ffb037","41eaff","fa5989","f6cc72","ff5720"][number-1]))
	screen_fx=ColorRect.new()
	screen_fx.mouse_filter=Control.MOUSE_FILTER_IGNORE
	screen_fx.material=impact_fx
	screen_fx.size=canvas
	screen_fx.visible=false
	add_child(screen_fx)
	for i in notes.size():
		if notes[i].cue!="" or notes[i].captures>=2:cue_list.append(i)
	ink=MobileInk.new() if mobile else Overlay.new()
	ink.position=to_screen(Vector2.ZERO)
	ink.scale=Vector2.ONE*phone_scale
	ink.game=self
	add_child(ink)
	music.stream=load(asset("score","ogg"))
	add_child(music)
	for j in 12:
		var p:=AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--movie="):capture=arg.trim_prefix("--movie=")
		if arg.begins_with("--shots="):stills=Array(arg.trim_prefix("--shots=").split(","))
		if arg.begins_with("--to="):still_dir=arg.trim_prefix("--to=")
		if arg.begins_with("--fps="):fps=int(arg.trim_prefix("--fps="))
		if arg.begins_with("--jump="):jump=int(arg.trim_prefix("--jump="))
		if arg=="--diagnostic":diagnostic=true
		if arg=="--auto":auto=true
	if diagnostic or capture!="" or not stills.is_empty():
		reduced=false
		strict=false
		offset=0
		Engine.max_fps=0
		if capture!="":
			output=StreamPeerTCP.new()
			output.connect_to_host("127.0.0.1",int(capture))
			for retry in 200:
				output.poll()
				if output.get_status()==StreamPeerTCP.STATUS_CONNECTED:break
				OS.delay_msec(10)
			if output.get_status()!=StreamPeerTCP.STATUS_CONNECTED:
				push_error("Cannot reach local movie encoder")
				get_tree().quit(3)
				return
			print("Movie writer connected at ",fps," fps")
		RenderingServer.frame_post_draw.connect(save_frame)
		if mobile and (capture!="" or diagnostic):
			replay=TouchReplay.new()
		start(replay==null)
	elif auto:start(true)
	refresh()

func load_preferences():
	var cfg:=ConfigFile.new()
	if cfg.load("user://game.cfg")==OK:
		offset=clampi(cfg.get_value("stage","offset",0),-250,250)
		volume=clampi(cfg.get_value("stage","volume",85),0,100)
		reduced=cfg.get_value("stage","reduced",false)
		strict=cfg.get_value("stage","strict",false)
		scores=cfg.get_value("stage",score_key,[0,0])
	apply_volume()

func apply_volume():
	AudioServer.set_bus_volume_db(0,linear_to_db(float(volume)/100.))
	AudioServer.set_bus_mute(0,volume==0)

func save_preferences():
	var cfg:=ConfigFile.new()
	for prop in ["offset","volume","reduced","strict","scores"]:
		cfg.set_value("stage",score_key if prop=="scores" else prop,get(prop))
	cfg.save("user://game.cfg")
	apply_volume()

func accuracy()->float:
	var total:int=stats[0]+stats[1]+stats[2]+stats[3]
	if total==0:return 1.
	return (stats[0]+stats[1]*.75+stats[2]*.4)/total

func score()->int:
	return roundi((stats[0]+stats[1]*.75+stats[2]*.4)*1000000./(total-begin))

func rank_name()->String:
	var a:=accuracy()
	if a==1.:return "SS"
	if a>=.95:return "S"
	if a>=.88:return "A"
	if a>=.74:return "B"
	if a>=.58:return "C"
	return "D"

func start(automatic:bool,practice:int=-1):
	mode=PLAY
	auto=automatic
	table.automatic=automatic
	training=practice
	begin=0
	if practice>0:
		while begin<total-1 and int(notes[begin].act)<practice+1:begin+=1
	live_offset=offset
	live_strict=strict
	kernel.restart(begin,auto,live_strict)
	stats=[0,0,0,0]
	high=0
	combo=0
	recent.clear()
	pointers.clear()
	swipe_paths.clear()
	flicks.clear()
	table.launched.clear()
	target_history.clear()
	t=maxf(0.,float(notes[begin].start)-2.) if practice>0 else 0.
	if capture=="" and stills.is_empty() and not diagnostic:
		music.stream_paused=false
		music.play(t)

func hit(ev):
	var i:int=ev.index
	var grade:int=ev.grade
	stats[grade]+=1
	if grade<3:combo+=1
	else:combo=0
	high=maxi(combo,high)
	ev.at=float(notes[i].time)
	ev.combo=combo
	recent.append(ev)
	while recent.size()>14:recent.pop_front()
	if grade==3 or capture!="" or not stills.is_empty() or diagnostic:return
	var s:=2 if notes[i].cue!="" else i%2
	var p:=players[i%players.size()]
	p.stream=TONES[s]
	p.volume_db=linear_to_db([.255,.23,.305][s])
	p.play()

func is_front()->bool:
	return mode in [MENU,GUIDE,SETTINGS,PRACTICE] and not (mode==SETTINGS and resume_mode==PAUSE)

func refresh():
	var front:=is_front()
	var clock:=wall if front or mode==RESULT else t
	var count:=hero+1 if front else int(kernel.next())
	act=0
	if not front:
		while act<8 and t>=STARTS[act+1]:act+=1
	blend=1. if act==0 else smoothstep(STARTS[act],STARTS[act]+.74,t)
	table.update(clock,count,act,blend,reduced,front,mode==RESULT)
	if mode==PLAY and not auto:
		for j in target_history.keys():
			if j<count:target_history.erase(j)
		for j in range(count,mini(count+4,total)):
			if absf(notes[j].start-t)>.29:continue
			if not target_history.has(j):target_history[j]=[]
			var p:Vector2=contact_point(j)
			var trace:Array=target_history[j]
			trace.append(Vector3(p.x,p.y,t))
			while trace.size()>16 or t-trace[0].z>.078:trace.pop_front()
	var scene:int=SCENES[number-1][act]
	var from:int=SCENES[number-1][maxi(act-1,0)]
	var k:=blend
	if front:
		scene=0;from=0
	elif act>0 and not reduced:
		k=smoothstep(STARTS[act],STARTS[act]+(.35 if absf(STARTS[act]-peak)<.15 else .82),t)
	elif reduced:k=1.
	art.texture=scene_art(from)
	var bg:=art.material as ShaderMaterial
	bg.set_shader_parameter("other",scene_art(scene))
	bg.set_shader_parameter("crossfade",k)
	var tile:=Vector2(1. if number in [2,5] else 0.,1. if number in [3,5] else 0.)
	bg.set_shader_parameter("tile",tile)
	bg.set_shader_parameter("atlas",Vector2(1. if number!=4 and from>0 else 0.,1. if number!=4 and scene>0 else 0.))
	bg.set_shader_parameter("act",float(act))
	bg.set_shader_parameter("theme",float(number))
	bg.set_shader_parameter("gain",0. if reduced or front or mode==RESULT else 1.)
	bg.set_shader_parameter("song",clock if not reduced else 0.)
	bg.set_shader_parameter("pulse",table.shock)
	bg.set_shader_parameter("cover",1. if front or mode==RESULT else 0.)
	bg.set_shader_parameter("rush",.0 if reduced else table.focus)
	bg.set_shader_parameter("flash",.0 if reduced or front else .58*exp(-absf(t-peak-.08)*7.)+.18*table.shock)
	bg.set_shader_parameter("eclipse",table.focus)
	bg.set_shader_parameter("air",table.flight)
	bg.set_shader_parameter("bank",deg_to_rad(table.bank)*table.flight*.39)
	bg.set_shader_parameter("parallax",Vector2(table.aim.x*.007,-table.aim.y*.006-.043)*table.flight)
	bg.set_shader_parameter("split",0. if reduced or front else exp(-absf(t-peak-2.31)*4.))
	bg.set_shader_parameter("shift",.65 if act==3 else .22 if act==6 else .0)
	bg.set_shader_parameter("serenity",.16 if front else .125)
	bg.set_shader_parameter("ink",.86 if mode in [PAUSE,SETTINGS,GUIDE,PRACTICE] else 0.)
	var animate:bool=not front and mode!=RESULT and not reduced
	bass=(band(0)+band(1)+band(2))/3. if animate else 0.
	var point:Vector2=table.point(maxi(0,count-1)).clamp(Vector2.ZERO,Vector2(1600,900)) if count else Vector2(800,450)
	echo.set_shader_parameter("bass",bass)
	echo.set_shader_parameter("center",to_screen(point)/Vector2(canvas))
	echo.set_shader_parameter("rush",minf(table.shock*1.35,.89) if animate else 0.)
	echo.set_shader_parameter("spin",minf(1.,table.age*1.8) if animate and count and notes[count-1].cue!="" else 1.)
	echo.set_shader_parameter("wash",.25*table.focus)
	echo.set_shader_parameter("speed",table.speed)
	echo.set_shader_parameter("air",table.flight)
	echo.set_shader_parameter("roll",table.bank*.047)
	echo.set_shader_parameter("velocity",table.wind.limit_length(1.))
	echo.set_shader_parameter("focus",table.focus if animate else 0.)
	var fracture:=0.
	if animate and number!=4:
		fracture=table.shock*.82 if number in [2,5] and count>0 and notes[count-1].cue!="" else 0.
	elif animate:
		for at in [35.25,35.50,62.25,62.375,62.5,90.75,91.0,102.5,102.75,105.75,105.875]:
			fracture=maxf(fracture,exp(-absf(t-at)*25.))
	echo.set_shader_parameter("cut",fracture)
	echo.set_shader_parameter("print_ink",smoothstep(STARTS[6]-.33,STARTS[6]+.2,t)*(1.-smoothstep(STARTS[6]+7.59,STARTS[6]+8.,t)) if animate else 0.)
	echo.set_shader_parameter("storm",smoothstep(STARTS[6]+7.8,STARTS[6]+8.,t)*(1.-smoothstep(STARTS[7]-.24,STARTS[7]+.19,t)) if animate else 0.)
	echo.set_shader_parameter("cinders",smoothstep(end_at-5.,end_at-4.12,t)*(1.-smoothstep(end_at-3.45,end_at-2.5,t)) if animate else 0.)
	screen_fx.visible=false
	if animate:
		var at:=-1
		if t>peak-1.25 and t<peak+(1.95 if number==4 else 1.56):at=hero
		else:
			for i in cue_list:
				if i>=count:break
				if t-notes[i].time<.61:at=i
		if at>=0:
			var age:float=t-notes[at].time
			var anchor:Vector2=to_screen(table.point(at))/Vector2(canvas)
			if Rect2(-.12,-.12,1.24,1.24).has_point(anchor):
				screen_fx.visible=true
				impact_fx.set_shader_parameter("origin",anchor)
				impact_fx.set_shader_parameter("age",age)
				impact_fx.set_shader_parameter("kind",2. if at==hero else 1.)
				impact_fx.set_shader_parameter("variant",float(at%13))
				var success:=true
				for ev in recent:
					if ev.index==at:success=ev.grade!=3
				impact_fx.set_shader_parameter("power",1. if age<=0. or (success and at<count) else .20)
	ink.queue_redraw()

func band(i:int)->float:
	if spectrum.is_empty():return 0.
	return float(spectrum[clampi(int(t*60.),0,spectrum.size()/20-1)*20+i])/255.

func finish():
	mode=RESULT
	wall=0.
	if not auto and training<0 and replay==null:
		scores[int(live_strict)]=maxi(scores[int(live_strict)],score())
		save_preferences()

func _process(delta):
	wall+=delta
	if not stills.is_empty():
		if still_step>=stills.size():return
		var label:String=stills[still_step]
		if frame==0:
			start(true)
			t=duration if label=="result" else label.to_float()
			wall=2.
			reduced=false
			if label=="menu":mode=MENU
			if label=="guide":mode=GUIDE
			if label=="settings":mode=SETTINGS
			if label=="practice":mode=PRACTICE
			if label=="count":start(false,4);t=58.45
			if label=="reduced":reduced=true;t=34.9
			if label=="miss":start(false);t=4.29
			if label=="great":start(false);kernel.press(0,0,4.081);t=4.13
			if label=="pause":mode=PAUSE;t=40.2
		if mode in [PLAY,PAUSE]:
			for ev in kernel.advance(t):hit(ev)
			if t>=duration:finish()
	elif mode==PLAY:
		if capture!="" or diagnostic:
			t=float(maxi(frame-3,0)+jump)/fps
		elif music.playing:
			t=maxf(t,music.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()+live_offset*.001)
		elif t>=duration-1.:t=duration
		else:return
		if replay:replay.feed(self,t)
		for ev in kernel.advance(t):hit(ev)
		if t>=duration:finish()
	refresh()

func save_frame():
	if not stills.is_empty():
		frame+=1
		if frame<4 or still_step>=stills.size():return
		var label:String=stills[still_step]
		var pic:=get_viewport().get_texture().get_image()
		var result:=pic.save_png(still_dir+"/"+label+".png")
		print("SHOT ",label," ",pic.get_size()," ",result," / ",kernel.next())
		still_step+=1
		frame=0
		if still_step>=stills.size():get_tree().quit()
	elif capture!="":
		if frame>=3:
			var im:=get_viewport().get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			if output.put_data(im.get_data())!=OK:
				get_tree().quit(4)
				return
			if (frame-3)%(fps*10)==0:print("MOVIE ",frame-3," ",im.get_size()," / ",kernel.next())
		frame+=1
		if frame>=roundi((duration+3.)*fps)+3-jump:
			output.disconnect_from_host()
			capture=""
			if replay:replay.report(self)
			print("CAPTURE FINISHED ",stats," ",score())
			get_tree().quit()
	elif diagnostic:
		frame+=1
		if mode==RESULT:
			diagnostic=false
			if replay:replay.report(self)
			print("REPLAY ",stats," ",score())
			get_tree().quit()

func pause_game():
	if mode==PLAY:
		mode=PAUSE
		music.stream_paused=true
	elif mode==PAUSE:
		mode=PLAY
		music.stream_paused=false

func go_menu():
	for p in players:p.stop()
	music.stop()
	music.stream_paused=false
	mode=MENU
	training=-1
	auto=false
	wall=0.
	resume_mode=MENU

func action(a:String):
	match a:
		"play":start(false)
		"listen":start(true)
		"retry":start(auto,training)
		"home":go_menu()
		"back":
			if mode==SETTINGS:mode=resume_mode
			else:go_menu()
		"practice":mode=PRACTICE
		"pause":pause_game()
		"settings":
			resume_mode=mode
			mode=SETTINGS
		"guide":mode=GUIDE
		"motion":reduced=not reduced
		"strict":strict=not strict
		"earlier":offset=maxi(-250,offset-5)
		"later":offset=mini(250,offset+5)
		"up":volume=mini(100,volume+5)
		"down":volume=maxi(0,volume-5)
		"quit":get_tree().quit()
		_:
			if a.begins_with("select"):
				chosen=int(a.substr(6))
				if number!=chosen:get_tree().call_deferred("reload_current_scene")
				return
			if a.begins_with("act"):start(false,int(a.substr(3)))
	if mode==SETTINGS:save_preferences()
	refresh()

func eligible(side:int,pos:Vector2,keyboard:bool)->int:
	var pick:=-1
	var best:=10000.
	for i in range(kernel.next(),mini(total,kernel.next()+5)):
		if kernel.status(i)!=0:continue
		if side>=0 and i%2!=side:continue
		var n=notes[i]
		var delta:=absf(t-float(n.start))
		if delta>(.105 if live_strict else .16):continue
		var p:Vector2=contact_point(i)
		var d:=0. if keyboard else pos.distance_to(p)
		if not keyboard:
			# The finger may still be approaching the place the moving ring just left.
			for sample in target_history.get(i,[]):
				if absf(sample.z-t)<.078:d=minf(d,pos.distance_to(Vector2(sample.x,sample.y)))
		if d>clampf(table.step_size*.96,39.,62.):continue
		var merit:=d+delta*200.
		if merit<best:
			pick=i
			best=merit
	return pick

func on_press(id:int,pos:Vector2,side:int=-1):
	if side<0:
		for action_id in ink.buttons:
			if ink.buttons[action_id].has_point(pos):
				action(action_id)
				return
	if mode!=PLAY or auto:return
	var i:=eligible(side,pos,side>=0)
	if i<0:return
	if kernel.press(i,id,t):
		pointers[id]=i
		if notes[i].kind=="flick":
			var origin:Vector2=table.launch_pad(i)
			flicks[id]={"from":pos,"to":pos,"pad":origin,"unit":origin.direction_to(table.point(i))}
		if side<0 and notes[i].kind=="slide":
			swipe_paths[id]={"path":table.route(i)}
		# One mouse can hit a linked pair with its secondary button held.
		if id==10 and notes[i].kind=="chord" and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			var partner:=i-1 if i>0 and notes[i-1].time==notes[i].time else i+1
			kernel.press(partner,11,t)

func on_move(id:int,pos:Vector2):
	if mode!=PLAY or not pointers.has(id):return
	var i:int=pointers[id]
	if flicks.has(id):
		flicks[id].to=pos
		return
	if notes[i].kind!="slide":return
	if not swipe_paths.has(id):return
	var n=notes[i]
	var u:=clampf((t-n.start)/(n.time-n.start),0.,1.)
	var r:=Routes.follow(swipe_paths[id],table.route(i),pos,u,n.route=="line")
	kernel.drag(id,r.x,r.y,t)

func on_up(id:int):
	if pointers.has(id):
		if flicks.has(id):
			var data:Dictionary=flicks[id]
			var swipe:Vector2=data.to-data.from
			var along:float=data.unit.dot(swipe)
			var across:float=data.unit.cross(swipe)
			var grade:int=kernel.flick(id,along,across,t)
			if grade in [0,1,2]:
				table.launch(pointers[id],data.to,t,atan2(across,along),swipe.length())
			flicks.erase(id)
		if mode==PLAY or mode==PAUSE:kernel.release(id,t)
		pointers.erase(id)
		swipe_paths.erase(id)

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if mode in [PLAY,PAUSE]:pause_game()
		elif mode==MENU:get_tree().quit()
		else:action("back")
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode==PLAY and not auto and stills.is_empty() and replay==null:
		pause_game()

func _input(e):
	if not stills.is_empty() or capture!="" or diagnostic:return
	if e is InputEventKey and not e.echo:
		var key=e.physical_keycode
		if key in [KEY_D,KEY_K] and mode==PLAY:
			var side:=int(key==KEY_K)
			if e.pressed:on_press(20+side,Vector2.ZERO,side)
			else:on_up(20+side)
			return
		if not e.pressed:return
		if key==KEY_F11:
			var fs:=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif key==KEY_ESCAPE:
			if mode in [PLAY,PAUSE]:pause_game()
			elif mode!=MENU:action("back")
		elif mode==PLAY and key==KEY_SPACE:
			for k in [20,21]:kernel.drag(k,1.,0.,t)
		elif mode==MENU:
			match key:
				KEY_ENTER,KEY_SPACE:action("play")
				KEY_A:action("listen")
				KEY_H:action("guide")
				KEY_P:action("practice")
				KEY_S:action("settings")
		elif key==KEY_R and mode in [PLAY,RESULT,PAUSE]:action("retry")
		elif key==KEY_ENTER and mode==PAUSE:pause_game()
		elif key==KEY_ENTER and mode==RESULT:action("home")
		elif key==KEY_ENTER and mode==GUIDE:start(false)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:on_press(10,from_screen(e.position))
		else:on_up(10)
	elif e is InputEventMouseMotion:
		mouse=from_screen(e.position)
		on_move(10,mouse)
	elif e is InputEventScreenTouch or e is InputEventScreenDrag:
		dispatch_touch(e)

func dispatch_touch(e:InputEvent):
	if e is InputEventScreenTouch:
		if e.pressed:on_press(100+e.index,from_screen(e.position))
		else:
			if flicks.has(100+e.index):on_move(100+e.index,from_screen(e.position))
			on_up(100+e.index)
	elif e is InputEventScreenDrag:on_move(100+e.index,from_screen(e.position))
