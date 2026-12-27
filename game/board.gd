# SPDX-License-Identifier: MPL-2.0
extends Node3D
## One camera and one projection feed the meshes, hit testing and the ink overlay.
const FACE = preload("res://game/shaders/board.gdshader")
const STONE = preload("res://game/shaders/stone.gdshader")
const SHADOW = preload("res://game/shaders/shadow.gdshader")
const PIGMENTS = ["155358","215166","173950","373153","802d28","643449","173d51","175049","174947"]
const INLAYS = ["e6d3a4","e6ce9e","ddd1a9","d0c6ec","fcd889","ffd686","f7d49c","f1cf84","edd29f"]
const LIGHT = ["5aeacd","70ccf4","788ffc","d1aafb","ff9549","ff949a","63bcfb","ffcb64","a4eeb7"]
# Seven floats per sample: aim x/y, yaw, tilt, bank, boom length, field of view.
var path:PackedFloat32Array
var number:=4
var hero:=77
var peak:=60.
var palette:=PackedStringArray(PIGMENTS)
var launched:={}
var automatic:=false
var flight:=0.
var bank:=0.
var aim:=Vector3.ZERO
var altitude:=49.
var speed:=0.
var wind:=Vector2.ZERO
var distance_now:=49.
var screen_scale:=1.
var screen_margin:=0.
var lens:Camera3D
var pivot:Node3D
var face:ShaderMaterial
var colors:Array[ShaderMaterial]=[]
var stones:Array[MeshInstance3D]=[]
var shadows:Array[MeshInstance3D]=[]
var gone:Array[float]=[]
var delay:Array[float]=[]
var notes:Array
var black_count:=0
var white_count:=0
var shade:Color
var flat:=false
var step_size:=38.0
var shock:=0.0
var age:=10.0
var focus:=0.0
var scale_now:=1.0

func mesh(geometry:Mesh, mat:Material, at:Vector3)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.mesh=geometry
	m.material_override=mat
	m.position=at
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(m)
	return m

func setup(chart:Array, kernel):
	notes=chart
	lens=Camera3D.new()
	lens.position.z=49.0
	lens.fov=rad_to_deg(2.0*atan(12.0/49.0))
	add_child(lens)
	lens.current=true
	pivot=Node3D.new()
	add_child(pivot)
	var slab:=BoxMesh.new()
	slab.size=Vector3(19.84,19.84,.70)
	var base:=StandardMaterial3D.new()
	base.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	base.albedo_color=Color("162328")
	mesh(slab,base,Vector3(0,0,-.37))
	var band:=BoxMesh.new()
	band.size=Vector3(19.86,19.86,.055)
	var metal:=base.duplicate()
	metal.albedo_color=Color("bb854a")
	mesh(band,metal,Vector3(0,0,-.56))
	face=ShaderMaterial.new()
	face.shader=FACE
	var surface:=QuadMesh.new()
	surface.size=Vector2.ONE*19.84
	mesh(surface,face,Vector3.ZERO)
	var stone:=SphereMesh.new()
	stone.radial_segments=48
	stone.rings=24
	var shade_mat:=ShaderMaterial.new()
	shade_mat.shader=SHADOW
	var patch:=QuadMesh.new()
	patch.size=Vector2.ONE*1.32
	for k in 2:
		var m:=ShaderMaterial.new()
		m.shader=STONE
		m.set_shader_parameter("white",k==1)
		colors.append(m)
	for i in notes.size():
		stones.append(mesh(stone,colors[i%2],location(i,.195)))
		shadows.append(mesh(patch,shade_mat,location(i,.016)+Vector3(.06,-.07,0)))
		gone.append(1e6)
		delay.append(0.)
		var removed:PackedInt32Array=kernel.captures(i)
		for j in removed.size():
			gone[removed[j]]=notes[i].time
			delay[removed[j]]=.0625*(j+1)

func location(i:int,h:float=.0)->Vector3:
	return Vector3(notes[i].x-9,9-notes[i].y,h)

func project(p:Vector3)->Vector2:
	var world:=pivot.global_transform*p
	# Clamp projections of retired, off-camera stones before drawing ink trails.
	var v:Vector3=lens.global_transform.affine_inverse()*world
	if v.z>-.12:return Vector2(-3000,-3000)
	return (lens.unproject_position(world)/screen_scale-Vector2(screen_margin,0.)).clamp(Vector2(-3200,-1900),Vector2(4800,2800))

func point(i:int)->Vector2:
	return project(location(i,.08))

func tail(i:int)->Vector2:
	var p:=location(i,.08)
	var dir:=Vector3((1. if p.x<0 else -1.),(.72 if p.y<0 else -.72),0)
	if i%3==0:dir.x*=.2
	if i%3==1:dir.y=0.
	return project(p+dir.normalized()*3.25)

