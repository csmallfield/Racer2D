"""Shared SVG drawing helpers plus the nature set. Light comes from the upper right."""
import math, os, random
OUT=os.environ['ART_OUT']+'/'
# Light comes from the upper right (the sun is drawn at 72% / 18%).
def f(v): return ('%.1f'%v).rstrip('0').rstrip('.')
def poly(pts,fill,extra=''): return '<path d="M'+'L'.join(f(x)+' '+f(y) for x,y in pts)+'Z" fill="%s" %s/>'%(fill,extra)
def path(d,fill='none',extra=''): return '<path d="%s" fill="%s" %s/>'%(d,fill,extra)
def smooth(pts):
    n=len(pts); m=lambda a,b:((a[0]+b[0])/2,(a[1]+b[1])/2)
    s=m(pts[-1],pts[0]); d='M%s %s'%(f(s[0]),f(s[1]))
    for i in range(n):
        e=m(pts[i],pts[(i+1)%n]); d+='Q%s %s %s %s'%(f(pts[i][0]),f(pts[i][1]),f(e[0]),f(e[1]))
    return d+'Z'
def shadow(cx,cy,rx,ry,o=.22): return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#0a1420" fill-opacity="%s"/>'%(f(cx),f(cy),f(rx),f(ry),o)
def save(name,w,h,body):
    open(OUT+name+'.svg','w').write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">\n%s\n</svg>\n'%(w,h,w,h,'\n'.join(body)))
    BODY[name]=(w,h,body)
BODY={}

# ---------- foliage ----------
def leafblob(r,cx,cy,rx,ry,fill,bumps=None,depth=.16):
    """Scalloped leaf mass: pointed-ish lobes, irregular, reads as foliage not cloud."""
    n=bumps or max(9,int((rx+ry)/9)); pts=[]
    ph=r.random()*6.28
    for i in range(n):
        a=ph+i/n*2*math.pi; k=1+r.uniform(-.07,.07)
        a2=a+math.pi/n
        pts.append((cx+math.cos(a)*rx*k*(1+depth*.5),cy+math.sin(a)*ry*k*(1+depth*.5)))
        pts.append((cx+math.cos(a2)*rx*k*(1-depth),cy+math.sin(a2)*ry*k*(1-depth)))
    d='M%s %s'%(f(pts[-1][0]),f(pts[-1][1]))
    for i in range(0,len(pts),2):
        q,e=pts[i],pts[i+1]; d+='Q%s %s %s %s'%(f(q[0]),f(q[1]),f(e[0]),f(e[1]))
    return path(d+'Z',fill)
def flecks(r,cx,cy,rx,ry,fill,n,s=5):
    out=[]
    for _ in range(n):
        a=r.random()*6.28; q=math.sqrt(r.random())
        x=cx+math.cos(a)*rx*q; y=cy+math.sin(a)*ry*q; w=s*r.uniform(.7,1.3); t=r.uniform(-.9,.2)
        dx,dy=math.cos(t)*w,math.sin(t)*w
        out.append('M%s %sQ%s %s %s %sQ%s %s %s %sZ'%(f(x-dx),f(y-dy),f(x+dy*.6),f(y-dx*.6),f(x+dx),f(y+dy),f(x-dy*.6),f(y+dx*.6),f(x-dx),f(y-dy)))
    return path(''.join(out),fill)
def crown(r,masses,pal):
    o=[]
    for (cx,cy,rx,ry) in masses: o.append(leafblob(r,cx-rx*.05,cy+ry*.1,rx*1.04,ry*1.04,pal[0]))
    for (cx,cy,rx,ry) in masses:
        o.append(leafblob(r,cx+rx*.07,cy-ry*.06,rx*.88,ry*.84,pal[1]))
        o.append(leafblob(r,cx+rx*.2,cy-ry*.24,rx*.62,ry*.54,pal[2]))
        o.append(flecks(r,cx-rx*.35,cy+ry*.25,rx*.5,ry*.5,pal[0],int(rx/7),rx*.07))
        o.append(flecks(r,cx+rx*.3,cy-ry*.38,rx*.42,ry*.32,pal[3],int(rx/6),rx*.07))
    return o
