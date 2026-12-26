extends RefCounted
# All positions use the same floor origin as the other costumes. Pose sampling never
# advances the simulation. Each contact interval comes from the V16 motion table.
const R=preload("res://data/rules.gd")
const STEPS=[
	[-13,-5,13,-10,3,-16,-13,17,-22],
	[-7,-5,7,-15,1,-9,-17,14,-21],
	[5,-12,-5,-5,-2,6,-22,4,-16],
	[13,-10,-13,-5,3,15,-22,-8,-13],
	[4,-5,-6,-14,0,1,-18,9,-16]]
const GALLERY=[21,22,23,24,25,1,2,3,4,5,188,6,26,27,34,36,37,38,44,48,16,17,18,19,20,172,185,183]
const GUARD=[Vector2(0,-19),Vector2(0,-10),Vector2(2,-33),Vector2(-6,-20),Vector2(15,-22),Vector2(-10,-5),Vector2(10,-5)]
const FLOOR=[Vector2(-11,-9),Vector2(2,-7),Vector2(-23,-14),Vector2(-8,-5),Vector2(10,-6),Vector2(16,-5),Vector2(24,-5)]

static func blend(p,q,k):
	var result=[]
	for j in 7:result.append(p[j].lerp(q[j],clampf(k,0,1)))
	return result