# The launch marker and the target share a screen-space arrow. The projectile
# then travels in world space, following the board even during a camera roll.
func launch_pad(i:int)->Vector2:
	var point_px:=point(i)
	var dir:=point_px.direction_to(tail(i))
	if dir.length()<.9:dir=Vector2.RIGHT
	var limit:=Rect2(293,127,1014,606)
	var d:=clampf(step_size*3.6,156.,234.)
	if not limit.has_point(point_px+dir*d):
		dir=point_px.direction_to(Vector2(800,435))
	return point_px+dir*d

func in_plane(p:Vector2)->Vector3:
	var px:=(p+Vector2(screen_margin,0))*screen_scale
	var v:=lens.project_ray_normal(px)
	var o:=lens.project_ray_origin(px)
	return o+v*((.195-o.z)/minf(-.0001,v.z))

func launch(i:int,origin:Vector2,when:float,angle:float,power:float):
	var target:=location(i,.195)
	var offset:Vector3=(in_plane(origin)-target).limit_length(7.)
	if offset.length()<1.:offset=Vector3.RIGHT*1.3
	var apex:=clampf(.7+power/92.,.8,2.1)
	# Keep the metal stage's power slides low during its steepest dives.
	if number==5:apex=minf(apex,1.38-.46*smoothstep(1.8,3.65,scale_now))
	launched[i]={"start":when,"offset":offset,"bend":sin(angle),"height":apex}

func projectile(i:int,t:float)->Vector3:
	var shot:Dictionary=launched[i]
	var u:=clampf((t-shot.start)/maxf(.01,notes[i].time-shot.start),0.,1.)
	var v:Vector3=shot.offset
	# Constant rolling friction, a small ramp, then ballistic flight.
	var s:=u*(1.28-.28*u)
	var jump:=clampf((u-.18)/.82,0.,1.)
	var height:float=shot.height*4.*jump*(1.-jump)
	var side:Vector3=Vector3(-v.y,v.x,0)*shot.bend*s*(1.-s)
	return location(i,.195+height)+v*(1.-s)+side

func key(index:int,field:int,u:float)->float:
	return lerpf(path[index+field],path[index+7+field],u)

func camera_at(t:float,reduced:bool,menu:bool,finished:bool):
	var frame:=clampf(t*60.,0.,path.size()/7.-1.0001)
	var i:=floori(frame)*7
	var u:=frame-floorf(frame)
	var yaw:=key(i,2,u)
	var tilt:=key(i,3,u)
	bank=key(i,4,u)
	distance_now=key(i,5,u)
	var fov:=key(i,6,u)
	aim=Vector3(key(i,0,u),key(i,1,u),0.)
	flight=smoothstep(36.,75.,absf(tilt))
	speed=0.
	wind=Vector2.ZERO
	var z:=12./(distance_now*tan(deg_to_rad(fov*.5)))
	if reduced or menu or finished:
		flight=0.
		z=.99
		tilt=0.
		yaw=0.
		bank=0.
		aim=Vector3.ZERO
		fov=rad_to_deg(2.*atan(12./49.))
		if menu or finished:
			tilt=32.-cos(t*.52)*3. if not reduced else 25.
			yaw=-14.+sin(t*.47)*3. if not reduced else -8.
			bank=-5.+3.*cos(t*.4) if not reduced else -7.
			z=1.04 if menu else .87
		distance_now=49./z
	else:
		var j:=mini(i+28,path.size()-7)
		wind=Vector2(path[j]-path[i],path[i+1]-path[j+1]).rotated(deg_to_rad(-yaw-bank))
		speed=minf(1.,wind.length()*.64+absf(path[j+2]-path[i+2])*.022+absf(path[j+5]-path[i+5])*.044)
		bank+=shock*1.48*sin(t*63.)
		distance_now*=1.-shock*.037
	flat=absf(tilt)<.001 and absf(bank)<.001
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL if flat else Camera3D.PROJECTION_PERSPECTIVE
	lens.fov=fov
	lens.size=24./z
	var view:=Basis(Vector3.BACK,deg_to_rad(bank))*Basis(Vector3.RIGHT,deg_to_rad(-tilt))*Basis(Vector3.BACK,deg_to_rad(yaw))
	var pan:=Vector3.ZERO
	if menu or finished:
		pan=Vector3(9.55 if menu else 9.,-.3,0.)/z
	elif not reduced:
		pan=Vector3(cos(t*107.),sin(t*112.),0)*shock*.23/z
	lens.transform=Transform3D(view.transposed(),aim+view.transposed()*(Vector3.BACK*distance_now-pan))
	altitude=lens.position.z
	step_size=37.5*z
	scale_now=z

