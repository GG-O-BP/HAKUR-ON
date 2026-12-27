# SPDX-License-Identifier: MPL-2.0
extends "res://game/interface.gd"
## Decorative animation is analytical in song time so seeking and recording match.
const BLACK_FX=Color("ff5727")
const WHITE_FX=Color("36ffdf")
const AIR=Color("bffff8")
const PI_2=PI/2
func side_color(i:int)->Color:
	return BLACK_FX if i%2==0 else WHITE_FX

func paper(t:float,act:int):
	if game.reduced:return
	var rain:=act in [2,6]
	var fire:=act in [4,5]
	var bloom:=act>=7
	var spd:=1.8 if rain or fire else .75
	for j in 127:
		var n:=j*13.712
		var d:=fposmod(n*.5763,1.)
		var s:=sin(n)*.4+.6
		var v:=t*(.45+d)*spd
		var xx:float=fposmod(n*690.4+(v*55. if not rain else -v*162.)+sin(n+v)*45.,1660.+2.*game.margin)-30.-game.margin
		var yy:=fposmod(n*93.22+v*(420. if rain else -95. if fire else 56.)+26.*cos(v*.77+n),970.)-35.
		var p:=Vector2(xx,yy)
		var a:float=(.41+.38*cos(n+v))*smoothstep(255.,518.,absf(xx-800.))
		if a<.008:continue
		if rain:
			rule(p,p+Vector2(-6,16)*(1.+s),Color(AIR,a*.66),1.+s)
		elif bloom and j%3==0:
			var angle:=v+n*8.
			var f:=Vector2.from_angle(angle)*s*10.
			var k:=f.orthogonal()*.48*maxf(.13,absf(cos(angle*.7)))
			if k.length()<.47:continue
			draw_colored_polygon(PackedVector2Array([p-f,p-k,p+f,p+k]),Color(RED if j%2 else LITE,a))
		else:
			var c:=GOLD if not fire or j%3==0 else RED
			if j%7==0:
				glow(p,18.*s,Color(c,a*.5))
				star(p,5.*s,Color(c,a),.38)
			else:rhombus(p,1.+s*2.,Color(c,a),1.44)
	# Delicate bowed strings on the margins, plucked by each attack.
	if game.mode!=game.PLAY or t<2.:return
	for side in [-1.,1.]:
		for j in 4:
			var pts:=PackedVector2Array()
			for i in 54:
				var u:=i/53.
				var amp:float=38.+38.*sin(t*.79+j*.06)+game.table.shock*52.
				var y:=u*950-25
				var x:=sin(t*.82+u*7.+j*.12+side)*amp+(97.+j*9.)+(250.+60*cos(t))*(u-.5)**2
				if act==3:x*=.55
				pts.append(Vector2(800.+side*(800.-x),y))
			draw_polyline(pts,Color(GOLD,.084+j*.025),.9,true)