static func sample(r,p):
	var m=r.mode
	var age=r.t
	var run=r.walk
	if r.title_pose:return p
	if m==0 and r.air==0 and run<0:
		if r.gun<0:
			var breath=sin(r.clock*.0052)
			p[0].y+=breath*.66
			p[2].y+=breath*.56
			p[3].y+=breath*.78
			p[4].x+=sin(r.clock*.0052)*.5
		return p
	if run>=0 and r.air==0:
		var s=STEPS[int(run/80)%5]
		var bob=s[4]*.63
		p=[Vector2(3,-19+bob),Vector2(0,-11+bob),Vector2(6,-33+bob),
			Vector2(s[5],s[6]),Vector2(s[7],s[8]),Vector2(s[0],s[1]),Vector2(s[2],s[3])]
	if r.air:
		if r.air==1:
			p=[Vector2(3,-20),Vector2(0,-10),Vector2(4,-34),Vector2(-14,-14),Vector2(15,-35),Vector2(-13,-6),Vector2(10,-16)]
		elif r.air==3:
			p=[Vector2(1,-21),Vector2(0,-11),Vector2(3,-35),Vector2(-14,-24),Vector2(16,-26),Vector2(-12,-12),Vector2(14,-10)]
		else:
			p=[Vector2(0,-21),Vector2(0,-11),Vector2(2,-35),Vector2(-16,-31),Vector2(18,-23),Vector2(-11,-14),Vector2(12,-4)]
	if m==0:
		if run>=0 and r.turn>0:
			p[0]+=Vector2(-6,3)*r.turn
			p[2]+=Vector2(-7,3)*r.turn
			p[5].x-=4*r.turn
		if r.gun in [0,1]:
			var k=clampf(1.-r.shot_age/210.,0.,1.)
			p[3]=Vector2(-4,-20).lerp(Vector2(24,-26),k)
		return p
	if m in [1,2,3,4,5,6]:
		var data=R.moves[str(m)]
		var target=GUARD.duplicate()
		var prep=GUARD.duplicate()
		prep[0]=Vector2(-4,-16)
		prep[2]=Vector2(-3,-30)
		prep[3]=Vector2(-12,-14)
		prep[4]=Vector2(11,-19)
		target[0]=Vector2(5,-19)
		target[1]=Vector2(2,-10)
		target[2]=Vector2(5,-34)
		target[5]=Vector2(-12,-5)
		match m:
			1:
				target[4]=Vector2(32,-23)
				target[3]=Vector2(-1,-19)
				prep[4].x=8
			2,6:
				target[3]=Vector2(36 if m==6 else 32,-23)
				target[4]=Vector2(4,-18)
				target[2].x=7
				if m==6:prep[3]=Vector2(-17,-19)
			3,5:
				prep[6]=Vector2(7,-15)
				target[0]=Vector2(-5,-18)
				target[2]=Vector2(-9,-33)
				target[3]=Vector2(-17,-12)
				target[4]=Vector2(-6,-14)
				target[5]=Vector2(-13,-12) if m==5 else Vector2(-6,-5)
				target[6]=Vector2(32,-25 if m==3 else -17)
			4:
				prep[3]=Vector2(1,-10)
				prep[2].y+=4
				target[0]=Vector2(4,-23)
				target[2]=Vector2(3,-38)
				target[3]=Vector2(21,-54)
				target[4]=Vector2(11,-21)
				target[5]=Vector2(-8,-9)
		var t0=float(data[2])
		var t1=t0+data[3]
		if age<t0:
			var u=age/t0
			if u<.65:return blend(GUARD,prep,u/.65)
			return blend(prep,target,pow((u-.65)/.35,2))
		if age<t1:
			var impact=sin((age-t0)/(t1-t0)*PI)
			target[2].x+=impact*1.2
			target[0].x+=impact*2.1
			target[1].x+=impact*1.35
			target[5].y-=impact*2
			if m==4:target[3].y-=impact*3
			return target
		var recovery=clampf((age-t1)/float(data[4]),0.,1.)
		return blend(target,GUARD,recovery*recovery*(3.-2.*recovery))
	match m:
		25:
			var landing=[Vector2(3,-14),Vector2(0,-8),Vector2(6,-28),Vector2(-12,-8),Vector2(15,-13),Vector2(-12,-5),Vector2(12,-5)]
			return blend(landing,GUARD,age/100.)
		26:
			var hit=[Vector2(-5,-20),Vector2(0,-10),Vector2(-8,-34),Vector2(-15,-13),Vector2(13,-17),Vector2(-12,-5),Vector2(10,-5)]
			return blend(hit,GUARD,maxf(0,age-65)/115.)
		27,185,183:
			var fall=1.
			if m==185:fall=clampf(age/340.,0.,1.)
			if m==27:fall=clampf(minf(age/120.,(380.-age)/130.),0.,1.)
			if m==183:fall=clampf(1.-age/450.,0.,1.)
			var body=blend(GUARD,FLOOR,fall)
			body[6].y-=sin(fall*PI)*13
			body[2].y-=sin(fall*PI)*4
			return body
		34,36,37,38:
			var hold=[Vector2(3,-19),Vector2(1,-10),Vector2(1,-33),Vector2(24,-23),Vector2(24,-20),Vector2(-12,-5),Vector2(9,-5)]
			if m==34:return blend(GUARD,hold,age/140.)
			if m==37:
				hold[2].x-=6*age/120.
				hold[0].x-=4*age/120.
			if m==38:
				hold[3]=Vector2(32,-29)
				hold[4]=Vector2(27,-23)
				hold[2].x+=4
				return blend(hold,GUARD,age/160.)
			return hold
		44:
			var act=GUARD.duplicate()
			var beat=sin(age*.018)
			if age<740:
				act[3]=Vector2(4,-16)
				act[4]=Vector2(12,-14+beat*3)
				act[2].y+=2
			else:
				act[3]=Vector2(-13,-34+beat*2)
				act[4]=Vector2(13,-18)
				act[2].x+=3
			return blend(GUARD,act,minf(age/160.,(1600-age)/200.))
		48:
			var cheers=GUARD.duplicate()
			cheers[3]=Vector2(-16,-50+sin(age*.015)*3)
			cheers[4]=Vector2(16,-24)
			cheers[2].y-=2
			return blend(GUARD,cheers,minf(age/170.,(900-age)/180.))
		172:
			p[3]=Vector2(13+sin(age*.028)*6,-24)
		188:
			var f=clampf(age/1200.,0.,1.)
			p[3]=Vector2(-12-f*4,-17+sin(age*.03))
			p[4]=Vector2(12,-18)
			p[2]=Vector2(-2,-31+f*2)
			p[5].x=-13
	return p

static func streak(r):
	var m=r.mode
	if m not in [1,2,3,4,5,6] or r.phase!=1:return
	var v=R.moves[str(m)]
	var f=clampf((r.t-v[2])/float(v[3]),0.,1.)
	var ink="ffe398" if m!=6 else "78ffff"
	var base="ff9e30" if m!=6 else "1d95e9"
	if m in [3,4,5]:
		var up=m==4
		var origin=Vector2(1,-26) if up else Vector2(-2,-15)
		var start=1.35-f*.6 if up else .63-f*.1
		var end=-1.05 if up else (-.27 if m==3 else -.07)
		for i in 15:
			var fraction=i/15.
			var ang=lerpf(start,end,fraction)
			var point=origin+Vector2.from_angle(ang)*31
			var next=origin+Vector2.from_angle(lerpf(start,end,(i+1)/15.))*31
			r.band(point,next,.7+fraction*3,base)
			r.band(point-Vector2.ONE,next-Vector2.ONE,.45+fraction*1.8,ink)
	else:
		for i in 3:
			var y=-26+i*3
			r.band(Vector2(6+f*12,y),Vector2(34-i*3,y),2.8,base)
			r.band(Vector2(6+f*12,y),Vector2(33-i*3,y),1.25,ink)