func update(t:float,count:int,act:int,blend:float,reduced:bool,menu:bool,finished:bool):
	var fixed:=menu or finished
	var last:=maxi(0,count-1)
	age=9. if fixed or count==0 else maxf(0,t-notes[last].time)
	var hit:float=notes[last].weight
	var loud:=not str(notes[last].cue).is_empty()
	shock=exp(-age*9.)*(.9 if loud else .13+.23*hit) if not reduced else 0.
	focus=smoothstep(peak-2.4,peak-.19,t)*(1.-smoothstep(peak,peak+.85,t)) if not fixed else 0.
	camera_at(t,reduced,menu,finished)
	var prev:=maxi(0,act-1)
	shade=Color(LIGHT[prev]).lerp(Color(LIGHT[act]),blend)
	var flash:=0. if reduced else exp(-age*5.)*(.31+hit*.69)
	face.set_shader_parameter("pigment",Color(palette[prev]).lerp(Color(palette[act]),blend))
	face.set_shader_parameter("inlay",Color(INLAYS[prev]).lerp(Color(INLAYS[act]),blend))
	face.set_shader_parameter("shine",shade)
	var paper:=smoothstep(51.5,52.3,t)*(1.-smoothstep(56.3,57.85,t))
	paper+=smoothstep(75.7,76.52,t)*(1.-smoothstep(81.44,83.1,t))
	if number!=4:paper=.63 if act==5 and number==3 else 0.
	face.set_shader_parameter("paper",0. if fixed else paper)
	face.set_shader_parameter("veil",.7 if not reduced and not fixed and act in [1,4,7] else 0.)
	face.set_shader_parameter("song",0. if reduced else t)
	face.set_shader_parameter("age",age)
	face.set_shader_parameter("focus",focus)
	face.set_shader_parameter("pulse",flash)
	face.set_shader_parameter("rift",0. if reduced or fixed else exp(-absf(t-peak-2.32)*4.))
	face.set_shader_parameter("impact",Vector2(notes[last].x-9,notes[last].y-9))
	face.set_shader_parameter("wedge",Vector2(notes[hero].x-9,notes[hero].y-9))
	face.set_shader_parameter("flare",.72 if menu else exp(-absf(t-peak)*2.))
	for mat in colors:
		mat.set_shader_parameter("reflection",shade)
		mat.set_shader_parameter("beat",flash)
		mat.set_shader_parameter("flatness",1. if flat else 0.)
		mat.set_shader_parameter("height",altitude)
		mat.set_shader_parameter("boom",distance_now)
		mat.set_shader_parameter("air",flight)
		mat.set_shader_parameter("special",focus)
		mat.set_shader_parameter("mark",Vector2(notes[hero].x-9,9-notes[hero].y))
	var next:=mini(notes.size()-1,count)
	var note=notes[next]
	var cue:=smoothstep(1.22,.11,float(note.start)-t) if not fixed and not reduced and count<notes.size() else 0.
	face.set_shader_parameter("next_point",Vector2(note.x-9,note.y-9))
	face.set_shader_parameter("target_light",Vector3(1.,.31,.06) if next%2==0 else Vector3(.03,1.,.83))
	face.set_shader_parameter("beacon",cue*smoothstep(1.1,2.8,scale_now))
	face.set_shader_parameter("pressure",smoothstep(1.45,3.6,scale_now)*cue)
	face.set_shader_parameter("air",flight)
	face.set_shader_parameter("speed",speed)
	face.set_shader_parameter("boom",distance_now)
	var game_t:=peak if menu else float(notes[-1].time)+3. if finished else t
	white_count=0
	black_count=0
	if automatic and count<notes.size() and note.kind=="flick" and not fixed and t>=note.start+.1 and not launched.has(count):
		launch(count,launch_pad(count).move_toward(point(count),78.),note.start+.1,0.,78.)
	for i in notes.size():
		var fx_age:float=game_t-gone[i]-delay[i]
		if i==count and not fixed and launched.has(i) and game_t<=notes[i].time:
			var flying:=projectile(i,game_t)
			stones[i].visible=true
			shadows[i].visible=true
			stones[i].position=flying
			stones[i].scale=Vector3(.96,.96,.4)
			shadows[i].position=Vector3(flying.x+.1,flying.y-.08,.016)
			shadows[i].scale=Vector3.ONE*(1.1+.15*flying.z)
			continue
		var show:=i<count and (gone[i]>game_t or (not fixed and not reduced and fx_age<.28))
		stones[i].visible=show
		shadows[i].visible=show
		if not show:continue
		var passed:=maxf(0.,game_t-float(notes[i].time)) if not fixed else 10.
		var fall:=pow(1.-smoothstep(0.,.118,passed),2.) if not reduced else 0.
		if notes[i].kind=="flick":fall=0.
		var lift:=smoothstep(-.035,.28,fx_age) if not reduced else 0.
		shadows[i].position=location(i,.016)+Vector3(.06,-.07,0)
		var radius:float=(.965+fall*.14)*(1.-lift)
		stones[i].position=location(i,.195+(.74-.31*flight)*fall+lift*1.66)
		var impulse:=.19*exp(-passed*31.) if notes[i].kind=="flick" and not reduced else 0.
		stones[i].scale=Vector3(radius*(1.+impulse),radius*(1.+impulse),radius*(.26 if flat else .40)*(1.-impulse))
		shadows[i].scale=Vector3(1.17,1.11,1.)*maxf(.001,1.-lift)
		if gone[i]>game_t:
			if i%2==0:black_count+=1
			else:white_count+=1
