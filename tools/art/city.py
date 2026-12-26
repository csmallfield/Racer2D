"""Neon City: 16 building types in two colourways, city blocks, skylines, and the sky features."""
from stages import *
RD='#ff2a4a'; WARM='#ffc46a'; WH='#fff2d8'
# (front top, front base, side, trim, edge neon, second neon, window a, window b)
WAYS=[('#171045','#3d1a6e','#0d0a2c','#2c2168',CY,MG,'#5fe6ff',WARM),
      ('#2a0f45','#6a1a68','#180828','#451a62',MG,OR,'#ff9ad8',WH),
      ('#0c1e48','#1c3f7a','#071230','#1b3568',MI,CY,'#9affd8','#7ab8ff'),
      ('#3a1238','#7a2a4a','#220a24','#5a1e4a',OR,YE,'#ffb870','#ff7a9a')]
class B:
    def __init__(s,name,seed,way,W,H): s.n,s.W,s.H=name,W,H; s.r=random.Random(seed); s.c=WAYS[way]; s.b=['<defs><linearGradient id="g_%s" x1="0" y1="0" x2="0" y2="%d" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="%s"/><stop offset=".6" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs>'%(name,H,s.c[0],s.c[0],s.c[1])]; s.g='url(#g_%s)'%name
    def add(s,*x): s.b+=x; return s
    def box(s,x,y,w,h,side=0):
        if side: s.add(rect(x+w,y+side*.35,side,h-side*.35,s.c[2]))
        return s.add(rect(x,y,w,h,s.g))
    def grid(s,x,y,w,h,cw,ch,gx,gy,dens=.55,c=None,rows=True):
        n=max(1,int((w+gx)/(cw+gx))); ox=x+(w-(n*(cw+gx)-gx))/2; d=['','','']; yy=y
        while yy+ch<=y+h:
            p=dens*(s.r.choice((.25,.8,1.2,1.5)) if rows else 1)
            for i in range(n):
                q=s.r.random(); k=0 if q<p*.68 else (1 if q<p else 2); d[k]+='M%s %sh%sv%sh-%sZ'%(f(ox+i*(cw+gx)),f(yy),f(cw),f(ch),f(cw))
            yy+=ch+gy
        return s.add(path(d[2],s.c[3]),path(d[0],(c or s.c)[6] if not c else c),path(d[1],s.c[7]))
    def ribbon(s,x,y,w,h,ch,gy):
        yy=y
        while yy+ch<=y+h:
            s.add(rect(x,yy,w,ch,s.c[3])); xx=x
            while xx<x+w-6:
                l=min(s.r.uniform(.08,.45)*w,x+w-xx)
                if s.r.random()<.55: s.add(rect(xx,yy,l,ch,s.c[6] if s.r.random()<.7 else s.c[7]))
                xx+=l+4
            yy+=ch+gy
        return s
    def beacon(s,x,y,h): return s.add(rect(x-2.5,y-h,5,h,s.c[3]),circ(x,y-h,6,RD))
    def door(s,x,w,h=34): return s.add(rect(x,s.H-h,w,h,'#120a2a'),rect(x+4,s.H-h+5,w-8,h-5,WARM),rect(x+w/2-2,s.H-h,4,h,'#120a2a'))
    def out(s): save(s.n,s.W,s.H,s.b)
FONT={'A':'M0 10V3L4 0L8 3V10M0 6H8','R':'M0 10V0H6L8 2V4L6 5H0M4 5L8 10','C':'M8 1.5L6 0H2L0 2V8L2 10H6L8 8.5','D':'M0 0V10H5L8 7V3L5 0Z','E':'M8 0H0V10H8M0 5H6','H':'M0 0V10M8 0V10M0 5H8','O':'M2 0H6L8 2V8L6 10H2L0 8V2Z','T':'M0 0H8M4 0V10','L':'M0 0V10H8','N':'M0 10V0L8 10V0','S':'M8 1.5L6 0H2L0 2V4L8 6V8L6 10H2L0 8.5','I':'M4 0V10','M':'M0 10V0L4 5L8 0V10','U':'M0 0V8L2 10H6L8 8V0','B':'M0 0V10H6L8 8V6L6 5H0M6 5L8 3V1.5L6 0H0','G':'M8 1.5L6 0H2L0 2V8L2 10H6L8 8V5H5','P':'M0 10V0H6L8 2V4L6 6H0'}
def word(t,x,y,sz,c,vert=False,gap=1.35):
    o=[]; k=sz/10
    for i,ch in enumerate(t):
        px,py=(x,y+i*sz*gap) if vert else (x+i*sz*.8*gap,y); d=FONT[ch]; q=''.join(d); w=sz*.17
        for a,b,e in ((w*2.4,c,'stroke-opacity=".3"'),(w,c,''),(w*.36,'#ffffff','stroke-opacity=".9"')): o.append('<g transform="translate(%s %s) scale(%s)">'%(f(px),f(py),'%.3f'%k)+line(q,b,a/k,e)+'</g>')
    return o

