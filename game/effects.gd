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
		var xx:=fposmod(n*690.4+(v*55. if not rain else -v*162.)+sin(n+v)*45.,1660.)-30.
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
			var r:=20.+(1.-exp(-a*6.))*amp*84.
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
		if hero and not bad:flourish(n.n,p,a,c)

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
	if t>=57.85 and t<60.:
		var q:Vector2=game.table.point(77)
		var u:=smoothstep(57.85,59.94,t)
		for j in 4:
			arc(q,34.+(1.-u)*(248.+35*j),Color(GOLD,.19+.07*j),1.2,j*PI*.5+t,.96)
		for j in 48:
			var d:=Vector2.from_angle(j*2.399+u*1.03)
			var r:=38.+fposmod(j*28.55-t*215.,455.)*(1.-u*.82)
			rule(q+d*r,q+d*(r+16.),Color(GOLD,.54*u),1.7)
	if t>=121.18 and t<122.:
		var shade:=smoothstep(121.18,121.96,t)
		for j in game.kernel.captures(175):
			var p:Vector2=game.table.point(j)
			arc(p,21.+sin(16.*t+j)*3.,Color(GOLD,.9*shade),2.)
			glow(p,29.,Color(RED,.57*shade))
	if t>=126.:
		var a:=smoothstep(126.,127.,t)
		var p:Vector2=game.table.point(179)
		for j in 3:
			arc(p,25.+a*(11.+j*9.),Color(GOLD,.8-a*.13),1.85,t+j*2.1,1.9)
	if t<3.45:
		var amount:=smoothstep(.0,.58,t)*(1.-smoothstep(2.31,3.44,t))
		draw_rect(Rect2(0,0,1600,900),Color(BLACK,.43*amount))
		brush(Vector2(497,451),565,157,Color(BLACK,.72*amount))
		label("이세돌   ×   알파고",800,365,31,SERIF,Color(GOLD,amount),-1)
		label("신의 한 수",800,505,144,BRUSH,Color(LITE,amount),-1)
		label("2 0 1 6   •   0 3   •   1 3      /      S E O U L",800,583,22,EN,Color(GOLD,amount),-1)

func wedge(a:float):
	var entry:=1.-exp(-a*8.)
	var k:float=entry*(1.-smoothstep(1.47,1.85,a))
	var p:Vector2=game.table.point(77)
	# A two-second camera break between W78 and B79.
	for j in 2:
		var bar:=47.*k
		draw_rect(Rect2(0,(900.-bar)*j,1600,bar),Color(BLACK,k))
	var x:=158.-65.*(1.-k)
	glow(Vector2(x,408.),331.,Color(BLACK,.84*k),.83)
	for i in 4:
		var strength:=smoothstep(i*.086,i*.086+.21,a)*(1.-smoothstep(1.56,1.85,a))
		var y:=256.+i*125.+(40. if i>1 else 0.)+23.*(1.-strength)
		label(["신","의","한","수"][i],x,y,150,BRUSH,Color(LITE,strength),-1,.22)
	if a>.3 and a<1.68:seal(Vector2(x+63,610),"妙",55)
	var right:=1432.+87.*(1.-k)
	glow(Vector2(right,442.),240.,Color(BLACK,.71*k))
	label("백",right,324,61,SERIF,Color(LITE,k),-1)
	label("78",right,516,209,NUM,Color(GOLD,k),-1,.35)
	rule(Vector2(right-87,558),Vector2(right+87,558),Color(GOLD,k),1.65)
	label("이세돌    /    L11",right,616,27,SERIF,Color(LITE,k),-1)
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
	if game.reduced or (t>=60. and t<61.85) or t>126.25:return
	var a:int=game.act
	var beat:=exp(-fposmod(2.*t,1.)*5.)
	var accent:float=game.bass
	var shade:Color=game.table.shade
	# A live spectrum under the combo and judgement, sampled from the mastered track.
	for i in 20:
		var band:float=game.band(i)
		var width:=2.+band
		for mirror in [-1.,1.]:
			var p:=Vector2(800.+mirror*(530.+i*9.),559.)
			var h:float=1.+band*24.
			rule(p,p-Vector2(0,h),Color(GOLD,.23+.72*band),width)
			rule(p,p+Vector2(0,h*.44),Color(shade,.14+.44*band),width)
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
