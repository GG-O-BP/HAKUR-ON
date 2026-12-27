# SPDX-License-Identifier: MPL-2.0
extends "res://game/effects.gd"
## The first wave sits on the goban. A second wave breaks the picture plane.
## All projected pieces share the pivot and lens of the stones.

func tri(a:Vector2,b:Vector2,c:Vector2,col:Color):
	if absf((b-a).cross(c-a))>.7:draw_colored_polygon(PackedVector2Array([a,b,c]),col)

func crane(p:Vector2,scale:float,angle:float,flap:float,alpha:float):
	var feather:=Color("fff7d8",alpha)
	var mist:=Color("b1cac7",alpha)
	var shadow:=Color("14212e",alpha)
	var vermilion:=Color("f03018",alpha)
	var x:=Vector2.from_angle(angle)*scale
	var y:=x.orthogonal()
	var chest:=p+.18*x
	var tail:=p-.72*x
	var crown:=p+x*1.07+y*.17
	var bill:=crown+x*.37-y*.10
	var throat:=p+x*.67+y*.06
	tri(tail,chest+y*.175,chest-y*.12,feather)
	tri(tail,p-.10*x,p-y*.13,mist)
	for foot in [-1.,1.]:
		var leg:Vector2=tail+foot*y*.045
		rule(p-.22*x,leg-.41*x,shadow,maxf(1.,scale*.018))
		rule(leg-.40*x,leg-.56*x+y*.04,shadow,maxf(1.,scale*.012))
	tri(chest-y*.074,throat+y*.045,p+.12*y,feather)
	rule(chest,throat,feather,maxf(1.,.119*scale))
	rule(throat,crown,shadow,maxf(1.,.097*scale))
	rule(throat-y*.032,crown-y*.021,feather,maxf(1.,.043*scale))
	draw_circle(crown,.079*scale,feather,true,-1.,true)
	tri(p+x*.59+y*.04,throat-y*.07,crown,shadow)
	tri(crown,crown-x*.15-y*.04,bill,shadow)
	draw_circle(crown+.05*y,.055*scale,vermilion,true,-1.,true)
	draw_circle(crown+.04*x,.018*scale,shadow,true,-1.,true)
	for s in [-1.,1.]:
		var wing:Vector2=p+y*s*(.55+.19*flap)+x*.22
		var tip:Vector2=wing+y*s*(.78+.27*flap)-x*(.47+.18*flap*s)
		var elbow:Vector2=wing-x*.54
		var root:=tail+x*.22
		tri(chest,wing,root,feather)
		tri(root,wing,elbow,mist)
		tri(wing,tip,elbow,feather)
		for z in range(10):
			var f:=z/10.
			var q:=tip.lerp(elbow,f)
			var barb:Vector2=q-x*(.37-.14*f)+y*s*(.16-.33*f)
			var next:=tip.lerp(elbow,f+.146)
			tri(wing,q,barb,shadow if z<6 else mist)
			tri(wing,barb,next,shadow if z<5 else feather)
			tri(wing,q.lerp(barb,.32),next,feather)
		rule(chest,wing,feather,1.2)
		rule(wing,tip,feather,1.2)