func trails(t:float):
	if game.reduced:return
	for ev in game.recent:
		var a:float=t-ev.at
		if a<0. or a>1.4:continue
		var i:int=ev.index
		var n=game.notes[i]
		var p:Vector2=game.table.point(i)
		var c:Color=side_color(i)
		var bad:bool=ev.grade==3
		var hero:bool=n.cue!=""
		var amp:float=.75+n.weight*.4
		var f:=exp(-a*5.)
		if bad:
			for j in [-1.,1.]:
				rule(p-Vector2(18,18*j),p+Vector2(18,18*j),Color(RED,f),4.)
		elif a<.73:
			var r:=20.+(1.-exp(-a*6.))*amp*(84.+22.*smoothstep(1.6,4.3,game.table.scale_now))
			glow(p,100.*amp,Color(c,f*.58))
			glow(p,27.,Color(LITE,f*.96),4.)
			arc(p,r,Color(c,f*.79),1.5+f*3.)
			arc(p,r*.68,Color(LITE,f*.75),2.)
			var particles:=31 if hero else 13
			for j in particles:
				var dir:=Vector2.from_angle(2.39996*j+i*5.)
				var dist:float=(.56+.44*cos(j*1.638))*(205. if hero else 90.)*amp
				var pos:=p+dir*(21.+dist*(1.-exp(-a*4.)))+Vector2.DOWN*61.*a*a
				var col:=Color(GOLD if j%2 else c,(1.-a/.73)**1.7)
				if j%3==0:star(pos,7.*(1.-a/.73),col,a*4.+j)
				else:rule(pos,pos+dir*(1.+10.*f),col,1.8)
			if n.kind=="chord":
				for j in 4:
					var dir:=Vector2.from_angle(j*PI_2+PI*.25)
					rule(p+dir*22,p+dir*(40+165.*a),Color(GOLD,f),4.*f)
		for k in ev.removed.size():
			var u:float=a-.0625*(k+1)
			if u<0. or u>.92:continue
			var start:Vector2=game.table.point(ev.removed[k])
			var dir:=(start-p).normalized().rotated(sin(k)*.7)
			var q:Vector2=start+dir*(u*180.)+Vector2(0,-u*185.+u*u*66.)
			var alpha:=1.-smoothstep(.05,.88,u)
			glow(q,43.,Color(GOLD,.82*alpha))
			star(q,16*alpha,Color(LITE,alpha),u*4)
			arc(start,20.+u*56.,Color(GOLD,alpha*.67),2.)
			for j in 5:
				var v:=Vector2.from_angle(j*TAU/5.+u*2.4)
				rhombus(q+v*u*85.,4.*alpha,Color(GOLD,alpha),2.)
		if n.kind=="flick" and not bad:
			var ring:=1.-smoothstep(.0,.39,a)
			if ring>.005:
				for j in 14:
					var d:=Vector2.from_angle(j*TAU/14.+i)
					var r:=34.+(1.-ring)*(66.+23.*sin(j*4.8))
					rule(p+d*r,p+d*(r+ring*49.),Color(GOLD,ring),4.*ring)
		if hero and not bad and (i!=game.hero or a<.21):
			if game.number==4:flourish(n.n,p,a,c)
			else:signature(n.n,p,a,c)

func flourish(n:int,p:Vector2,a:float,c:Color):
	var k:=1.-smoothstep(.12,1.35,a)
	if k<.006:return
	match n:
		1,37,51,69:
			var speed:float=160.+n*1.9
			for j in 3:
				var r:=a*speed-j*23.
				if r<=0.:continue
				arc(p,r,Color(GOLD,k*.59),1.5)
				for h in 8:
					var v:=Vector2.from_angle(PI*.25*h+a*(1. if j%2==0 else -1.))
					star(p+v*r,(9.-j*2)*k,Color(LITE,k),.5*a)
		77:
			for j in 42:
				var dir:=Vector2.from_angle(j*2.4)
				var pos:=p+dir*(26.+fposmod(j*.34-a,1.)*279.)
				rule(pos,pos+dir*27.,Color(GOLD,k*.51),1.6)
		78:
			var spread:=smoothstep(.0,.91,a)
			# Golden eclipse and an expanding, broken ink circle at the actual wedge.
			for j in 6:
				var rad:=34.+(405.+j*14.)*spread
				arc(p,rad,Color(GOLD,k*(.81-j*.1)),6.-j*.8,j*1.35+a*2.,3.78)
			for j in 64:
				var d:=Vector2.from_angle(j*TAU/64.+a*.45)
				var r:=38.+spread*(86.+105.*(sin(j*34.5)*.5+.5))
				rule(p+d*r,p+d*(r+32.+j%5*11.),Color(GOLD,k*.77),2.)
				if j%4==0:star(p+d*(r+23.),11.*k,Color(LITE,k),a)
			glow(p,225.,Color(GOLD,k*.37))
			glow(p,7.+a*19.,Color(LITE,k),31.)
			arc(p,27.,Color(GOLD,k),4.)
		79:
			for side in [-1.,1.]:
				var pts:=PackedVector2Array([p])
				for i in 18:
					var u:=i/17.
					var pos:Vector2=p+Vector2(-267.*u+21.*sin(i*5.2),465.*u)*side*smoothstep(0.,.17,a)
					pts.append(pos)
				draw_polyline(pts,Color(RED,k*.5),12.*k+.8,true)
				draw_polyline(pts,Color(GOLD,k),2.,true)
		91:
			# The wedge itself comes off the board. Leave its shadow in gold.
			var wedge:Vector2=game.table.point(77)
			for j in 12:
				var dir:=Vector2.from_angle(j*TAU/12.)
				var out:=wedge+dir*(24.+140.*(1.-exp(-a*4.)))
				arc(out,20.,Color(GOLD,.79*k),3.,dir.angle()-.25,.45)
				rule(out,out-dir*22.,Color(LITE,k*.62),1.4)
			arc(wedge,24.,Color(LITE,k),2.3)
		87,94,115,138,178:
			for j in 6:
				var turn:=j*PI/3.+a*(1. if n%2==0 else -1.)*2.
				var radius:=32.+a*119.
				arc(p,radius,Color(GOLD,k*.77),3.,turn,.8)
				rule(p+Vector2.from_angle(turn)*radius,p+Vector2.from_angle(turn+.65)*(radius+40*k),Color(c,k*.87),2.)
		176,180:
			var eased:=1.-exp(-a*3.)
			for i in 8:
				var u:=i*PI*.25
				var pp:=p+Vector2.from_angle(u)*eased*194.
				arc(pp,194.*eased,Color(GOLD,k*.53),1.8,u+PI*.34,PI*1.32)
				star(pp,15*k,Color(LITE,k),a)
				arc(p,270.*eased,Color(LITE,k*.51),2.,u-a,.46)
			glow(p,50.,Color(LITE,k*.8),12.)

