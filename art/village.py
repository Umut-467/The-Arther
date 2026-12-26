"""Pixel-art sources for the common village training room. No campaign layout."""
from PIL import Image, ImageDraw
from pathlib import Path
import random,math
random.seed(790)
rand=random.randint
pick=random.choice
dark='261827'
def canvas(w,h,c='00000000'):
 global im,d
 im=Image.new('RGBA',(w,h),'#'+c)
 d=ImageDraw.Draw(im)
def save(n):
 path=Path('art/'+n+'.png')
 if not path.exists():im.save(path)
def box(x,y,w,h,c):
 if w>=1 and h>=1:d.rectangle((int(x),int(y),int(x+w-1),int(y+h-1)),'#'+c)
def poly(z,c,b=None):d.polygon(z,'#'+c,'#'+b if b else None)
def line(z,c,w=1):d.line(z,'#'+c,w)
def oval(x,y,a,b,c,outline=None):d.ellipse((x-a,y-b,x+a,y+b),'#'+c,'#'+outline if outline else None)
def blend(a,b,k):
 return ''.join('%02x'%round(int(a[i:i+2],16)*(1-k)+int(b[i:i+2],16)*k) for i in [0,2,4])
canvas(830,360)
for j in range(0,360,4):
 box(0,j,830,4,blend('ee8790','ffded1',min(1,j/184)))
for rad,c in [(42,'ffb197'),(39,'ffcb95'),(34,'ffebaf')]:oval(151,88,rad,rad,c)
for i in range(32):
 x=rand(-60,830);y=rand(24,131)
 for j in range(3):
  box(x+rand(0,31),y-j*3,rand(18,73)-5*j,3,pick(['ffdbbd','ffc4ae']))
for layer,(c,k,amp) in enumerate([('e7979b',103,44),('c17482',142,37),('975566',179,31),('713f56',217,18)]):
 for x in range(830):
  w=x+layer*131
  y=int(k+amp*math.sin(w*.021)+15*math.cos(w*.013)+11*math.cos(w*.061)+4*math.sin(.107*w))
  box(x,y,1,360-y,c)
  if layer>=1 and x%2==0:
   h=rand(3,12)*layer
   poly([(x-1-layer,y+2),(x,y-h),(x+1+layer,y+3)],c)
