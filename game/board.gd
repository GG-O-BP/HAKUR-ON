# SPDX-License-Identifier: MPL-2.0
extends Node3D
## One camera and one projection feed the meshes, hit testing and the ink overlay.
const FACE = preload("res://game/shaders/board.gdshader")
const STONE = preload("res://game/shaders/stone.gdshader")
const SHADOW = preload("res://game/shaders/shadow.gdshader")
const PIGMENTS = ["155358","215166","173950","373153","802d28","643449","173d51","175049","174947"]
const INLAYS = ["e6d3a4","e6ce9e","ddd1a9","d0c6ec","fcd889","ffd686","f7d49c","f1cf84","edd29f"]
const LIGHT = ["5aeacd","70ccf4","788ffc","d1aafb","ff9549","ff949a","63bcfb","ffcb64","a4eeb7"]
# seconds, x/y tilt, roll, board magnification, focus x/y in intersections
const SHOTS = [
 [0,-49,-12,-24,.76,9,9],[2,-22,10,4,.90,9,9],[3.6,0,0,0,1.,9,9],
 [7.2,0,0,0,1.,9,9],[9,-18,-10,-6,1.14,11,12],[12,12,12,4,1.01,8,10],
 [15,22,-9,-5,1.04,9,8],[18,0,0,0,.97,9,9],[20,0,0,0,1.,9,9],
 [22,-25,9,6,1.06,8,10],[25,11,19,-8,1.27,5,9],[28,20,7,4,1.32,5,8],
 [30,9,-18,8,1.22,7,7],[32,-9,-3,-4,1.10,10,6],[35.5,0,0,0,1.,9,9],
 [36.5,0,0,0,1.,9,9],[38,-19,-18,-5,1.28,13,9],[41,-28,9,8,1.32,13,8],
 [44,-14,22,-3,1.14,13,9],[47,19,15,-11,1.28,13,8],[49,24,-5,3,1.19,11,9],
 [51,9,-15,7,1.08,10,9],[52,0,0,0,1.,9,9],[54,0,0,0,1.06,8,8],
 [57,-15,16,-7,1.25,7,6],[58.4,-27,-12,5,1.22,8,7],[59.78,0,0,0,1.60,10,8],
 [60,0,0,0,1.60,10,8],[60.38,-31,6,-6,1.02,10,8],[61.25,-34,18,-11,.96,9,8],
 [62.2,-12,13,4,1.25,10,9],[63,13,-17,-8,1.33,11,9],[66,-14,-11,8,1.30,13,10],
 [68,-28,-6,5,1.31,14,10],[70,15,14,-5,1.23,13,10],[71,0,0,0,1.23,11,9],
 [72,0,0,0,1.05,11,9],[74,-20,8,7,1.02,10,10],[76,-8,-16,4,1.,10,10],
 [78,0,0,0,1.,9,9],[81,0,0,0,1.17,8,10],[84,20,17,-9,1.17,7,8],
 [87,27,-7,6,1.18,6,9],[90,-12,-18,7,1.12,7,9],[92,0,0,0,.98,9,9],
 [95,0,0,0,1.,9,9],[98,26,4,-8,.99,9,10],[100,-14,-11,6,1.05,10,10],
 [103,6,-18,2,1.04,11,9],[106,23,10,-7,1.,9,9],[108,0,0,0,.98,9,9],
 [110,-18,15,6,1.16,6,13],[113,-26,-7,7,1.06,7,12],[116,19,-6,-5,1.01,8,9],
 [118,8,14,4,1.02,10,10],[120,-24,6,4,1.08,13,11],[121.90,-26,-12,-4,1.20,13,9],
 [122.5,4,14,5,1.09,12,9],[124,11,-7,0,1.02,10,10],[126,0,0,0,1.,9,9],
 [127,0,0,0,.98,9,9],[130,-18,0,0,.92,9,9]]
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
	stone.radial_segments=28
	stone.rings=14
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
	return lens.unproject_position(pivot.global_transform*p)

func point(i:int)->Vector2:
	return project(location(i,.08))

func tail(i:int)->Vector2:
	var p:=location(i,.08)
	var dir:=Vector3((1. if p.x<0 else -1.),(.72 if p.y<0 else -.72),0)
	if i%3==0:dir.x*=.2
	if i%3==1:dir.y=0.
	return project(p+dir.normalized()*3.25)