func prelude(t:float):
	if game.reduced:return
	if game.number==4 and t>=57.85 and t<60.:
		var q:Vector2=game.table.point(77)
		var u:=smoothstep(57.85,59.94,t)
		for j in 4:
			arc(q,34.+(1.-u)*(248.+35*j),Color(GOLD,.19+.07*j),1.2,j*PI*.5+t,.96)
		for j in 48:
			var d:=Vector2.from_angle(j*2.399+u*1.03)
			var r:=38.+fposmod(j*28.55-t*215.,455.)*(1.-u*.82)
			rule(q+d*r,q+d*(r+16.),Color(GOLD,.54*u),1.7)
	if game.number==4 and t>=121.18 and t<122.:
		var shade:=smoothstep(121.18,121.96,t)*.37
		for j in game.kernel.captures(175):
			var p:Vector2=game.table.point(j)
			arc(p,21.+sin(16.*t+j)*3.,Color(GOLD,.9*shade),2.)
			glow(p,29.,Color(RED,.57*shade))
	if t>=game.end_at:
		var a:=smoothstep(game.end_at,game.end_at+1.,t)
		var p:Vector2=game.table.point(game.total-1)
		for j in 3:
			arc(p,25.+a*(11.+j*9.),Color(GOLD,.8-a*.13),1.85,t+j*2.1,1.9)
	if t<3.45:
		var amount:=smoothstep(.0,.58,t)*(1.-smoothstep(2.31,3.44,t))
		draw_rect(Rect2(-game.margin,0,1600+2*game.margin,900),Color(BLACK,.43*amount))
		brush(Vector2(497,451),565,157,Color(BLACK,.72*amount))
		label("제 %d 국     /     이세돌   ×   알파고"%game.number,800,365,31,SERIF,Color(GOLD,amount),-1)
		label(game.details.name,800,505,144,BRUSH,Color(LITE,amount),-1)
		label(game.details.genre+"    /    %d BPM"%int(game.details.bpm),800,583,22,EN,Color(GOLD,amount),-1)