def limb(x0,y0,x1,y1,w0,w1,bend=0):
    mx,my=(x0+x1)/2+bend,(y0+y1)/2; dx,dy=x1-x0,y1-y0; L=math.hypot(dx,dy); nx,ny=-dy/L,dx/L
    return 'M%s %sQ%s %s %s %sL%s %sQ%s %s %s %sZ'%tuple(f(v) for v in (x0+nx*w0,y0+ny*w0,mx+nx*(w0+w1)/2,my+ny*(w0+w1)/2,x1+nx*w1,y1+ny*w1,x1-nx*w1,y1-ny*w1,mx-nx*(w0+w1)/2,my-ny*(w0+w1)/2,x0-nx*w0,y0-ny*w0))
GREEN=['#1d4a2a','#2f6f33','#4d9440','#86bd52']
OLIVE=['#2c4a26','#4a6e2e','#6f943a','#a5bd55']
def broadleaf(name,seed,pal,masses,W=420,H=520):
    r=random.Random(seed); b=[shadow(W/2,H-12,W*.3,11)]
    cx=W/2; bark,bl='#4b3527','#7a5a3e'
    b.append(path(limb(cx,H-10,cx+4,H*.48,19,11,-6)+limb(cx,H*.68,cx-W*.2,H*.42,10,4,-10)+limb(cx+2,H*.64,cx+W*.21,H*.40,10,4,10),bark))
    b.append(path('M%s %sq-18 2-34 10h70q-12-6-18-10z'%(f(cx-14),f(H-24)),bark))
    b.append(path(limb(cx+8,H-16,cx+9,H*.5,5,3,-6),bl))
    b+=crown(r,masses,pal); save(name,W,H,b)
broadleaf('tree_a',3,GREEN,[(130,250,98,78),(292,244,100,80),(212,284,118,66),(158,150,98,82),(268,142,98,84),(214,82,86,68)])
broadleaf('tree_b',8,OLIVE,[(106,214,88,58),(322,206,86,56),(212,226,112,54),(160,142,94,60),(276,132,92,60),(216,98,80,48)],430,430)

def bush(name,seed,pal,masses,W,H,flower=None):
    r=random.Random(seed); b=[shadow(W/2,H-8,W*.42,8)]+crown(r,masses,pal)
    if flower:
        for _ in range(16):
            m=r.choice(masses); a=r.random()*6.28; q=r.random()**.5*.75
            x,y=m[0]+math.cos(a)*m[2]*q,m[1]+math.sin(a)*m[3]*q-4
            b.append('<circle cx="%s" cy="%s" r="6" fill="%s"/><circle cx="%s" cy="%s" r="2.2" fill="#ffe08a"/>'%(f(x),f(y),flower,f(x),f(y)))
    save(name,W,H,b)
bush('bush_a',4,GREEN,[(70,96,60,44),(182,98,62,42),(126,74,66,52)],250,150)
bush('bush_flower',5,OLIVE,[(64,84,54,40),(150,82,56,42),(108,66,50,42)],220,130,'#f0578f')