save('sunset')
def pine(x,y,h):
 w=h//5
 box(x-4,y-h,8,h,'472835')
 for i in range(4):
  z=y-(i+1)*h//6
  ww=int(w*(1-.17*i))
  poly([(x-ww,z),(x,z-h//2),(x+ww,z)],'1c533f','172e34')
  poly([(x-ww+2,z-1),(x,z-h//2+4),(x+ww//3,z-12),(x+1,z-6)],'2f773c')
  for a in range(x-ww+3,x+ww-2,4):
   b=z-int(abs(x-a)*.13)
   oval(a,b,4,4,'24623e')
   if a<x:oval(a,b-2,3,3,'3b8b40')
  line([(x-ww+2,z-4),(x,z-h//2+5)],'69ae45')
def home(x,y,s):
 box(x-1,y-s,s+2,s,dark);box(x,y-s,s,s,'ddb27f')
 for j in [1,s//2,s-3]:box(x+j,y-s,3,s,'74412e')
 box(x,y-s//2-2,s,3,'934a32')
 box(x+s-10,y-s-14,6,16,'8b443e')
 poly([(x-6,y-s+4),(x+s//2,y-s-23),(x+s+5,y-s+4)],'793346',dark)
 for j in range(4):
  box(x+j*6-3,y-s+1-j*5,s+6-j*12,3,'c05842')
 for j in range(2):
  a=x+5+j*(s//2)
  box(a,y-s+7,9,11,'432636');box(a+1,y-s+8,7,9,'ffda7b')
  box(a+4,y-s+7,1,11,'99472a')
  box(a,y-s+11,9,1,'99472a')
 box(x+s//2-6,y-18,12,18,'4c2e38')
canvas(1100,360)
for i in range(48):pine(rand(0,1100),rand(241,274),rand(60,176))
for i in [45,100,179,296,710,782,934,997]:home(i,253,rand(33,49))
for i in range(18):pine(rand(0,1100),rand(250,273),rand(58,106))
save('grove')
def bush(x,y,w):
 for j in range(w//2):
  u=rand(-w,w);v=int(abs(u)*.28)
  a=x+u;b=y+v+rand(-6,6)
  oval(a,b,7,7,'34813a')
  oval(a,b-4,6,5,pick(['57a932','76bc32','5ca02f']))
  box(a-3,b-8,3,1,'b2dd3b')
 for j in range(w//3):
  u=rand(-w,w);a=x+u;b=y+rand(-6,5)+int(abs(u)*.3)
  box(a-1,b,3,1,'fff2bb');box(a,b-1,1,3,'ffc344')
canvas(1770,290)
for x in range(0,1770,7):
 if not 909<x<1000 and rand(1,6)==2:bush(x,rand(235,257),rand(16,44))
for x in range(10,1770,39):
 if 881<x<998:continue
 for y in [232,248]:
  box(x,y,39,6,'582e26');box(x,y,39,2,'ce8447')
  box(x,y+3,39,1,'9b5f32')
 poly([(x,260),(x+1,225),(x+4,222),(x+7,225),(x+6,260)],'a46132',dark)
 box(x+2,227,2,27,'df9347')
 for j in [231,247]:box(x+3,j,2,2,dark)
for x in [36,232,389,613,778,849,1090,1277,1596,1694]:bush(x,248,35)
for x in [48,175,373,804,1039,1521,1570]:
 for j in range(2):
  u=x+j*9;v=251+3*j
  box(u-2,v,5,10,dark);box(u-1,v,3,9,'ffe4ad')
  oval(u,v,5-j,4,'bd172c',dark);box(u-2,v-2,3,2,'fff6c4');box(u+3,v,1,1,'ffdda5')
save('fence')
canvas(242,260)
branches=[[(83,259),(105,231),(114,174),(111,94),(77,53)],[(114,180),(134,121),(189,78),(203,38)],[(113,145),(77,114),(34,103),(17,71)],[(88,258),(143,253),(161,245)]]
for i,q in enumerate(branches):
 w=[39,21,16,9][i]
 for a in range(len(q)-1):
  z=[q[a],q[a+1]]
  line(z,'372131',w+3)
  line(z,'76352b',w)
  line([(u-w//5,v) for u,v in z],'a95332',w//2+2)
  line([(u-w//3,v) for u,v in z],'d58044',2)
  w-=3
for i in range(25):
 x=rand(99,125);y=rand(148,202)
 line([(x,y),(x-1,y+12),(x-4,y+27)],pick(['b45c30','783b27']))
for (x,y,rad) in [(32,62,54),(79,24,42),(138,19,63),(163,68,40),(214,53,46),(101,69,47)]:
 for shade in range(3):
  c=['103a34','21633c','43883a'][shade]
  yy=y-14*shade
  oval(x,yy,rad,rad-10,c)
  for i in range(55):
   a=rand(-rad,rad)
   b=int(math.sqrt(rad**2-a*a)*.75)
   oval(x+a,yy+b,rand(5,13),rand(5,11),c,'172b29' if not shade else c)
   if shade==2:
    box(x+a,yy+b-6,4,2,'77ac40')
    if i%5==0:box(x+a,yy+b-4,2,1,'a5d858')
save('oak')
canvas(192,104,'231725')
for row in range(9):
 x=-rand(0,23)
 while x<192:
  y=12+row*12
  w=rand(9,23);h=rand(9,11)
  z=[(x+1,y+4),(x+5,y+1),(x+w-4,y),(x+w-1,y+4),(x+w-2,y+h-2),(x+w-5,y+h),(x+3,y+h-1)]
  c=pick(['885132','8d5a33','7f4932','6c3a2a','68402a'])
  poly(z,c,'35212a')
  line(z[0:3],'bc8644',2)
  line([z[4],z[5],z[6]],'532c25',2)
  for j in range(6):box(x+rand(3,w-4),y+rand(3,7),rand(1,3),1,pick(['a96a35','583624','c5873e']))
  x+=w
for x in range(192):
 h=10+int(math.sin(x*.22)*2+math.cos(x*.5)*1.7)
 box(x,0,1,h+4,'1d2225');box(x,0,1,h+2,'285226');box(x,0,1,h,'4a9e19')
 box(x,0,1,h-3,'76c520');box(x,0,1,2,'d4f44f')
 if rand(0,1):box(x,rand(2,6),1,1,pick(['b9e42d','3f8b25','f5eb75']))
for x,y in [(33,46),(121,65),(165,28),(83,85)]:
 for j in range(5):
  a=x+rand(-7,7);b=y+rand(-8,1)
  line([(x,y),(a,b)],'1a3629',4)
  line([(x,y-1),(a,b)],'699b25',2)
  box(a,b,2,1,'b9e736')
save('grass')