def cyl(n,sd,w):          # glass drum with wraparound floor bands
    s=B(n,sd,w,330,1180); s.box(30,120,270,1060); s.add(rect(30,120,46,1060,s.c[2]),rect(252,120,48,1060,s.c[2],0,'fill-opacity=".7"'),rect(196,120,30,1060,'#ffffff',0,'fill-opacity=".07"'))
    y=160
    while y<1140:
        s.add(path('M30 %dQ165 %d 300 %dV%dQ165 %d 30 %dZ'%(y,y+16,y,y+15,y+31,y+15),s.c[3])); x=44
        while x<280:
            l=s.r.uniform(16,60)
            if s.r.random()<.6: u=(x-165)/135; v=(min(x+l,288)-165)/135; e=lambda t:16*.5*(1-t*t); s.add(path('M%s %sL%s %sV%sL%s %sZ'%tuple(f(q) for q in (x,y+e(u),min(x+l,288),y+e(v),y+15+e(v),x,y+15+e(u))),s.c[6] if s.r.random()<.75 else s.c[7]))
            x+=l+5
        y+=30
    s.add('<ellipse cx="165" cy="120" rx="135" ry="20" fill="%s"/>'%s.c[3],rect(95,72,140,50,s.c[2]),'<ellipse cx="165" cy="72" rx="70" ry="11" fill="%s"/>'%s.c[3],neon('M30 122Q165 160 300 122',s.c[4],6)).beacon(165,66,50); s.out()
def twist(n,sd,w):        # rotated slabs
    s=B(n,sd,w,360,1300); N=44
    for i in range(N):
        t=i/N; y=70+t*1200; a=t*3.6+sd; c=math.cos(a)*.5+.5; W0=205+45*math.sin(a*1.0+.6); x=180-W0/2+18*math.sin(a); h=25; m=x+W0*(.25+.5*c)
        s.add(rect(x,y,m-x,h,s.c[2]),rect(m,y,x+W0-m,h,s.g),rect(x-3,y+h-5,W0+6,5,s.c[3])); xx=x+6
        while xx<x+W0-14:
            if s.r.random()<.55: s.add(rect(xx,y+5,11,12,s.c[6] if xx>m else s.c[7],0,'fill-opacity="%s"'%('1' if xx>m else '.6')))
            xx+=16
    s.add(neon('M%s'%'L'.join('%s %s'%(f(180-(205+45*math.sin(i/N*3.6+sd+.6))/2+18*math.sin(i/N*3.6+sd)),f(70+i/N*1200)) for i in range(N+1)),s.c[4],6)).beacon(180,70,56); s.out()
def deco_spire(n,sd,w):   # stepped art-deco with sunburst crown
    s=B(n,sd,w,360,1420); s.box(20,760,320,660).box(56,470,248,300).box(92,330,176,150)
    s.add(path('M92 330Q100 190 180 60Q260 190 268 330Z',s.g))
    for k,(rx,yy) in enumerate(((76,330),(56,282),(38,236),(22,190))): s.add(line('M%d %dA%d %d 0 0 1 %d %d'%(180-rx,yy,rx,rx*1.15,180+rx,yy),s.c[4],5)); s.add(*[poly([(180+math.cos(a)*rx*.55,yy-math.sin(a)*rx*.6),(180+math.cos(a-.1)*rx*.88,yy-math.sin(a-.1)*rx),(180+math.cos(a+.1)*rx*.88,yy-math.sin(a+.1)*rx)],WARM) for a in (.4,.95,1.57,2.2,2.75)])
    s.grid(40,790,280,590,13,26,13,12,.6).grid(72,490,216,260,13,26,13,12,.6).grid(106,345,148,120,11,22,12,12,.7)
    s.add(*[rect(x,yy,5,h,s.c[3]) for x,yy,h in ((22,760,660),(333,760,660),(58,470,290),(297,470,290))]).add(neon('M20 760H340M56 470H304',s.c[5],4)).add(rect(177,4,6,62,s.c[3]),circ(180,6,7,RD)).door(150,60,44); s.out()
