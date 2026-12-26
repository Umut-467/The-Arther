"""Procedural pixel tiles for the training district, cartography and Bob's shop."""
from PIL import Image, ImageDraw
import random,math
D='171326'
def init(w,h,b):
 global img,d
 img=Image.new('RGBA',(w,h),'#'+b);d=ImageDraw.Draw(img)
def r(x,y,w,h,c):d.rectangle((x,y,x+w-1,y+h-1),'#'+c)
def e(x,y,a,b,c,border=None):d.ellipse((x-a,y-b,x+a,y+b),'#'+c,'#'+border if border else None)
def l(z,c,w=1):d.line(z,'#'+c,w)
def p(z,c,b=None):d.polygon(z,'#'+c,'#'+b if b else None)
def save(name):
 from pathlib import Path
 path=Path("art")/(name+".png")
 if not path.exists():img.save(path)
random.seed(25)
ri=random.randint
pick=random.choice
def wood(x,y,w,h):
 r(x,y,w,h,'311b2c');r(x+1,y+1,w-2,h-3,'80402e');r(x+2,y+2,w-4,h-6,'bd6434');r(x+2,y+1,w-4,2,'ffba65')
 for j in range(w//9):
  r(x+ri(1,max(1,w-15)),y+ri(3,h-5),ri(3,13),1,pick(['e59048','9e4a32','a94a30']))
 for a in [x+4,x+w-6]:r(a,y+h//2,2,2,'65362d')
def pine(x,y,u=1):
 r(x-u,y-7*u,2*u,7*u,'664335')
 for i in range(3):
  a=7-i
  v=y-(4+6*i)*u
  p([(x-a*u,v),(x,v-11*u),(x+a*u,v),(x,v+2*u)],'14534d','14384a')
  p([(x-(a-1)*u,v-u),(x,v-10*u),(x+(a-2)*u,v-u),(x,v-3*u)],'248356' if i<2 else '49a755')
def rock(x,y,c='757092'):
 p([(x-7,y),(x-4,y-6),(x,y-9),(x+6,y-6),(x+8,y),(x,y+1)],c,'352749')
 p([(x-5,y-2),(x-1,y-7),(x+4,y-6),(x,y-4)],'baa5a3')
def shrub(x,y,u=1):
 for j in range(16):
  a=x+ri(-18,18)*u;b=y-ri(1,8)*u
  e(a,b,6*u,4*u,'1d5d4b','193648')
  e(a,b-2,5*u,3*u,pick(['4f934e','68aa48','377c4a']))
  r(a-2,b-4,3,1,'b0cf55')
init(1120,232,'318abc')
for y in range(0,232,8):
 r(0,y,1120,3,'338fc2')
 for j in range(26):r(ri(0,1119),y+ri(0,7),ri(2,14),1,pick(['55b4ce','236d9e','57a9c7']))
zones=['76b842','438965','a682bf','a95943','b8cee5','adbce7','6372a1']
anchors=[(92+i*153,105+42*(i%2)) for i in range(7)]
for i,(x,y) in enumerate(anchors):
 a=[]
 for j in range(40):
  k=j*math.tau/40
  v=ri(84,108)/100
  a.append((x+int(98*math.cos(k)*v),y+int(66*math.sin(k)*v)))
 for dx,dy,c in [(2,14,'266798'),(0,9,'ffd486'),(0,7,'50334a'),(0,5,'8f5139'),(0,2,'e3994b'),(0,0,zones[i])]:
  p([(u+dx,v+dy) for u,v in a],c)
 for j in range(55):
  q=x+ri(-72,72);s=y+ri(-36,38)
  r(q,s,ri(1,5),1,pick(['ffffff66','69425544']))
 for j in range(7):
  q=x+ri(-64,64);s=y+pick([36,-30])+ri(-9,7)
  if i in [0,1,4]:pine(q,s)
  else:rock(q,s,['595578','8762a8','804a62','584050','777fa5','7774a7','434469'][i])
 if i==0:
  for j in range(4):shrub(x+ri(-55,55),y+ri(-20,27))
  l([(x+5,y-54),(x+18,y-34),(x+12,y-14),(x+39,y+12),(x+41,y+62)],'a2eef0',10)
  l([(x+5,y-54),(x+18,y-34),(x+12,y-14),(x+39,y+12),(x+41,y+62)],'3dbbf1',7)
 if i==1:
  for z in range(2):
   l([(x-51+z*8,y-44),(x-51+z*8,y-8),(x-45+z*8,y+13)],'273c49',8)
   l([(x-51+z*8,y-44),(x-51+z*8,y-8),(x-45+z*8,y+13)],'73968e',5)
 if i==3:
  l([(x,y-36),(x+11,y-12),(x+7,y+18),(x+30,y+41)],'ec5832',10)
  l([(x,y-36),(x+11,y-12),(x+7,y+18),(x+30,y+41)],'ffd865',4)
 if i in [5,6]:
  for j in range(8):
   q=x+ri(-80,80);s=y+ri(25,49)
   e(q,s,16,4,'dbe6ff');e(q-4,s-4,9,5,'fff8e8')
for i in range(6):
 x,y=anchors[i];a,b=anchors[i+1]
 points=[(x,y),(x+36,y),(x+61,y+(b-y)//2),(a-42,b),(a,b)]
 for w,c in [(14,'523845'),(11,'b57249'),(7,'f1b363')]:l(points,c,w)
 for j in range(10):
  q=x+51+j*6;s=(b+y)//2+((b-y)//6)*(j-4)
  r(q,s-9,5,18,'633843');r(q+1,s-8,3,16,'d48443')
save('route')
init(192,104,'241930')
for j in range(10):
 for k in range(-1,8):
  x=k*28+(j%2)*14;y=j*11+9
  r(x,y,26,10,pick(['52405b','64445a','433850','51374d','594158']))
  r(x+1,y,24,1,'965a66');r(x+1,y+9,24,1,'362744')
  for z in range(4):r(x+ri(1,19),y+ri(1,7),ri(1,5),1,pick(['835065','402d4c','60465f']))
for x in [8,157]:
 r(x,0,22,104,'1a1830');r(x+2,0,16,104,'32334f');r(x+4,0,2,104,'4e5271')
 for y in [13,63]:
  r(x-1,y,23,11,'22192e');r(x,y+1,21,7,'59465a')
  for k in [3,14]:e(x+k,y+4,2,2,'a0867a',D)
r(0,0,192,10,'141c34');r(0,0,192,2,'fff7bc');r(0,2,192,2,'67f5d9');r(0,4,192,3,'248c91')
for j in range(0,192,24):
 r(j,2,2,6,'35253e');r(j+4,8,12,1,'666078')
for x in [34,109]:
 r(x,14,31,6,D);r(x+3,15,25,2,'ffbc53')
save('terrace')
init(640,360,'7399be')
for x in range(0,640,28):
 r(x,0,3,340,'6280aa');r(x+3,0,1,330,'9ec1d8')
 for y in range(0,350,45):r(x+9,y,1,22,'7091bb')
for y in [0,17,34,298,319,340]:wood(-1,y,643,21)
r(0,53,640,4,'40233c')
# left wall shelf and tea tins
wood(9,126,211,12)
for x in [20,189]:wood(x,136,14,12)
for x,y,c in [(21,95,'d85333'),(43,102,'4c87ac'),(69,98,'499568')]:
 r(x,y,18,126-y,D);r(x+2,y+1,14,124-y,c);r(x-1,y,20,4,'6d3a31');r(x+4,y+9,10,8,'ffdf8e')
for x,y in [(153,115),(172,117)]:
 e(x,y,10,9,'778641',D);l([(x,y-6),(x+1,y-13),(x+7,y-18)],'2e4b38',3)
r(138,119,50,7,'79402d')
# pegboard shelves
for j in range(2):
 for i in range(4):
  x=229+i*98;y=65+j*112
  r(x,y,97,106,'281d33');r(x+3,y+5,91,97,'48314a')
  for u in range(10):
   r(x+u*9+3,y+5,2,98,'382941')
  r(x+5,y+57,87,5,'6c3840');r(x+5,y+57,87,1,'eda16a')
for j in range(5):wood(221+98*j,61,13,230)
for y in [57,166,279]:wood(219,y,410,12)
# armchair and counter
e(98,249,82,69,'51283f',D);e(98,244,79,64,'863541','b55849')
wood(0,259,222,42)
wood(0,251,228,16)
for j in range(26):
 x=ri(2,209); y=ri(268,290)
 r(x,y,ri(1,9),1,'e58a4b')
save('interior')
# Bob's two keyed poses. Forearm rests on the counter.
init(320,114,'00000000')
for i in range(2):
 x=80+160*i;y=41+i*5
 e(x,96,49,40,'56302e',D);e(x,93,45,36,'8b4831')
 p([(x-25,64),(x+21,62),(x+9,114),(x-15,114)],'fde3b6',D)
 p([(x-19,70),(x-8,86),(x+12,86),(x+20,71),(x+26,114),(x-28,114)],'2e676a',D)
 for k in [-16,14]:e(x+k,91,3,3,'ffbd48',D)
 e(x+6,y,33,33,'e88b53',D);e(x+8,y,30,30,'ffc77d')
 for k in [-23,37]:e(x+k,y+5,7,8,'ffb36d',D)
 for k in [-7,18]:
  if i:r(x+k-6,y,14,3,'352337');r(x+k-3,y+3,8,2,'7e4736')
  else:
   e(x+k,y,9,10,'fffae0',D);e(x+k+1,y,4,6,D);r(x+k+1,y-4,2,2,'ffffff')
  l([(x+k-7,y-11),(x+k-1,y-14),(x+k+5,y-13)],'623730',4)
 e(x+6,y+13,12,9,'da7247',D)
 e(x+7,y+11,10,7,'ffa867')
 e(x+7,y+20,9,6,'6b3125',D)
 for k in [-1,1]:
  p([(x+5,y+13),(x+6+k*13,y+10),(x+6+k*18,y+14),(x+6+k*29,y+11),(x+6+k*24,y+20),(x+6+k*11,y+23),(x+5,y+19)],'673a2c',D)
  l([(x+7,y+15),(x+6+k*12,y+13),(x+6+k*19,y+16)],'bd7750',2)
 e(x+4,y-24,32,14,'143e4c',D);e(x+4,y-25,30,11,'307b77')
 r(x-25,y-24,62,7,'154452');r(x-25,y-23,60,2,'73c493')
 e(x+11,y-27,6,6,'fcbb47',D)
 l([(x-38,106),(x-50,103),(x-35,y+20)],D,25)
 l([(x-38,106),(x-50,103),(x-35,y+20)],'cf6c40',21)
 l([(x-48,102),(x-34,y+18)],'ffb560',14)
 e(x-28,y+11,14,16,'f8ad66',D)
 for k in range(3):l([(x-37+k*4,y+8),(x-36+k*4,y-1)],'fbc37c',3)
 e(x+47,109,22,12,'f8b669',D)
 for k in [40,46,52]:r(x+k,105,1,8,'a94735')
save('bob')

