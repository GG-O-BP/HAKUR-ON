# SPDX-License-Identifier: MPL-2.0
extends RefCounted
## The same arc-length samples drive ink, replay, and touch validation.
const STEPS=32
static func line(board,i:int)->PackedVector2Array:
	var n=board.notes[i]
	var end:Vector2=board.point(i)
	var raw:Vector2=board.tail(i)-end
	var signum:float=n.bend
	var length:=clampf(raw.length(),157.,238.)
	var axis:=raw.normalized()
	match n.route:
		"glissando":
			length=321.
			axis=Vector2(-.98,.20)
			signum=-1.
		"coil":
			length=176.
			axis=Vector2(.98,-.18)
			signum=1.
	var perp:=axis.orthogonal()*signum
	var samples:=PackedVector2Array()
	var distances:=PackedFloat32Array([0.])
	var sum:=0.
	var sx:=1.
	var sy:=1.
	for j in 49:
		var u:=j/48.
		var point:=axis*(1.-u)
		match n.route:
			"arc":point+=perp*.33*sin(PI*u)
			"dodge":point+=perp*.41*sin(PI*u)*(1.32-.8*u)
			"weave":point+=perp*.235*sin(TAU*u)
			"bridge":point+=perp*.41*pow(maxf(0.,sin(PI*u)),.62)
			"cut":point+=perp*.29*(sin(TAU*u)-.21*sin(TAU*u*2.))
			"hook":point=axis*(1.-1.12*u-.17*sin(PI*u)+.12*pow(u,5.))+perp*.53*sin(PI*u*u)
			"glissando":point+=perp*.285*sin(TAU*u)*(.67+.48*u)
			"coil":point=axis.rotated(-u*TAU*.94)*(1.-pow(u,1.7))
		point*=length
		# Fit the entire shape before drawing it. No hard-clamped corners.
		if absf(point.x)>.01:sx=minf(sx,(1274.-end.x if point.x>0. else end.x-326.)/absf(point.x))
		if absf(point.y)>.01:sy=minf(sy,(728.-end.y if point.y>0. else end.y-125.)/absf(point.y))
		samples.append(point)
	var scale:=Vector2(maxf(.48,sx),maxf(.48,sy))
	for j in samples.size():
		samples[j]=end+samples[j]*scale
		if j:
			sum+=samples[j].distance_to(samples[j-1])
			distances.append(sum)
	var result:=PackedVector2Array([samples[0]])
	var idx:=1
	for j in range(1,STEPS):
		var d:=sum*j/STEPS
		while idx<48 and distances[idx]<d:idx+=1
		result.append(samples[idx-1].lerp(samples[idx],clampf((d-distances[idx-1])/maxf(.001,distances[idx]-distances[idx-1]),0.,1.)))
	result.append(end)
	return result

static func sample(points:PackedVector2Array,u:float)->Vector2:
	var f:=clampf(u,0.,1.)*STEPS
	var i:=mini(STEPS-1,floori(f))
	return points[i].lerp(points[i+1],f-i)

static func closest(points:PackedVector2Array,p:Vector2,phase:float)->Vector2:
	var best:=INF
	var result:=Vector2.ZERO
	for j in STEPS:
		var v:=points[j+1]-points[j]
		var k:=clampf((p-points[j]).dot(v)/maxf(.001,v.length_squared()),0.,1.)
		var err:=p.distance_to(points[j]+v*k)
		var f:float=(j+k)/STEPS
		var merit:=err+absf(phase-f)*15.
		if merit<best:
			best=merit
			result=Vector2(f,err)
	return result

# Keep independent progress for a finger tracking the camera and one
# reproducing the shape seen at touch-down. Switching reference frames
# must not turn movement of the board itself into a successful bend.
static func trace(state:Dictionary,key:String,path:PackedVector2Array,p:Vector2,q:Vector2)->bool:
	var mark:Vector2=state.get(key,Vector2.ZERO)
	if q.y>35. or q.x-mark.x>.28:return false
	var axis:=path[0].direction_to(path[-1])
	var lateral:=absf(axis.cross(p-path[0]))
	mark.x=maxf(mark.x,q.x)
	if q.x>.09 and q.x<.90:mark.y=maxf(mark.y,lateral)
	state[key]=mark
	return q.x<.8 or mark.y>=13.

static func follow(state:Dictionary,live:PackedVector2Array,p:Vector2,phase:float,straight:bool)->Vector2:
	var a:=closest(live,p,phase)
	var b:=closest(state.path,p,phase)
	var w:=51. if straight else 35.
	if not straight:
		if not trace(state,"live",live,p,a):a.y=INF
		if not trace(state,"frozen",state.path,p,b):b.y=INF
	var q:=b if b.y+absf(phase-b.x)*18.<a.y+absf(phase-a.x)*18. else a
	if q.y>w:return Vector2(0.,1.)
	return Vector2(q.x,q.y/w*.51)