def twin(n,sd,w):         # paired slabs and a sky bridge
    s=B(n,sd,w,460,1160); s.box(24,90,160,1070,20).box(262,150,160,1010,20); s.add(rect(184,470,78,54,s.c[3]),rect(184,482,78,20,s.c[6]),neon('M184 524H262',s.c[5],5))
    s.grid(36,120,136,1000,20,16,7,10,.6).grid(274,180,136,940,20,16,7,10,.6); s.add(neon('M24 90H184M262 150H422',s.c[4],6)).beacon(60,90,60).beacon(390,150,44); s.out()
def saucer(n,sd,w):       # observation tower
    s=B(n,sd,w,360,1460); s.add(path('M130 1460Q164 900 158 330H202Q196 900 230 1460Z',s.c[3]),path('M182 330H202Q196 900 230 1460H186Z',s.c[2]),path('M60 1460Q150 1180 162 860L172 860Q166 1200 104 1460ZM300 1460Q210 1180 198 860L188 860Q194 1200 256 1460Z',s.g))
    s.add(path('M40 292L110 350H250L320 292Z',s.c[2]),path('M22 262Q180 300 338 262L320 292Q180 326 40 292Z',s.c[6]),path('M22 262Q90 212 180 206Q270 212 338 262Q180 300 22 262Z',s.c[3]),path('M120 214Q180 176 240 214Q180 224 120 214Z',s.c[0]),neon('M22 262Q180 302 338 262',s.c[4],6),rect(176,40,8,150,s.c[3]),circ(180,36,8,RD))
    s.add(*[rect(120+i*20,310,10,20,WARM) for i in range(6)],neon('M180 380V1400',s.c[5],4)); s.out()
def diagrid(n,sd,w):      # tapered exoskeleton
    s=B(n,sd,w,360,1240); s.add(poly([(80,110),(260,70),(330,1240),(30,1240)],s.g),poly([(180,88),(260,70),(330,1240),(190,1240)],s.c[2])); L=lambda t:80-50*t; R=lambda t:260+70*t; N=13
    for i in range(N):
        t0,t1=i/N,(i+1)/N; y0,y1=100+t0*1140,100+t1*1140
        for k in range(4):
            a0=L(t0)+(R(t0)-L(t0))*k/4; a1=L(t0)+(R(t0)-L(t0))*(k+1)/4; m=L(t1)+(R(t1)-L(t1))*(k+.5)/4
            if s.r.random()<.62: s.add(poly([(a0+9,y0+7),(a1-9,y0+7),(m,y1-14)],s.c[6] if s.r.random()<.7 else s.c[7],'fill-opacity="%s"'%('1' if k<2 else '.65')))
            s.add(line('M%s %sL%s %sL%s %s'%tuple(f(q) for q in (a0,y0,m,y1,a1,y0)),s.c[4],3.4,'stroke-opacity=".75"'))
    s.add(neon('M80 110L260 70',s.c[5],6)).beacon(250,72,50); s.out()
def gate(n,sd,w):         # block with a hole through it
    s=B(n,sd,w,460,960); s.add(path('M30 80H400V960H290V420H140V960H30Z',s.g),path('M400 80L430 100V960H400ZM140 420L164 436V960H140Z',s.c[2])); s.ribbon(46,120,338,270,15,15).ribbon(42,440,86,490,15,15).ribbon(302,440,86,490,15,15).add(neon('M140 960V420H290V960',s.c[4],6),neon('M30 80H400',s.c[5],5)).beacon(70,80,40); s.out()
def clock(n,sd,w):        # masonry tower, pitched roof, lit clock
    s=B(n,sd,w,320,1160); s.box(30,520,250,640,18).box(80,250,150,280,14); s.add(poly([(70,252),(155,90),(240,252)],s.c[3]),poly([(155,90),(240,252),(180,252)],s.c[2]),circ(155,330,50,'#120a2a'),circ(155,330,43,WH),line('M155 330V298M155 330L178 342','#2a1440',6),neon('M155 280A50 50 0 0 1 155 380A50 50 0 0 1 155 280',s.c[4],4)); 
    for row in range(9): 
        for k in range(5): x=48+k*46; y=560+row*64; lit=s.r.random()<.55; s.add(path('M%d %dV%dQ%d %d %d %dV%dZ'%(x,y+40,y+12,x+13,y-6,x+26,y+12,y+40),(s.c[7] if s.r.random()<.7 else s.c[6]) if lit else s.c[3]))
    s.add(*[rect(100+i*40,410,22,90,s.c[7] if i!=1 else s.c[3]) for i in range(3)],rect(24,512,262,12,s.c[3]),rect(152,40,6,60,s.c[3])).door(130,50,50); s.out()