func fragments(t:float):
	if game.reduced:return
	var a:float=t-game.peak
	if a<0. or a>2.08:return
	var success:=false
	for hit in game.recent:
		if hit.index==game.hero and hit.grade!=3:success=true
	if not success:return
	var p:Vector2=game.table.point(game.hero)
	var k:int=game.number
	var span:=1.95 if k==4 else 1.45
	var life:=1.-smoothstep(span*.49,span,a)
	if life<=.008:return
	var screen:=Rect2(-game.margin-210.,-210.,2020.+game.margin*2.,1320.)
	var heat:=Color(["ffca61","43f5ff","ff9dbe","f8d786","ff6b32"][k-1],life)
	var world:Vector3=game.table.location(game.hero,.23)
	var fade:=smoothstep(.0,.11,a)
	var count:=17 if k==4 else 48 if k==3 else 64
	for j in count:
		var rand1:=.5+.5*sin(j*179.67+38.)
		var rand2:=.5+.5*cos(j*27.17-5.)
		var u:=a-.16*rand2
		if u<=0.:continue
		var theta:=2.39996*j+.27*u
		var ray:=Vector2.from_angle(theta)
		var vel:=4.6+rand1*17.1
		var height:float=(4.1+6.*rand2)*u-7.*u*u
		var delta:=ray*u*vel
		if k==5:
			# Each of the five captured locations launches its own basalt chips.
			world=game.table.location(game.kernel.captures(game.hero)[j%5],.21)
			height=(5.+rand2*11.)*u-10.*u*u
			delta*=.55
		var pos:Vector2=game.table.project(world+Vector3(delta.x,delta.y,height))
		var z:=float(game.table.step_size)
		var amount:=life*fade*(.59+.41*rand1)
		var size:=clampf(z*(.069+.13*rand1),3.,34.)*(.64+u)
		if k==4:
			var s:=1. if j%2 else -1.
			ray=Vector2.from_angle(-PI*.5+s*(.29+.99*rand1))
			pos=p+ray*(235.+rand2*569.)*u+Vector2(0.,-71.*sin(u*2.))
			size=(17.+rand2*55.)*(.36+u)
			if j==0:
				pos=p+Vector2(-74.+u*466.,-49.-u*191.+104.*sin(u*3.6))
				size=29.+u*137.
				ray=Vector2(1.,-.44)
			if screen.has_point(pos):
				crane(pos,size,ray.angle(),sin(u*7.8+j),amount)
			continue
		if not screen.has_point(pos):continue
		var dir:=Vector2.from_angle(theta+u*(2.+6.*rand2))
		var x:=dir*size
		var y:=x.orthogonal()
		if k==1:
			# A scattering of ivory keys and syncopated ink notes.
			if j%3==0:
				var stem:=pos+y*2.37
				draw_circle(pos,size*.57,Color(LITE,amount))
				rule(pos+x*.39,stem+x*.39,Color(GOLD,amount),maxf(1.,size*.18))
				rule(stem+x*.39,stem+x*1.42-y*.36,Color(GOLD,amount),maxf(1.,size*.3))
			else:
				tri(pos-x-y*.28,pos+x-y*.28,pos+x+y*.28,Color(LITE,amount))
				tri(pos-x-y*.28,pos-x+y*.28,pos+x+y*.28,Color(GOLD,amount))
				rule(pos-x-y*.28,pos-x+y*.28,Color("661f00",amount),1.8)
		elif k==2:
			var tail:=pos-ray*minf(214.,size*10.8)
			tri(tail,pos-ray.orthogonal()*size*.20,pos+ray.orthogonal()*size*.20,Color("40cee8",amount))
			rule(tail,pos,Color(LITE,amount),maxf(1.2,size*.087))
			star(pos,size*.81,Color(LITE,amount),theta)
		elif k==3:
			var side:=y*maxf(.12,absf(cos(u*8.+j*.71)))
			var tip:=pos+x
			tri(tip,pos-x*.37-side*.76,pos-x*1.26,Color("a41444",amount))
			tri(tip,pos-x*.47+side*.64,pos-x*1.26,Color("ff799a",amount))
			tri(pos-x*.47+side*.64,tip,pos+x*.63+side*.53,Color("ffdccd",amount))
		elif k==5:
			var tip:=pos+x*1.36
			tri(tip,pos-x-y*.45,pos-x*.77+y*.74,Color("21121f",amount))
			tri(tip,pos+x*.27-y*.57,pos-x-y*.45,Color("eb4818",amount))
			tri(tip,pos-x*.77+y*.74,pos+y*.15,Color("7b3233",amount))
			rule(tip,pos+x*.27-y*.57,Color("fff0bf",amount),2.3)
	# Curved streaks split around the action, with physical depth in the centre.
	for j in 22:
		var axis:=Vector2.from_angle(2.39996*j)
		var dist:=fposmod(j*81.+a*1197.,1160.)
		if dist<270.:continue
		var arc_pos:=p+axis*dist
		var ext:=axis*(42.+69.*sin(j*.55)) + axis.orthogonal()*(33. if k in [1,3] else 0.)
		rule(arc_pos,arc_pos+ext,Color(heat,life*.65),2.)
		star(arc_pos,life*(4.+4.*cos(j)),Color(LITE,life),j*.42)

func tableau(t:float):
	var a:float=t-game.peak
	var k:int=game.number
	var offset:float=game.margin*.52
	var left:=168.-offset
	var right:=1432.+offset
	var n=game.notes[game.hero]
	var fg:=Color(["ffcc74","59f6ff","ffb3cb","f5e1b2","ff9a49"][k-1])
	var reveal:=smoothstep(0.,.143,a)
	var fall:=1.-smoothstep(.73,.97,a)
	var u:=reveal*fall
	for bar in 2:
		var h:=46.*fall
		draw_rect(Rect2(-game.margin,(900.-h)*bar,1600.+2*game.margin,h),Color(BLACK,.92*fall))
	glow(Vector2(left,415),341.,Color(BLACK,u*.98),.82)
	glow(Vector2(right,449),287.,Color(BLACK,u*.97),.74)
	var title:String=["우변 침입","다섯 번째 선","패의 회랑","신의 한 수","다섯 점"][k-1]
	var chars:=title.replace(" ","")
	var yy:=454.-(chars.length()-1)*64.
	for j in chars.length():
		var progress:=smoothstep(j*.045,j*.045+.144,a)
		var y:=yy+j*128.+(1.-progress)*42.
		label(chars[j],left,y+34.,145,BRUSH,Color(LITE,fall*progress),-1,.64)
	rule(Vector2(left+72.,yy-71.),Vector2(left+72.,yy-71.+130.*u*chars.length()),Color(fg,u*.65),2.)
	label("백" if n.side=="W" else "흑",right,303,45,SERIF,Color(LITE,u),-1,.71)
	label(str(int(n.n)),right,489.+(1.-reveal)*43.,190,NUM,Color(fg,u),-1,.56)
	rule(Vector2(right-85.,533),Vector2(right+85.,533),Color(fg,u),2.)
	label(n.gtp,right,608,62,EN,Color(LITE,u),-1,.87)
	if not game.recent.is_empty() and game.recent[-1].index==game.hero:
		var grade:int=game.recent[-1].grade
		label(MARKS[grade],right,679,36,NUM,Color(GRADES[grade],u),-1,.78)
