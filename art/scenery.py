"""Original low-resolution scenery and lettering. Run from the project root."""
from PIL import Image,ImageDraw
import math,random
rng=random.Random(41)
ri=rng.randint
def init(w,h):
 global img,d
 img=Image.new("RGBA",(w,h))
 d=ImageDraw.Draw(img)
def rect(x,y,w,h,c):
 if w>0 and h>0:d.rectangle((x,y,x+w-1,y+h-1),'#'+c)
def poly(points,c):d.polygon(points,'#'+c)
def col(a,b,k):
 return ''.join('%02x'%round(int(a[i:i+2],16)*(1-k)+int(b[i:i+2],16)*k) for i in [0,2,4])
def save(s):img.save('art/'+s+'.png')
init(800,360)
stops=[(0,'172456'),(60,'534894'),(107,'aa5496'),(160,'ff8665'),(195,'ffca72'),(213,'ff9d70'),(235,'cb647c'),(340,'302d66'),(360,'201f48')]
for (y,c),(yy,cc) in zip(stops,stops[1:]):
 for j in range(y,yy,2):rect(0,j,800,2,col(c,cc,(j-y)/(yy-y)))
for i in range(240):
 x,y=ri(0,799),ri(0,115)
 rect(x,y,1,1,rng.choice(['aaa0e1','ffdaa9','8073b5']))
 if i%24==0:
  rect(x-1,y,3,1,'fca88c');rect(x,y-2,1,5,'ffe4b2')
for j in range(-70,70):
 w=round(math.sqrt(70**2-j*j))
 if j>32 and j%10 in [0,1]:continue
 rect(171-w,136+j,2*w,1,col('fffed3','ffb258',(j+70)/140))
for i in range(110):
 x=ri(-120,800);y=ri(43,198);width=ri(12,133)
 c=col('6f539a','ff9167',y/202)
 rect(x,y,width,1,c)
 if i%3:continue
 for j in range(8):
  a=ri(0,width);b=ri(12,42)
  h=max(2,int((1-abs(2*a/width-1))*ri(4,23)))
  rect(x+a,y-h,b,h,c);rect(x+a-2,y-h+3,b+5,h-3,c)
  rect(x+a-3,y,ri(7,46),1,'ffbc82')
for layer,c in enumerate(['ca647d','984c80','6c437b']):
 for i in range(0,840,7):
  top=int(178+layer*15+math.sin(i*.02)*14+math.sin(i*.074)*6)+ri(-9,8)
  rect(i,top,9,240-top,c)
  if ri(0,9)==0:rect(i+3,top-ri(5,28),1,30,c)
for x in [55,250,490,680]:
 c='704275'
 for i in range(-104,104):
  rect(x+i,round(123+math.sqrt(abs(i))*6),1,2,c)
 rect(x-5,114,10,114,c);rect(x-2,98,3,23,c);rect(x-8,122,16,4,c)
 for y in range(132,203,10):rect(x-1,y,3,7,'cc6b81')
 rect(x-2,97,3,2,'ffb788')
rect(0,194,800,6,'814473')
for i in range(1500):
 x=ri(0,800);y=ri(216,340)
 rect(x,y,ri(1,26),1,rng.choice(['ad587c','743f72','884377'] if abs(x-162)>ri(12,140) else ['ff9970','f57765','ffcd85']))
save("sky")
init(960,360)
for i in range(66):
 x=ri(-30,958);y=ri(157,246)
 if 90<x<204:y+=50
 c=rng.choice(['443564','322f5a','3e3467'])
 w=ri(10,56)
 rect(x,y,w,300-y,c);rect(x,y,3,300-y,'774076');rect(x+2,y,w-2,1,'a25983')
 rect(x+w//3,y-8,w//2,9,c)
 if i%3==0:
  rect(x+3,y-25,2,27,c);rect(x+3,y-27,2,2,'fd795f')
 for j in range(5,w-2,6):
  for v in range(y+5,295,8):
   rect(x+j,v,3,2,rng.choice(['493869','4e3c6a','bb5b78','87517f','e79176']))
for x,y in [(9,119),(329,90),(782,127),(605,165)]:
 for dx,h in [(0,0),(23,23)]:
  rect(x+dx,y+h,16,175,'242953');rect(x+dx,y+h,4,153,'563562')
  for j in range(4):
   rect(x+dx-2,y+h+j*23,20,5,'191f46');rect(x+dx-2,y+h+j*23,20,1,'8d4a71')
  rect(x+dx+1,y+h+7,2,9,'f58d72')
  rect(x+dx+8,y+h-22,1,22,'202447');rect(x+dx+7,y+h-23,3,2,'ff886e')
 for u in range(161):
  rect(x+u,int(y+27+u*.15+30*math.sin(math.pi*u/160)),1,2,'29224c')
rect(0,287,960,73,'242341')
save("town")
init(96,104)
rect(0,0,96,104,'11162f')
rect(0,0,96,4,'98fff0');rect(0,4,96,3,'369ab4')
rect(2,8,92,3,'495880')
for x in range(0,96,24):
 rect(x,2,1,4,'2a708b')
 rect(x+4,13,17,2,'232942')
 rect(x,32,22,72,'1d2546')
 for y in range(36,62,4):rect(x+4,y,14,2,'111731')
 rect(x+5,18,2,2,'8394ab')
for x in [0,51]:
 poly([(x,22),(x+10,22),(x+50,62),(x+50,70)],'33436c')
 poly([(x,23),(x+2,23),(x+48,66),(x+48,68)],'4f5482')
rect(0,70,96,5,'272948')
rect(0,76,96,28,'10152e')
for x in range(5,92,12):
 poly([(x,7),(x+6,7),(x+2,12),(x-4,12)],'171f3c')
rect(28,16,41,5,'091531');rect(33,17,31,2,'48d5cc')
save('deck')
letters={'A':['01110','11011','11011','11111','11011','11011','11011'],
'R':['11110','11011','11011','11110','11110','11011','11011'],
'T':['11111','11111','01110','01110','01110','01110','01110'],
'H':['11011','11011','11011','11111','11011','11011','11011'],
'E':['11111','11000','11000','11110','11000','11000','11111']}
init(306,94)
for word,startx,y,scale,ht in [('THE',126,3,3,3),('ARTHER',12,31,8,7)]:
 for a,b,c in [(4,8,'10132f'),(4,4,'10132f'),(3,0,'10132f'),(1,5,'a23f40'),(1,3,'ed7036'),(0,0,'')]:
  for i,l in enumerate(word):
   for j,line in enumerate(letters[l]):
    for k,v in enumerate(line):
     if v=='1':
      for q in range(ht):
       h=j*ht+q;x=startx+(i*6+k)*scale+(7*ht-h)//5
       color=c or (('fff8cc' if h<20 else 'ffd259' if h<35 else 'ffae37') if scale>3 else 'fff5cd')
       rect(x-a,y+h+b-a,scale+a*2,1+a*2,color)
save('title')
init(36,8)
for i,w in enumerate([4,3,1,1,3,4]):
 x=i*6+3-w//2
 rect(x-1,1,w+2,6,'994e29');rect(x,0,w,7,'ffb51b');rect(x,1,1,4,'fff6aa')
 rect(x,6,w,1,'e57b29')
save('coin')