def screen(n,sd,w,art):   # media tower: giant animated-looking billboard
    s=B(n,sd,w,420,1080); s.box(30,60,330,1020,26).add(rect(52,110,286,380,'#0a0620'),rect(60,118,270,364,'#ff3f9a' if art else '#1450c8'))
    if art: s.add(*[path('M60 %d%sV%dH60Z'%(300+i*34,''.join('q22.5 %d 45 0'%(-26 if j%2 else 26) for j in range(6)),482),c) for i,c in enumerate(('#ff7ab8','#ffa04a','#ffe14d','#25d4e8','#5a2ac8'))],circ(250,196,34,'#fff6c8'))
    else: s.add(circ(195,300,120,'#25f4ee'),circ(195,300,88,'#0a2a8a'),circ(195,300,54,'#ff4fa0'),circ(214,280,18,'#ffffff'),*[rect(60,y,270,5,'#0a2a8a',0,'fill-opacity=".35"') for y in range(124,480,14)])
    s.add(neon('M52 110H338V490H52Z',s.c[4],6)).grid(48,520,294,520,26,15,8,14,.55).beacon(330,60,40).add(rect(60,30,80,32,s.c[2])); s.out()
def stack(n,sd,w):        # offset container-like volumes
    s=B(n,sd,w,440,1060); y=1060
    for i,(x,ww,h) in enumerate(((40,320,250),(80,320,190),(20,290,200),(110,270,170),(60,220,170))):
        y-=h; s.box(x,y,ww,h,20); (s.ribbon(x+14,y+22,ww-28,h-34,16,16) if i%2 else s.grid(x+14,y+22,ww-28,h-34,30,24,9,12,.6)); s.add(neon('M%d %dH%d'%(x,y,x+ww),s.c[4 if i%2 else 5],5))
    s.beacon(120,y,46); s.out()
def dome(n,sd,w):         # planetarium / opera hall
    s=B(n,sd,w,640,520); s.add(path('M90 300A230 230 0 0 1 550 300Z',s.g),path('M330 72A230 230 0 0 1 550 300H400Q400 160 330 72Z',s.c[2]),*[line('M320 72Q%d 160 %d 300'%(320+(x-320)*.9,x),s.c[4],3.4,'stroke-opacity=".8"') for x in (150,235,320,405,490)],neon('M90 300A230 230 0 0 1 550 300',s.c[4],6),rect(40,300,560,220,s.g),rect(28,292,584,18,s.c[3]))
    s.add(*[rect(64+i*64,336,40,150,s.c[7] if i%2 else s.c[6]) for i in range(8)],*[rect(50+i*64,322,10,198,s.c[3]) for i in range(9)],rect(316,24,8,52,s.c[3]),circ(320,24,7,RD),neon('M40 310H600',s.c[5],4)); s.out()
def flats(n,sd,w):        # lived-in apartment block, balconies, water tank
    s=B(n,sd,w,440,760); s.box(30,130,350,630,24).add(rect(70,60,70,56,'#5a3040'),poly([(62,62),(105,28),(148,62)],'#7a4454'),line('M78 116V130M132 116V130M105 116V130','#2a1830',6),rect(270,96,60,36,s.c[2]),line('M352 130V60M340 76H366M344 90H362','#4a3a7a',5))
    for row in range(8):
        for k in range(4):
            x=48+k*82; y=158+row*70; q=s.r.random(); c=s.c[7] if q<.4 else (s.c[6] if q<.6 else s.c[2]); s.add(rect(x,y,60,34,c)); 
            if q<.6: s.add(rect(x+28,y,4,34,s.c[2]))
            if q<.25: s.add(circ(x+44,y+16,5,s.c[2]),rect(x+38,y+21,12,13,s.c[2]))
            s.add(rect(x-6,y+34,72,5,s.c[4] if row%3==0 else s.c[3]),line('M%d %dV%dM%d %dV%dM%d %dV%d'%(x,y+24,y+36,x+30,y+24,y+36,x+60,y+24,y+36),s.c[3],2.4))
            if s.r.random()<.2: s.add(rect(x+66,y+10,14,16,'#8a86a8'),rect(x+66,y+14,14,2,'#3a3658'))
    s.add(rect(30,724,350,36,'#120a2a')); s.out()