func wedge(a:float):
	var entry:=1.-exp(-a*8.)
	var k:float=entry*(1.-smoothstep(1.47,1.85,a))
	var p:Vector2=game.table.point(77)
	# A two-second camera break between W78 and B79.
	for j in 2:
		var bar:=47.*(1.-smoothstep(1.47,1.85,a))
		draw_rect(Rect2(-game.margin,(900.-bar)*j,1600+2*game.margin,bar),Color(BLACK,k))
	var x:float=158.-game.margin*.5-65.*(1.-k)
	glow(Vector2(x,408.),331.,Color(BLACK,.84*k),.83)
	for i in 4:
		var strength:=smoothstep(i*.086,i*.086+.21,a)*(1.-smoothstep(1.56,1.85,a))
		var y:=256.+i*125.+(40. if i>1 else 0.)+23.*(1.-strength)
		label(["신","의","한","수"][i],x,y,150,BRUSH,Color(LITE,strength),-1,.22)
	if a>.3 and a<1.68:seal(Vector2(x+63,610),"妙",55)
	var right:float=1432.+game.margin*.5
	var reveal:=1.-smoothstep(1.47,1.85,a)
	glow(Vector2(right,442.),240.,Color(BLACK,.78*reveal))
	label("백",right,324,61,SERIF,Color(LITE,reveal),-1)
	label("78",right,516,209,NUM,Color(GOLD,reveal),-1,.35)
	rule(Vector2(right-87,558),Vector2(right+87,558),Color(GOLD,reveal),1.65)
	label("이세돌    /    L11",right,616,27,SERIF,Color(LITE,reveal),-1)
	if not game.recent.is_empty() and game.recent[-1].index==77:
		var grade:int=game.recent[-1].grade
		label(MARKS[grade],right,680,38,NUM,Color(GRADES[grade],k),-1,.6)
	for j in 3:
		arc(p,26.+j*5.,Color(GOLD,k),1.5,a*4.+PI*.667*j,1.5)
	for j in 38:
		var d:=Vector2.from_angle(j*2.399)
		var r:=fposmod(j*81.+a*656.,830.)
		if r<133.:continue
		rule(p+d*r,p+d*(r+97.),Color(GOLD,k*.25),1.3)

func sound_lines(t:float):
	if game.reduced or (game.number==4 and t>=57.93 and t<61.85) or t>game.end_at+.25:return
	var a:int=game.act
	var beat:=exp(-fposmod(game.details.bpm/60.*t,1.)*5.)
	var accent:float=game.bass
	var shade:Color=game.table.shade
	# A live spectrum under the combo and judgement, sampled from the mastered track.
	for i in 20:
		var band:float=game.band(i)
		var width:=2.+band
		for mirror in [-1.,1.]:
			var p:=Vector2(800.+mirror*(530.+game.margin*.51+i*9.),559.)
			var h:float=1.+band*24.
			rule(p,p-Vector2(0,h),Color(GOLD,.23+.72*band),width)
			rule(p,p+Vector2(0,h*.44),Color(shade,.14+.44*band),width)
	if game.number!=4:
		accompaniment(t,beat)
		return
	# Distinct foreground weather and resonance for each musical texture.
	if a==0:
		for j in 3:
			var ctr:=Vector2(1386,209)
			arc(ctr,120.+fposmod(t*21.+j*27.,81.),Color(GOLD,.25-.21*fposmod(t*.26+j*.333,1.)),1.)
	if a==1 or a==5:
		for side in [-1.,1.]:
			for j in 2:
				var edge:=Vector2(800.+side*864.,437.)
				var s:=(-.69 if side<0. else PI-.69)
				for i in 20:
					var angle:=s+i*.069
					var d:=Vector2.from_angle(angle)
					var r:=124.+j*157.+9.*sin(t*2.+angle)
					var freq:float=game.band(i)
					rule(edge+d*r,edge+d*(r+3.+freq*22.),Color(GOLD,.17+freq*.29),1.85)
	elif a in [2,6] and accent>.28:
		var side:=1. if floori(t)%2==0 else -1.
		var strength:=beat*accent
		var pp:=Vector2(800.+side*578.,0.)
		var branch:=PackedVector2Array([pp])
		for j in 19:
			branch.append(pp+Vector2(side*(sin(77.*j+floori(t*2.))*46.+j*5.),j*22.))
		draw_polyline(branch,Color(AIR,.2*strength),6.,true)
		draw_polyline(branch,Color(LITE,.75*strength),1.3,true)
	elif a in [4,7] and (t<59.92 or t>61.8):
		for j in 17:
			var th:=j*2.4+sin(t*.68)*.5
			var dir:=Vector2.from_angle(th)
			var l:=fposmod(t*(131.+116.*accent)+j*73.,410.)
			var p:=CENTER+dir*(428.+l)
			rule(p,p+dir*(17.+beat*52.),Color(GOLD,(.21+.32*accent)*sin(l*PI/410.)),1.35)
	if game.kernel.next()>0 and game.table.age<.54:
		var i:int=game.kernel.next()-1
		var p:Vector3=game.table.location(i,.025)
		var life:=1.-float(game.table.age)/.54
		var n=game.notes[i]
		if n.kind=="hold" or n.kind=="chord" or n.cue!="":
			for v in [Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3.DOWN]:
				var q:=Vector3(p.x,p.y,.03)
				var limit:=9.-q.dot(v)
				if limit<.2:continue
				var len:=minf(limit,.3+21.*(1.-life))
				var a0:Vector2=game.table.project(q)
				var a1:Vector2=game.table.project(q+v*len)
				rule(a0,a1,Color(GOLD,life*.49),2.5)
				star(a1,9.*life,Color(LITE,life))