def grass(name,seed,cols,W=200,H=110,n=26,spread=.42):
    r=random.Random(seed); b=[shadow(W/2,H-6,W*.36,5,.18)]
    for k,c in enumerate(cols):
        d=''
        for i in range(n//len(cols)):
            x=W/2+r.uniform(-.24,.24)*W; lean=(x-W/2)*.62+r.uniform(-12,12); h=H*r.uniform(.5,.92)*(1-.12*k)
            d+='M%s %sQ%s %s %s %sQ%s %s %s %sZ'%tuple(f(v) for v in (x-3.4,H-5,x-1+lean*.2,H-h*.6,x+lean,H-h,x+4+lean*.2,H-h*.55,x+3.4,H-5))
        b.append(path(d,c))
    save(name,W,H,b)
grass('grass_tuft',2,['#2f6a2c','#4c8f36','#86b84a'])
grass('grass_dry',6,['#8a6a35','#b48f4a','#dcbc72'])

# ---------- palm ----------
def frond(cx,cy,ang,L,droop,cols,r):
    tip=(cx+math.cos(ang)*L,cy+math.sin(ang)*L+droop); ctl=(cx+math.cos(ang)*L*.55,cy+math.sin(ang)*L*.75-L*.16)
    P=lambda t:((1-t)**2*cx+2*t*(1-t)*ctl[0]+t*t*tip[0],(1-t)**2*cy+2*t*(1-t)*ctl[1]+t*t*tip[1])
    def T(t):
        dx=2*(1-t)*(ctl[0]-cx)+2*t*(tip[0]-ctl[0]); dy=2*(1-t)*(ctl[1]-cy)+2*t*(tip[1]-ctl[1]); l=math.hypot(dx,dy) or 1
        return dx/l,dy/l
    lo,hi='',''
    N=17
    for i in range(N):
        t=.1+.9*i/(N-1); x,y=P(t); tx,ty=T(t); ll=L*.36*math.sin(math.pi*min(1,.16+t*.84))**.7+5
        for s in (-1,1):
            nx,ny=-ty*s,tx*s
            down=ny>0
            dx,dy=tx*.75+nx*.75,ty*.75+ny*.75+(.42 if down else .12)
            l=math.hypot(dx,dy); q=ll*(1 if down else .62)*r.uniform(.88,1.08); ex,ey=x+dx/l*q,y+dy/l*q; w=L*.026
            seg='M%s %sL%s %sL%s %sZ'%tuple(f(v) for v in (x-tx*w,y-ty*w,ex,ey,x+tx*w*1.5,y+ty*w*1.5))
            if down: lo+=seg
            else: hi+=seg
    sp='M%s %sQ%s %s %s %s'%tuple(f(v) for v in (cx,cy,ctl[0],ctl[1],tip[0],tip[1]))
    return [path(lo,cols[0]),path(hi,cols[1]),path(sp,'none','stroke="%s" stroke-width="%s" stroke-linecap="round"'%(cols[2],f(L*.03)))]
def palm(name,seed,lean,W=440,H=760,L=190):
    r=random.Random(seed); bx,by=W/2-lean*.45,H-14; cx,cy=W/2+lean*.4,L*1.12
    b=[shadow(bx,H-10,58,9)]
    C=lambda t:(bx+(cx-bx)*(t**1.7),by+(cy-by)*t); wd=lambda t:17-8*t+9*max(0,1-t*9)
    ts=[i/24 for i in range(25)]
    b.append(poly([(C(t)[0]-wd(t),C(t)[1]) for t in ts]+[(C(t)[0]+wd(t),C(t)[1]) for t in ts[::-1]],'#6b4a30'))
    b.append(poly([(C(t)[0]+wd(t)*.15,C(t)[1]) for t in ts]+[(C(t)[0]+wd(t),C(t)[1]) for t in ts[::-1]],'#a37a4e'))
    d=''
    for i in range(1,27):
        t=i/27; x,y=C(t); w=wd(t); d+='M%s %sQ%s %s %s %s'%tuple(f(v) for v in (x-w,y-2,x,y+5,x+w,y-2))
    b.append(path(d,'none','stroke="#4a3120" stroke-width="2.6"'))
    back=['#1c5232','#256a3a','#1c5232']; mid=['#27743a','#3c9444','#7fbf55']; front=['#35903f','#62b34a','#b4dc6a']
    for a,l,dr in [(-2.42,.92,78),(-.72,.92,78),(-1.9,.84,44),(-1.22,.8,40),(3.0,.84,112),(.14,.84,112)]: b+=frond(cx,cy,a+r.uniform(-.09,.09),L*l,dr*L/190,back,r)
    for a,l,dr in [(-2.8,1.08,104),(-.32,1.08,104),(-2.12,1.0,74),(-.96,.98,70),(2.66,.66,92),(.5,.66,92)]: b+=frond(cx,cy,a+r.uniform(-.09,.09),L*l*r.uniform(.94,1.04),dr*L/190,mid,r)
    for x,y in [(-13,11),(5,17),(15,7)]: b.append('<circle cx="%s" cy="%s" r="10.5" fill="#5a3a20"/><circle cx="%s" cy="%s" r="4" fill="#9a6a3a"/>'%(f(cx+x),f(cy+y),f(cx+x+3),f(cy+y-3)))
    for a,l,dr in [(-1.74,.78,46),(-2.58,.86,84),(-.52,.88,86)]: b+=frond(cx,cy,a+r.uniform(-.06,.06),L*l,dr*L/190,front,r)
    save(name,W,H,b)
palm('palm_a',5,95); palm('palm_b',12,-55,420,640,178)

# ---------- conifer ----------
def pine(name,seed,W=300,H=600,snow=False):
    r=random.Random(seed); cx=W/2; b=[shadow(cx,H-10,W*.3,9),path(limb(cx,H-8,cx,H*.72,14,10),'#46301f'),path(limb(cx+6,H-10,cx+5,H*.74,4,3),'#74533a')]
    n=8
    for i in range(n-1,-1,-1):
        t=i/(n-1); top=H*.015+t*H*.6; h=H*(.16+.12*t); hw=W*(.1+.36*t**.85); m=5+i
        def ragged(x0,x1,yb,k):
            p=[]; 
            for j in range(m*2+1):
                u=j/(m*2); p.append((x0+(x1-x0)*u, yb-(1-abs(2*u-1))*-h*.09+( h*.09 if j%2==0 else -h*.05)*k+r.uniform(-3,3)-abs(2*u-1)*h*.13))
            return p
        yb=top+h
        b.append(poly([(cx,top)]+[(cx+hw*.45,top+h*.52)]+ragged(cx+hw,cx-hw,yb,1)+[(cx-hw*.45,top+h*.52)],'#173d30'))
        b.append(poly([(cx,top)]+[(cx+hw*.42,top+h*.5)]+ragged(cx+hw*.94,cx-hw*.34,yb-h*.13,1),'#25593c'))
        b.append(poly([(cx+2,top+4)]+[(cx+hw*.38,top+h*.48)]+ragged(cx+hw*.84,cx+hw*.2,yb-h*.27,1),'#eef4fa' if snow and i<6 else '#4b8650'))
    save(name,W,H,b)
pine('pine_a',3); pine('pine_b',7,250,560); pine('pine_snow',5,300,600,True)

# ---------- rocks ----------
GREY=['#474a55','#6c707b','#9599a0','#c3c6c8']; RED=['#6d3226','#9c4d33','#c97a4d','#eeb07a']
def rock_a(name,p):
    W,H=320,200; b=[shadow(160,186,150,12)]
    b.append(poly([(12,184),(26,128),(74,72),(128,28),(188,20),(246,62),(292,112),(310,184)],p[1]))
    b.append(poly([(12,184),(26,128),(74,72),(128,28),(112,84),(84,128),(92,184)],p[0]))
    b.append(poly([(128,28),(188,20),(246,62),(196,74),(150,64),(112,84)],p[3]))
    b.append(poly([(246,62),(292,112),(310,184),(236,184),(222,120),(196,74)],p[2]))
    b.append(poly([(112,84),(150,64),(196,74),(222,120),(170,134),(130,120)],p[2],'fill-opacity=".55"'))
    b.append(path('M130 120L118 184M170 134L182 184M222 120L236 184','none','stroke="%s" stroke-width="4" stroke-linejoin="round"'%p[0]))
    b.append(poly([(238,184),(252,154),(284,146),(312,164),(318,186)],p[1])); b.append(poly([(252,154),(284,146),(312,164),(286,164)],p[3]))
    b.append(poly([(2,186),(14,164),(44,158),(66,172),(70,187)],p[0])); b.append(poly([(14,164),(44,158),(66,172),(38,170)],p[2]))
    save(name,W,H,b)
def rock_b(name,p):
    W,H=360,170; b=[shadow(180,157,170,11)]
    b.append(poly([(150,156),(162,92),(204,44),(262,36),(318,74),(346,156)],p[1])); b.append(poly([(150,156),(162,92),(204,44),(198,96),(208,156)],p[0]))
    b.append(poly([(204,44),(262,36),(318,74),(252,78),(198,96)],p[3])); b.append(poly([(318,74),(346,156),(272,156),(252,78)],p[2]))
    b.append(poly([(18,157),(34,104),(82,76),(136,84),(176,122),(184,157)],p[1])); b.append(poly([(18,157),(34,104),(82,76),(74,116),(86,157)],p[0]))
    b.append(poly([(82,76),(136,84),(176,122),(124,112),(74,116)],p[3])); b.append(poly([(176,122),(184,157),(132,157),(124,112)],p[2]))
    b.append(path('M252 78L234 156M124 112L118 157','none','stroke="%s" stroke-width="3.5"'%p[0]))
    save(name,W,H,b)
for n,p in (('grey',GREY),('red',RED)): rock_a('rock_a_'+n,p); rock_b('rock_b_'+n,p)

# ---------- desert ----------
def column(d,w):
    s='stroke-linecap="round" stroke-linejoin="round"'
    o=[path(d,'none','stroke="#1b4a34" stroke-width="%s" %s'%(f(w),s))]
    o.append('<g transform="translate(%s 0)">'%f(w*.09)+path(d,'none','stroke="#2f7146" stroke-width="%s" %s'%(f(w*.74),s))+'</g>')
    o.append('<g transform="translate(%s 0)">'%f(w*.2)+path(d,'none','stroke="#549655" stroke-width="%s" %s'%(f(w*.36),s))+'</g>')
    o.append('<g transform="translate(%s 0)">'%f(w*.29)+path(d,'none','stroke="#9cc56c" stroke-width="%s" %s'%(f(w*.09),s))+'</g>')
    for k,c in ((-.3,'#123527'),(-.13,'#1b4a34'),(.06,'#235c3b')):
        o.append('<g transform="translate(%s 0)">'%f(w*k)+path(d,'none','stroke="%s" stroke-width="%s" stroke-dasharray="%s %s" %s'%(c,f(w*.05),f(w*.34),f(w*.12),s))+'</g>')
    return o
def flower(x,y,c='#fff2dc'): return '<path d="M%s %sl-9-10 7 1 2-9 5 8 7-6-1 10 8 0-9 8z" fill="%s"/>'%(f(x),f(y),c)
W,H=340,640; b=[shadow(170,628,74,10)]
b+=column('M160 330 H70 Q50 330 50 306 V196',44)+column('M180 396 H270 Q292 396 292 372 V232',42)+column('M170 612 V52',70)
b+=[flower(170,20),flower(188,24,'#ffd9e4'),flower(50,176)]; save('saguaro_a',W,H,b)
W,H=300,470; b=[shadow(140,459,66,9)]
b+=column('M134 330 H78 Q62 330 62 312 V262',34)+column('M146 262 H214 Q236 262 236 238 V120',40)+column('M140 446 V52',62); b+=[flower(140,24)]; save('saguaro_b',W,H,b)
W,H=170,340; b=[shadow(85,331,50,8)]+column('M85 316 V46',58)+[flower(85,20,'#ffb3c6')]; save('saguaro_c',W,H,b)
# prickly pear
W,H=260,200; b=[shadow(130,190,96,9)]
def pad(x,y,rx,ry,a,back=False):
    c=('#1f5138','#2f7146') if back else ('#2f7146','#5fa35a')
    s='<g transform="translate(%d %d) rotate(%d)"><ellipse rx="%d" ry="%d" fill="%s"/><ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>'%(x,y,a,rx,ry,c[0],f(rx*.16),f(-ry*.08),f(rx*.72),f(ry*.78),c[1])
    for i in range(-1,2):
        for j in range(-1,2): s+='<circle cx="%s" cy="%s" r="2.2" fill="#dff0b0"/>'%(f(rx*.16+i*rx*.38+(j%2)*4),f(j*ry*.42-ry*.06))
    return s+'</g>'
b+=[pad(84,112,30,42,-24,1),pad(182,108,30,42,26,1),pad(130,142,40,50,0),pad(74,150,30,36,-38),pad(190,148,30,38,40),pad(114,66,28,38,-10),pad(158,72,24,34,18)]
for x,y in [(108,28),(122,30),(168,40),(196,70),(62,76)]: b.append('<ellipse cx="%d" cy="%d" rx="7" ry="10" fill="#d8335c"/><circle cx="%d" cy="%d" r="3" fill="#ff9db0"/>'%(x,y,x+2,y-4))
save('prickly_pear',W,H,b)
# agave
W,H=230,130; b=[shadow(115,122,90,7)]
for c,ws,sc in (('#2c5f56',15,1),('#4d8a78',12,.86),('#93c2a4',5,.8)):
    d=''
    for i in range(11):
        a=math.pi*(1.04+ .92*i/10); L=106*sc*(.86+.14*math.sin(i*2.1)); ex,ey=115+math.cos(a)*L,120+math.sin(a)*L*.98; nx,ny=-math.sin(a)*ws/2,math.cos(a)*ws/2; o=4 if c=='#93c2a4' else 0
        mx,my=115+math.cos(a)*L*.4,120+math.sin(a)*L*.4
        d+='M%s %sQ%s %s %s %sQ%s %s %s %sZ'%tuple(f(v) for v in (115+nx*.6+o,120+ny*.6,mx+nx*1.5+o,my+ny*1.5,ex,ey,mx-nx*1.5+o,my-ny*1.5,115-nx*.6+o,120-ny*.6))
    b.append(path(d,c))
save('agave',W,H,b)
SAGE=['#5b5a3c','#80805a','#a8a676','#d0cb98']
r=random.Random(9); W,H=210,130; b=[shadow(105,121,82,7)]
tw=''
for i in range(13):
    a=math.pi*(1.08+.84*i/12); L=r.uniform(56,84); x,y=105+math.cos(a)*L,118+math.sin(a)*L; tw+=limb(105+math.cos(a)*6,120,x,y,3.4,1.2,r.uniform(-8,8))
b.append(path(tw,'#5d4a34'))
for k,(c,n,s0) in enumerate((('#566246',34,17),('#7c8a5c',34,14),('#a9b57c',26,11),('#d3d8a2',12,8))):
    for i in range(n):
        a=math.pi*r.uniform(1.03,1.97); q=r.uniform(.5,1.0)-k*.05; x=105+math.cos(a)*88*q+k*3; y=112+math.sin(a)*82*q-k*4
        b.append(leafblob(r,x,y,s0*r.uniform(.7,1.1),s0*r.uniform(.5,.8),c,6,.42))
save('scrub',W,H,b)
# mesa
def mesa(name,seed,W,H,prof):
    r=random.Random(seed); b=[]
    talus=[(0,H),(prof[0][0]-W*.03,H*.62)]+[(prof[-1][0]+W*.03,H*.6),(W,H)]
    b.append(poly(talus,'#a85a3c')); b.append(poly([(W*.55,H*.61),(prof[-1][0]+W*.03,H*.6),(W,H),(W*.6,H)],'#c9784c'))
    b.append(poly(prof,'#8a4431'))
    xs=[p[0] for p in prof]; x0,x1=min(xs),max(xs)
    x=x0+8; top=min(p[1] for p in prof)
    def ytop(x):
        for a,c in zip(prof,prof[1:]):
            if min(a[0],c[0])<=x<=max(a[0],c[0]) and a[0]!=c[0]: return a[1]+(c[1]-a[1])*(x-a[0])/(c[0]-a[0])
        return top
    while x<x1-10:
        w=r.uniform(16,40); xe=min(x+w,x1-4); yb=H*.63+r.uniform(-4,10)
        b.append(poly([(x,ytop(x)+3),(xe,ytop(xe)+3),(xe-2,yb),(x+2,yb)],'#d98a57' if x>x0+(x1-x0)*.42 else '#b4603f')); 
        x=xe+r.uniform(5,12)
    for k,c in ((.1,'#f3b981'),(.27,'#7a3a2b'),(.4,'#eaa06a')):
        d='M%s %s'%(f(x0+4),f(top+(H*.63-top)*k)); xx=x0+4
        while xx<x1-6: xx=min(xx+40,x1-4); d+='L%s %s'%(f(xx),f(max(ytop(xx)+3,top+(H*.63-top)*k+r.uniform(-2,2))))
        b.append(path(d,'none','stroke="%s" stroke-width="5" stroke-opacity=".7"'%c))
    save(name,W,H,b)
mesa('mesa_a',4,900,360,[(150,226),(168,60),(200,44),(520,40),(560,58),(640,62),(668,100),(742,108),(760,224)])
mesa('mesa_b',6,520,400,[(170,250),(182,40),(208,26),(306,24),(336,44),(350,248)])

# ---------- groves: baked clumps, so distance costs one draw instead of six ----------
def grove(name,W,H,items):
    b=[]
    for n,x,s in items:
        w,h,body=BODY[n]; b.append('<g transform="translate(%s %s) scale(%s)">'%(f(x),f(H-h*s),f(s) if s>=1 else '%.3f'%s)); b+=body; b.append('</g>')
    save(name,W,H,b)
grove('grove_coast',1100,520,[('palm_a',60,.62),('tree_a',250,.86),('tree_a',620,.92),('palm_b',480,.76),('tree_b',420,.8),('tree_b',0,.72),('tree_b',770,.76),('bush_a',300,.6),('bush_a',640,.62),('bush_flower',160,.55),('bush_a',880,.6)])
grove('grove_pine',1000,560,[('pine_b',60,.8),('pine_a',200,.9),('pine_b',400,.98),('pine_a',560,.82),('pine_b',760,.9),('pine_a',120,.6),('pine_b',330,.62),('pine_a',660,.6),('pine_b',480,.5),('bush_a',20,.5),('bush_a',820,.5)])
grove('grove_desert',1000,420,[('saguaro_a',120,.64),('saguaro_b',420,.7),('saguaro_c',690,.8),('scrub',40,.8),('scrub',330,.9),('rock_b_red',520,.6),('scrub',760,.8),('prickly_pear',250,.5),('agave',640,.5)])

B,Lc,D,DD,ST='#d81f1f','#ff6a55','#9c1216','#5f0a10','#fefefe'   # livery slots, see SpriteCatalog.LIVERY_SLOTS
save('shadow',128,40,['<ellipse cx="64" cy="20" rx="62" ry="18" fill="#000" fill-opacity=".16"/><ellipse cx="64" cy="20" rx="48" ry="13" fill="#000" fill-opacity=".16"/>'])