def hotel(n,sd,w):        # blade sign
    s=B(n,sd,w,420,900); s.box(30,110,280,790,22); s.grid(48,140,244,690,34,26,16,20,.55); s.add(rect(330,150,76,430,'#120a2a',8),rect(310,190,22,10,s.c[3]),rect(310,520,22,10,s.c[3]),neon('M336 156H400V574H336Z',s.c[5],5),*word('HOTEL',350,180,46,s.c[4],True,1.62)); s.add(rect(20,826,310,18,s.c[3]),neon('M20 844H330',s.c[4],5),rect(60,850,220,50,WARM),*[rect(60+i*44,850,6,50,'#120a2a') for i in range(6)],neon('M30 110H310',s.c[5],5)); s.out()
def arcade(n,sd,w,t):     # low-rise with marquee
    s=B(n,sd,w,640,420); s.box(20,120,580,300,24).add(path('M150 120V66L200 36H420L470 66V120Z',s.c[3]),rect(168,60,284,66,'#120a2a',6),*word(t,320-len(t)*24.5,72,42,s.c[4],False,1.42),neon('M160 54H460V130H160Z',s.c[5],5))
    s.add(rect(20,250,604,30,s.c[3]),*[circ(36+i*25,265,6,YE if i%2 else WH) for i in range(24)],rect(40,284,200,136,'#120a2a'),rect(380,284,200,136,'#120a2a'),rect(250,284,120,136,WARM),rect(307,284,6,136,'#120a2a'))
    for i,c in enumerate((CY,PK,YE,MI,VI,OR)): x=52+i*62+(144 if i>2 else 0); s.add(rect(x,312,44,108,'#2a1a5a',4),rect(x+6,322,32,34,c,2),rect(x+6,364,32,8,s.c[5]))
    s.grid(40,150,100,84,24,18,12,14,.6).grid(480,150,100,84,24,18,12,14,.6); s.out()