# Dust and wind lines live above the board. The camera flies through them.
func sky(t:float):
	var b=game.table
	if game.reduced:return
	var height:float=b.altitude
	var enter:float=b.flight
	var rush:float=b.speed
	if enter<.03 and rush<.14:return
	var sky_color:=AIR if game.act in [1,2,6] else GOLD
	var motion:=Vector2(b.wind.x,b.wind.y).limit_length(1.)
	if enter>.05:
		var world_to_eye:Transform3D=b.lens.global_transform.affine_inverse()
		for j in 190:
			var k:=j*13.457
			var p:=Vector3(fposmod(k*10.82+t*.41,21.)-10.5,fposmod(k*7.63+t*.24,21.)-10.5,.27+fposmod(k*12.11+.16*t,2.44))
			var z:float=-(world_to_eye*p).z
			if z<.63:continue
			var alpha:=enter*smoothstep(.63,1.8,z)*(1.-smoothstep(5.,13.,z))
			if alpha<.01:continue
			var xy:Vector2=b.project(p)
			if not Rect2(-20,-20,1640,940).has_point(xy):continue
			var r:=clampf(5./z,.73,7.)
			var axis:Vector2=(xy-CENTER)*.025-motion*12.
			var tint:=Color(sky_color,alpha*.71)
			if j%4==0:
				glow(xy,r*7.,Color(sky_color,alpha*.55))
				star(xy,r*2.,tint,t+j)
			else:rule(xy,xy-axis*(.35+rush)*r,tint,r)
	# Peripheral gusts accent the bank. Centre remains reserved for notes.
	var amount:float=(enter*.45+rush*.81)*(.8+game.bass*.42)
	if amount<.16:return
	var origin:=CENTER-motion*225.+Vector2(0.,-110.*enter)
	for j in 66:
		var theta:=j*2.399+cos(j*5.46)*.086
		var unit:=Vector2.from_angle(theta)*Vector2(1.75,1.)
		var phase:=fposmod(.7137*j+t*(1.4+fposmod(j*.318,1.)*1.86),1.)
		var v:=origin+unit*(205.+340.*phase)
		var fade:=amount*sin(PI*phase)*smoothstep(.49,1.,((v-CENTER)/Vector2(800.,450.)).length())
		if fade<.035:continue
		rule(v,v+unit*(15.+74.*phase)*amount,Color(sky_color,.54*fade),.85+1.2*phase)