func camera_at(t:float,reduced:bool,menu:bool,finished:bool):
	var j:=0
	while j<SHOTS.size()-2 and t>SHOTS[j+1][0]:
		j+=1
	var a=SHOTS[j]
	var b=SHOTS[j+1]
	var f:=smoothstep(float(a[0]),float(b[0]),t)
	var rot:=Vector3(a[1],a[2],a[3]).lerp(Vector3(b[1],b[2],b[3]),f)
	var z:=lerpf(a[4],b[4],f)
	var aim:=Vector3(a[5]-9,9-a[6],0).lerp(Vector3(b[5]-9,9-b[6],0),f)
	if reduced:
		rot=Vector3.ZERO
		aim=Vector3.ZERO
		z=.99
	if menu or finished:
		rot=Vector3(-32.+cos(t*.52)*3.,-14.+sin(t*.47)*3.,-19.+3.*cos(t*.4))
		z=1.04 if menu else .87
		aim=Vector3.ZERO
		if reduced:rot=Vector3(-25,-8,-15)
	flat=rot.length()<.01
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL if flat else Camera3D.PROJECTION_PERSPECTIVE
	lens.size=24.
	if not reduced and not menu and not finished:
		rot.z+=shock*1.75*sin(t*63.)
		z+=shock*.055
	pivot.rotation_degrees=rot
	pivot.scale=Vector3.ONE*z
	pivot.position=-(pivot.basis*aim)*.68
	if menu or finished:
		pivot.position.x=9.55 if menu else 9.
		pivot.position.y=-.3
	elif not reduced:
		pivot.position+=Vector3(cos(t*107.),sin(t*112.),0)*shock*.22
	step_size=37.5*z
	scale_now=z

func update(t:float,count:int,act:int,blend:float,reduced:bool,menu:bool,finished:bool):
	var fixed:=menu or finished
	var last:=maxi(0,count-1)
	age=9. if fixed or count==0 else maxf(0,t-notes[last].time)
	var hit:float=notes[last].weight
	var loud:=not str(notes[last].cue).is_empty()
	shock=exp(-age*9.)*(.9 if loud else .13+.23*hit) if not reduced else 0.
	focus=smoothstep(57.6,59.81,t)*(1.-smoothstep(60.,60.85,t)) if not fixed else 0.
	camera_at(t,reduced,menu,finished)
	var prev:=maxi(0,act-1)
	shade=Color(LIGHT[prev]).lerp(Color(LIGHT[act]),blend)
	var flash:=0. if reduced else exp(-age*5.)*(.31+hit*.69)
	face.set_shader_parameter("pigment",Color(PIGMENTS[prev]).lerp(Color(PIGMENTS[act]),blend))
	face.set_shader_parameter("inlay",Color(INLAYS[prev]).lerp(Color(INLAYS[act]),blend))
	face.set_shader_parameter("shine",shade)
	var paper:=smoothstep(51.5,52.3,t)*(1.-smoothstep(56.3,57.85,t))
	paper+=smoothstep(75.7,76.52,t)*(1.-smoothstep(81.44,83.1,t))
	face.set_shader_parameter("paper",0. if fixed else paper)
	face.set_shader_parameter("veil",.7 if not reduced and not fixed and act in [1,4,7] else 0.)
	face.set_shader_parameter("song",0. if reduced else t)
	face.set_shader_parameter("age",age)
	face.set_shader_parameter("focus",focus)
	face.set_shader_parameter("pulse",flash)
	face.set_shader_parameter("rift",0. if reduced or fixed else exp(-absf(t-62.32)*4.))
	face.set_shader_parameter("impact",Vector2(notes[last].x-9,notes[last].y-9))
	face.set_shader_parameter("wedge",Vector2(1,-1))
	face.set_shader_parameter("flare",.72 if menu else exp(-absf(t-60.)*2.))
	for mat in colors:
		mat.set_shader_parameter("reflection",shade)
		mat.set_shader_parameter("beat",flash)
		mat.set_shader_parameter("flatness",1. if flat else 0.)
	var game_t:=60. if menu else 130. if finished else t
	white_count=0
	black_count=0
	for i in notes.size():
		var fx_age:float=game_t-gone[i]-delay[i]
		var show:=i<count and (gone[i]>game_t or (not fixed and not reduced and fx_age<.28))
		stones[i].visible=show
		shadows[i].visible=show
		if not show:continue
		var passed:=maxf(0.,game_t-float(notes[i].time)) if not fixed else 10.
		var fall:=pow(1.-smoothstep(0.,.118,passed),2.) if not reduced else 0.
		var lift:=smoothstep(-.035,.28,fx_age) if not reduced else 0.
		var radius:float=(.965+fall*.22)*(1.-lift)
		stones[i].position=location(i,.195+.75*fall+lift*1.66)
		stones[i].scale=Vector3(radius,radius,radius*(.26 if flat else .40))
		shadows[i].scale=Vector3.ONE*maxf(.001,1.-lift)
		if gone[i]>game_t:
			if i%2==0:black_count+=1
			else:white_count+=1