def shop(n,sd,w,t):       # narrow stacked shophouse, awnings, hanging signs
    s=B(n,sd,w,420,600); s.box(20,70,170,530).box(200,130,190,470,16)
    s.grid(36,96,138,300,38,34,14,26,.75).grid(214,156,160,240,42,30,12,24,.75)
    aw=lambda x,ww,a,c:[path('M%d 430H%dL%d 476H%dZ'%(x,x+ww,x+ww+10,x-10),a)]+[path('M%d 430H%dL%d 476H%dZ'%(x+i*ww//6,x+(i+1)*ww//6,x-10+(i+1)*(ww+20)//6,x-10+i*(ww+20)//6),c) for i in range(0,6,2)]
    s.add(*aw(24,162,PK,WH),*aw(204,182,'#1fb8c8',YE),rect(36,484,138,116,WARM),rect(212,484,166,116,'#ffd8a0'),*[rect(x,484,6,116,'#120a2a') for x in (36,102,168,212,290,372)],rect(48,540,46,60,'#6a2a4a'),rect(300,530,60,30,'#6a2a4a'),rect(160,150,54,200,'#120a2a',8),neon('M164 154H210V346H164Z',s.c[4],4),*word(t,176,166,25,s.c[5],True,1.42)); s.add(rect(230,96,40,36,s.c[2]),line('M330 130V84M318 96H344','#4a3a7a',5)); s.out()
def garage(n,sd,w):       # open parking decks
    s=B(n,sd,w,560,440); s.box(20,60,500,380,22)
    for i in range(5):
        y=84+i*62; s.add(rect(20,y,500,36,'#0a0620'),rect(20,y,500,5,s.c[4]))
        for k in range(6):
            if s.r.random()<.6: x=40+k*80; c=s.r.choice((PK,CY,'#c8c4e0',OR)); s.add(path('M%d %dH%dV%dL%d %dH%dL%d %dZ'%(x,y+36,x+56,y+24,x+44,y+13,x+14,x,y+24),c,'fill-opacity=".75"'),rect(x+4,y+26,8,5,RD),rect(x+44,y+26,8,5,RD))
    s.add(rect(400,20,110,200,s.c[3]),circ(455,90,40,'#1450c8'),*word('P',440,70,40,'#ffffff'),rect(20,394,500,46,s.c[2]),rect(60,400,130,40,'#0a0620'),neon('M20 60H400',s.c[5],5)); s.out()

T=[]; K=[]
def mk(fn,name,ways,store,*a):
    for i,w in enumerate(ways): fn('%s_%d'%(name,i),7+i*5+len(name),w,*[x[i%len(x)] if isinstance(x,(list,tuple)) else x for x in a]); store.append('%s_%d'%(name,i))
for fn,name,ways in ((cyl,'b_drum',(0,3)),(twist,'b_twist',(2,1)),(deco_spire,'b_spire',(1,0)),(twin,'b_twin',(3,2)),(saucer,'b_saucer',(0,1)),(diagrid,'b_diagrid',(2,3)),(gate,'b_gate',(1,0)),(clock,'b_clock',(3,2)),(stack,'b_stack',(2,1))): mk(fn,name,ways,T)
mk(screen,'b_screen',(0,1),T,(0,1)); mk(hotel,'b_hotel',(3,0),K); mk(flats,'b_flats',(1,2),K); mk(arcade,'b_arcade',(0,3),K,('ARCADE','CINEMA')); mk(shop,'b_shop',(2,1),K,('RAMEN','DISCO')); mk(garage,'b_garage',(2,0),K); mk(dome,'b_dome',(1,2),K)
# wide city blocks built from the same kit, each with a different line-up
r=random.Random(12)
def block(name,items):
    x=0; it=[]
    for n,s in items: it.append((n,x,s)); x+=BODY[n][0]*s*.93
    H=int(max(BODY[n][1]*s for n,s in items)+10); grove(name,int(x+40),H,it)
block('city_a',[('b_flats_0',.8),('b_drum_0',.8),('b_shop_0',.7),('b_diagrid_1',.86),('b_dome_1',.55),('b_twin_0',.74)])
block('city_b',[('b_hotel_1',.7),('b_spire_0',.74),('b_garage_0',.6),('b_stack_0',.78),('b_twist_1',.8),('b_flats_1',.7)])
block('city_c',[('b_gate_1',.8),('b_shop_1',.7),('b_saucer_0',.7),('b_clock_0',.74),('b_arcade_0',.55),('b_screen_1',.8)])
block('city_d',[('b_stack_1',.72),('b_twin_1',.78),('b_hotel_0',.72),('b_drum_1',.9),('b_dome_0',.5),('b_spire_1',.68)])

# distant skylines with real silhouettes
def sky2(name,seed,H,cols,win,edge,dens,wmin,wmax):
    r=random.Random(seed); o=[]; x=0; last=None
    while x<1910:
        w=min(r.uniform(wmin,wmax),1920-x); w=max(w,40); h=r.triangular(.2,.97,.42)*(H-50); y=H-h; c=r.choice(cols); k=r.choice([q for q in ('flat','slant','step','spire','dome','saucer','twin','taper','deco') if q!=last]); last=k; m=x+w/2
        if k=='flat': o.append(rect(x,y,w,h,c))
        elif k=='slant': o.append(poly([(x,y+w*.5),(x+w,y),(x+w,H),(x,H)],c))
        elif k=='step': o+=[rect(x,y+h*.35,w,h*.65,c),rect(x+w*.16,y+h*.14,w*.68,h*.3,c),rect(x+w*.32,y,w*.36,h*.2,c)]
        elif k=='spire': o+=[rect(x,y+h*.24,w,h*.76,c),poly([(x,y+h*.24+1),(m,y),(x+w,y+h*.24+1)],c),rect(m-1.5,y-26,3,30,c)]
        elif k=='dome': o+=[rect(x,y+w*.5,w,h-w*.5,c),circ(m,y+w*.5,w*.5,c)]
        elif k=='saucer': o+=[rect(m-4,y,8,h,c),path('M%s %sL%s %sH%sL%s %sZ'%tuple(f(v) for v in (m-w*.42,y+22,m-w*.2,y+36,m+w*.2,m+w*.42,y+22)),c),'<ellipse cx="%s" cy="%s" rx="%s" ry="9" fill="%s"/>'%(f(m),f(y+20),f(w*.42),c),rect(m-1.5,y-20,3,30,c)]
        elif k=='twin': o+=[rect(x,y,w*.4,h,c),rect(x+w*.58,y+h*.1,w*.42,h*.9,c),rect(x,y+h*.4,w,10,c)]
        elif k=='taper': o.append(poly([(x+w*.24,y),(x+w*.76,y),(x+w,H),(x,H)],c))
        else: o+=[rect(x,y+h*.4,w,h*.6,c),path('M%s %sQ%s %s %s %sQ%s %s %s %sZ'%tuple(f(v) for v in (x+w*.12,y+h*.42,x+w*.14,y+h*.16,m,y,x+w*.86,y+h*.16,x+w*.88,y+h*.42)),c)]
        if k not in ('saucer',):
            d=''; yy=y+h*.44 if k in ('step','deco') else y+max(14,w*.55 if k in ('dome','slant') else h*.27 if k=='spire' else 14); st=r.choice((0,1,2))
            while yy<H-8:
                xx=x+7
                while xx<x+w-9:
                    if not (k=='twin' and x+w*.36<xx<x+w*.6) and not(k=='taper' and (xx<x+w*.22 or xx>x+w*.74)) and r.random()<dens: d+='M%s %sh%sv%sh-%sZ'%(f(xx),f(yy),(5,10,3)[st],(5,3,8)[st],(5,10,3)[st])
                    xx+=(10,14,8)[st]
                yy+=(11,9,14)[st]
            o.append(path(d,r.choice(win)))
        if edge and r.random()<.4: e=r.choice(edge); o.append(rect(x+w*.3,y+(0 if k in('flat','step') else h*.45),w*.4,3,e))
        if h>H*.6: o.append(circ(m,y-(26 if k=='spire' else 4),4,RD))
        x+=w+r.uniform(-4,14)
    strip(name,H,o)
sky2('skyline_near',31,430,['#1a1048','#24135a','#150c3c','#2c1450'],['#3fc8e0','#e0589a','#e09a50','#8a7af0'],[CY,MG,OR],.42,44,104); sky2('skyline_far',37,540,['#4a1a7a','#54207f','#401874'],['#a848c0','#7a5ae0'],None,.22,60,140)

# ================= sky features that replace the striped suns =================
W,H=1600,800; b=[line('M%d 800A%d %d 0 0 1 %d 800'%(800-q,q,q,800+q),c,30,'stroke-opacity=".8"').replace('round"','butt"',1) for q,c in ((770,'#ff8ab8'),(740,'#ffb87a'),(710,'#fff0a0'),(680,'#a8f4c8'),(650,'#90d0ff'),(620,'#c8a8ff'))]; save('sky_rainbow',W,H,b)
def balloon(n,a,c,d):
    b=[path('M20 130Q20 14 130 12Q240 14 240 130Q236 200 160 268H100Q24 200 20 130Z',a),path('M74 130Q78 24 130 12Q182 24 186 130Q180 204 146 268H114Q80 204 74 130Z',c),path('M130 12Q160 60 158 130Q154 210 138 268H122Q106 210 102 130Q100 60 130 12Z',a),path('M186 130Q182 24 130 12Q240 14 240 130Q236 200 160 268H146Q180 204 186 130Z',d,'fill-opacity=".45"'),line('M104 270L112 304M156 270L148 304','#5a3a4a',3),rect(108,302,44,30,'#8a5a3a',5),rect(108,302,44,8,'#c88a5a',3)]; save(n,260,340,b)
balloon('sky_balloon_a','#ff5f7a','#fff0d0','#8a2a6a'); balloon('sky_balloon_b','#25b0b8','#ffd45a','#1a4a7a')
W,H=700,440; b=['<ellipse cx="350" cy="220" rx="320" ry="62" transform="rotate(-14 350 220)" fill="none" stroke="#5dffe0" stroke-width="16"/>','<ellipse cx="350" cy="220" rx="284" ry="50" transform="rotate(-14 350 220)" fill="none" stroke="#ffe14d" stroke-width="9"/>','<defs><clipPath id="pc"><circle cx="350" cy="220" r="150"/></clipPath></defs>',circ(350,220,150,'#ff5fb8'),'<g clip-path="url(#pc)">'+''.join(path('M190 %dQ350 %d 510 %dV%dQ350 %d 190 %dZ'%(y,y+46,y-30,y-2,y+76,y+30),c) for y,c in ((110,'#ff9ad8'),(200,'#ffd0f0'),(290,'#ff9ad8')))+path('M350 70A150 150 0 0 0 350 370A210 210 0 0 1 350 70Z','#7a1a9a','fill-opacity=".55"').replace('M350 70A150 150 0 0 0 350 370A210 210 0 0 1 350 70Z','M350 70A150 150 0 0 0 350 370A190 190 0 0 1 300 78Z')+'</g>',line('M44 296Q120 330 350 280Q560 232 656 144','#5dffe0',16),line('M80 288Q170 312 350 268Q530 226 622 154','#ffe14d',9)]; save('sky_planet',W,H,b)
W,H=300,300; b=['<defs><radialGradient id="mh" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#ffb060" stop-opacity=".5"/><stop offset="1" stop-color="#ff7a3a" stop-opacity="0"/></radialGradient></defs>',circ(150,150,150,'url(#mh)'),path('M176 62A92 92 0 1 0 238 186A78 78 0 1 1 176 62Z','#ffc27a'),path('M176 62A92 92 0 0 0 80 208A104 104 0 0 1 176 62Z','#ffe6b8')]; save('sky_crescent',W,H,b)
W,H=420,200; b=['<g transform="translate(%d %d) scale(%s)">'%(x,y,s)+path('M0 0Q-14 -16 -40 -10Q-30 0 -32 12Q-18 4 -6 14L0 8L6 14Q18 4 32 12Q30 0 40 -10Q14 -16 0 0Z','#12071f')+'</g>' for x,y,s in ((80,60,1.2),(190,110,.8),(280,50,1),(350,130,.6),(130,150,.5))]; save('sky_bats',W,H,b)
W,H=900,420; b=[path('M0 420Q180 250 320 236H580Q720 250 900 420Z','#3aa8a0'),path('M450 236H580Q720 250 900 420H520Z','#58c4b4')]+[rect(270,222,360,18,'#c8e8e0'),rect(290,206,320,18,'#e8fff4')]+[rect(306+i*42,96,24,112,'#e8fff4') for i in range(7)]+[rect(306+i*42,96,8,112,'#9ad0c8') for i in range(7)]+[rect(290,76,320,22,'#e8fff4'),poly([(282,78),(450,14),(618,78)],'#d0f4ea'),poly([(330,72),(450,28),(570,72)],'#8acac0')]; save('sky_temple',W,H,b)
W,H=600,600; save('sky_halo',W,H,['<defs><radialGradient id="ha" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#fff" stop-opacity=".9"/><stop offset=".45" stop-color="#fff" stop-opacity=".35"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs>',circ(300,300,300,'url(#ha)')])
sun('sun_plain','#fff4b0','#ffd070','#ff9a5a',0)

# ================= Sunset Valley's day: the same shapes as its dusk strips, so looks can cross-fade =================
cumulus('cloud_noon',9,('#cfe6f8','#eaf5fc','#ffffff'),6); sun('sun_noon','#fffef0','#fff6c0','#ffeb90',0)
ridge('valley_dry',21,200,6,('#9aa694','#b4bca0'),.3); ridge('valley_near_dry',23,120,8,('#a08f54','#b8a566'),.3)
ridge('valley_lush',21,200,6,('#5f9f8c','#7ab898'),.3); ridge('valley_near_lush',23,120,8,('#3f8040','#549a4c'),.3)

# ================= soft ground cover for the snow stage (nothing solid belongs in a verge) =================
def snow_props():
    r=random.Random(41); W,H=300,120
    b=[shadow(W/2,H-12,W*.42,9,.16)]
    for cx,w,h,c in ((110,95,58,'#a8b4f0'),(195,88,46,'#a8b4f0'),(118,88,52,'#e4e6ff'),(200,80,40,'#e4e6ff'),(132,60,34,'#ffffff'),(212,54,24,'#ffffff')):
        b.append(path('M%s %sQ%s %s %s %sQ%s %s %s %sZ'%tuple(f(v) for v in (cx-w,H-12,cx-w*.5,H-12-h*1.6,cx+w*.1,H-12-h,cx+w*.7,H-12-h*.9,cx+w,H-12)),c))
    save('snow_drift',W,H,b)
    r=random.Random(43); W,H=320,230
    b=[shadow(W/2,H-12,W*.36,10,.18)]+crown(r,[(105,140,70,58),(215,145,72,56),(160,108,76,66)],['#1e3a6a','#33598c','#5a86b4','#8ab4d4'])
    for cx,cy,rx,ry in ((96,100,48,22),(222,104,50,22),(164,60,54,26)): b+=[leafblob(r,cx,cy+5,rx,ry,'#b8c4f4'),leafblob(r,cx+6,cy,rx*.86,ry*.8,'#ffffff')]
    save('snow_bush',W,H,b)
snow_props()