# A local line of play, always projected through the current camera.
const GROUPS=[
	[28.6,30.84,[29,31,33,37]],
	[39.2,41.25,[47,49,51,53]],
	[48.9,51.6,[61,65,55,67,59,69]],
	[65.65,68.27,[85,87,47,49,57]],
	[82.75,84.55,[111,113,17,115]],
	[97.52,99.15,[98,2,138]]
]
func variations(t:float,count:int):
	if game.reduced:return
	if game.number!=4:
		var gap:float=game.peak-t
		if gap>0. and gap<1.6:
			var at:Vector2=game.table.point(game.hero)
			var fade:=1.-smoothstep(.96,1.6,gap)
			for j in 4:
				arc(at,59.+gap*(155.+j*22.),Color(GOLD,fade*.68),2.,j*PI*.5-t,.91)
			for j in game.kernel.captures(game.hero):
				var q:Vector2=game.table.point(j)
				arc(q,21.+sin(19.*t)*4.,Color(RED,fade),2.)
		return
	var b=game.table
	for strand in GROUPS:
		if t<strand[0] or t>strand[1]:continue
		var strength:=smoothstep(strand[0],strand[0]+.28,t)*(1.-smoothstep(strand[1]-.55,strand[1],t))
		var points:Array=strand[2]
		var shade:=Color("ffc46d") if points[0]%2 else JADE
		for j in range(1,points.size()):
			var l:int=points[j-1]-1
			var r:int=points[j]-1
			if l>=count or r>=count or b.gone[l]<=t or b.gone[r]<=t:continue
			var a:Vector2=b.project(b.location(l,.40))
			var d:Vector2=b.project(b.location(r,.40))
			if a.distance_to(d)>475.:continue
			var progress:=smoothstep(.0,.22,t-float(game.notes[r].time))
			var e:=a.lerp(d,progress)
			var tip:=a.lerp(e,fposmod(t*1.5,1.))
			rule(a,e,Color(shade,.21*strength),10.)
			rule(a,e,Color(shade,.87*strength),2.)
			glow(tip,22.,Color(shade,.8*strength))
			star(tip,6.*strength,LITE,t*2.)
			arc(a,8.+strength*3.,Color(shade,.65*strength),1.7)
	# White 78 is the only stone removed by Black 91.
	if t>70.3 and t<72.16:
		var p:Vector2=b.point(77)
		var a:=t-71.
		var f:=smoothstep(-.7,-.14,a)*(1.-smoothstep(.26,1.16,a))
		if a>=0.:
			glow(p,99.,Color(GOLD,f*.37))
			draw_circle(p,46.,Color(BLACK,f*.83),true,-1.,true)
			label("78",p.x,p.y+19,57,NUM,Color(GOLD,f),-1,.53)
		arc(p,52.+f*5.,Color(GOLD,f),3.,a*2.,5.52)
		for j in 4:
			var axis:=Vector2.from_angle(j*PI/2+a*.74)
			rule(p+axis*64.,p+axis*(72.+f*25.),Color(LITE,f),2.)
	# The kinetic trace continues after a capture is committed in the rules engine.
	if t>120.88 and t<123.9:eight_stones(t-122.)
	if t>125.05 and t<128.:
		var center:Vector2=b.point(179)
		var age:=t-126.
		var swell:=smoothstep(-.95,-.06,age)*(1.-smoothstep(.25,1.77,age))
		for j in 24:
			var phase:=fposmod(j*.693,1.)
			var d:=Vector2.from_angle(j*2.4+t*.041)
			var dist:float=76.+(1.-swell)*400.+maxf(age,0.)*(432.+258.*phase)+phase*43.
			var pos:=center+dist*d
			glow(pos,16.,Color(GOLD,swell*.48))
			rule(pos,pos+d*(11.+phase*67.),Color(GOLD,swell*.89),2.)
			star(pos,7.*swell,Color(LITE,swell),j+t*.09)

func eight_stones(a:float):
	var taken:PackedInt32Array=game.kernel.captures(175)
	var gate:=smoothstep(-1.12,-.48,a)*(1.-smoothstep(1.19,1.83,a))
	var chain:=PackedVector2Array()
	for j in taken.size():
		var index:=taken[j]
		var pos:Vector3=game.table.location(index,.32)
		var src:Vector2=game.table.project(pos)
		chain.append(src)
		var u:=a-.0625*(j+1)
		var v:=clampf(u/.94,0.,1.)
		var alpha:=gate*(1.-smoothstep(.43,1.,v))
		var c:=Color("ffc144") if j%2 else Color("ff8156")
		if u<0.:
			var size:float=clampf(15.6*game.table.scale_now,23.,53.)
			arc(src,size,Color(BLACK,gate*.62),7.)
			arc(src,size,Color(c,gate*.98),3.5,tan(.1*j)+a*4.,5.66)
			glow(src,size*.81,Color(c,gate*.54))
			continue
		if alpha<.004:continue
		var rays:=PackedVector2Array()
		var dx:=float(j)-3.5
		for h in 25:
			var s:=maxf(0.,v-.43*(1.-h/24.))
			var rising:=s*(1.47-.47*s)
			var twist:=sin(s*TAU*1.1+j)*s*55.
			rays.append(src+Vector2(dx*122.*s+twist,-rising*(610.+53.*(j%3))))
		var q:=rays[-1]
		if v>.003:
			draw_polyline(rays,Color(c,.25*alpha),14.,true)
			draw_polyline(rays,Color(GOLD,.87*alpha),4.,true)
			draw_polyline(rays,Color(LITE,alpha),1.5,true)
		glow(q,56.,Color(c,.82*alpha))
		star(q,22.*alpha,Color(LITE,alpha),v*2.+j*.5)
		glow(src,57.,Color(c,.7*alpha))
		for h in 5:
			var fly:=Vector2.from_angle(2.4*h+j)*sqrt(v)*(47.+h*12.)
			rhombus(q+fly,4.*alpha,Color(c,alpha),2.4)
	if a<0.:
		draw_polyline(chain,Color(GOLD,.54*gate),2.5,true)
	for j in 8:
		var filled:=a>.0625*(j+1)
		var point:=Vector2(684.+j*33.,84.)
		var intensity:=exp(-absf(a-.0625*(j+1))*12.)
		glow(point,19.+intensity*22.,Color(BLACK,gate))
		if filled:glow(point,29.,Color(GOLD,.62*gate))
		rhombus(point,7.+intensity*7.,Color(GOLD if filled else PALE,gate))
		if not filled:rhombus(point,4.5,Color(BLACK,gate))

# Every signature starts at a recorded intersection, in the current projection.
func signature(n:int,p:Vector2,a:float,c:Color):
	var major:bool=n==game.hero+1
	var life:=1.-smoothstep(.09,1.68 if major else .79,a)
	if life<.01:return
	var radius:float=43.+(1.-exp(-a*3.7))*(360. if major else 138.)
	var color:=Color([GOLD,AIR,Color("ffc3de"),GOLD,Color("ff6d26")][game.number-1],life)
	match game.number:
		1:
			# A curving brass staff. The horn bell draws arcs across five lines.
			for side in [-1.,1.]:
				for line in range(-2,3):
					var last:=p
					for j in range(1,20):
						var d:=j*.0526
						var now:=p+Vector2(side*d*radius*1.63,(24.+line*11.)*sin(d*5.7+a*7.)*d+side*line*d*22.)
						rule(last,now,Color(color,life*(1.-d)*.81),2.)
						if j%4==0 and line==0:
							var stem:=now+Vector2(4,-27)
							draw_circle(now,6.,color)
							rule(now+Vector2(4,0),stem,color,2.)
						last=now
		2:
			for j in 5:
				var angle:=a*2.+j*PI/5.
				var axis:=Vector2.from_angle(angle)
				var prev:=p+axis*radius
				for l in range(1,49):
					var phase:=l*TAU/48.
					var pos:=p+axis*(radius*cos(phase))+axis.orthogonal()*(radius*.29*sin(phase))
					rule(prev,pos,Color(color,life*.68),1.7)
					prev=pos
				var dot:=p+axis*(radius*cos(a*7.+j))+axis.orthogonal()*(radius*.29*sin(a*7.+j))
				glow(dot,32.,color)
				star(dot,11.,color,angle)
		3:
			var spin:=1. if n%2 else -1.
			for j in 12:
				var branch:=Vector2.from_angle(j*PI/6.+spin*a*1.4)
				var v:=branch.orthogonal()*radius*.19
				var outer:=p+radius*branch
				var mid:=p+radius*.51*branch
				draw_colored_polygon(PackedVector2Array([p,mid+v,outer,mid-v]),Color(c,.1*life))
				draw_polyline(PackedVector2Array([p,mid+v,outer,mid-v,p]),Color(color,life*.7),1.7,true)
				star(outer,8.*life,color,spin*a*2.)
			arc(p,radius*.73,Color(GOLD,.65*life),2.)
		5:
			for j in 32:
				var v:=Vector2.from_angle(j*2.39)
				var spike:=p+v*radius*(.69+.38*sin(3.2*j))
				var kink:=p.lerp(spike,.47)+v.orthogonal()*25.
				draw_polyline(PackedVector2Array([p+v*26.,kink,kink-v.orthogonal()*25.,spike]),Color(RED,life*.81),3.4,true)
				rule(kink,spike,Color(GOLD,life*.86),1.6)
			for index in game.kernel.captures(n-1):
				var q:Vector2=game.table.point(index)
				for j in 14:
					var v:=Vector2(sin(j*3.71)*140.*a,390.*a*a-(410.+j*24.)*a)
					rule(q+v,q+v+Vector2(0,22.*life),Color(GOLD,life*.8),3.)
	arc(p,radius,Color(color,life*.45),1.6)
	if major and a<1.4 and game.reduced:
		var x:float=game.margin*.65
		var alpha:=smoothstep(0.,.17,a)*(1.-smoothstep(.86,1.4,a))
		var hero=game.notes[game.hero]
		brush(Vector2(140.-x,207.),360.,79.,Color(BLACK,.95*alpha))
		label("%s   /   %s"%[hero.gtp,hero.cue],320.-x,223,43,BRUSH,Color(LITE,alpha),-1)
		arc(p,radius*1.25,Color(GOLD,alpha*.44),4.)

func accompaniment(t:float,beat:float):
	var k:int=game.number
	var phase:float=t*game.details.bpm/60.
	var pad:float=game.margin
	for side in [-1.,1.]:
		var anchor:=Vector2(800.+side*(778.+pad),454.)
		match k:
			1:
				for j in 6:
					var a:=t*.37+j*PI/3.
					var pos:=anchor+Vector2(-side*(151.+114.*cos(a)),sin(a*1.8)*312.)
					var v:float=game.band(j+5)
					arc(pos,13.+v*11.,Color(GOLD,.18+beat*.16),1.3)
					glow(pos,47.+19.*v,Color(GOLD,.31*v))
			2:
				for j in 18:
					var f:=fposmod(j*.733+phase*.3,1.)
					var p:=anchor+Vector2(-side*440.*f*f,(j%9-4)*99.)
					rule(p,p+Vector2(-side*game.band(j)*121.,0.),Color(AIR,.43*(1.-f)),1.+beat)
			3:
				for j in 7:
					var pivot:=anchor+Vector2(-side*(18.+j*52.),0.)
					var len:float=111.+28.*cos(j*1.93)+game.band(j)*94.
					for signum in [-1.,1.]:
						var point:=pivot+Vector2(0,signum*(436.-len))
						rule(pivot+Vector2(0,signum*436.),point,Color(GOLD,.22),1.2)
						rhombus(point,3.5+beat*2.,Color(LITE,.62),2.1)
			5:
				for j in 43:
					var f:=fposmod(j*.629+t*(.33+.08*sin(j)),1.)
					var p:=anchor+Vector2(-side*(j%11*32.+82.*sin(j*2.3+f)),406.-f*865.)
					rule(p,p+Vector2(-side*5.,-9.-beat*18.),Color(RED if j%2 else GOLD,.66*sin(f*PI)),1.3+j%4*.52)
