"""Cars, props, skies and skylines for every stage."""
import math, random
from kit import *
CY,MG,PK,VI,OR,YE,MI='#25f4ee','#ff2bd6','#ff4f9a','#7a3cff','#ff8a2a','#ffe14d','#5dffb0'
def rect(x,y,w,h,c,rx=0,e=''): return '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" %s/>'%(f(x),f(y),f(w),f(h),f(rx),c,e)
def line(d,c,w,e=''): return path(d,'none','stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round" %s'%(c,f(w),e))
def circ(x,y,r,c,e=''): return '<circle cx="%s" cy="%s" r="%s" fill="%s" %s/>'%(f(x),f(y),f(r),c,e)
def grad(i,stops,x2=0,y2=1): return '<defs><linearGradient id="%s" x1="0" y1="0" x2="%s" y2="%s">%s</linearGradient></defs>'%(i,x2,y2,''.join('<stop offset="%s" stop-color="%s"/>'%(o,c) for o,c in stops))
def neon(d,c,w): return line(d,c,w*2.6,'stroke-opacity=".28"')+line(d,c,w)+line(d,'#ffffff',w*.34,'stroke-opacity=".85"')

# ---------------- suns ----------------
def sun(name,top,mid,bot,bars):
    S=600; b=[grad('g',[(0,top),(.55,mid),(1,bot)])]
    ys=[0]; y=300; hs=[]
    if bars:
        for i in range(7): hs.append((y-34,9+i*4.6)); y+=46
    prev=0; R=296
    def seg(y0,y1):
        y0=max(y0,4); y1=min(y1,596)
        if y1<=y0: return ''
        x0=math.sqrt(max(0,R*R-(y0-300)**2)); x1=math.sqrt(max(0,R*R-(y1-300)**2)); big=0
        return 'M%s %sA%d %d 0 0 1 %s %sL%s %sA%d %d 0 0 1 %s %sZ'%(f(300+x0),f(y0),R,R,f(300+x1),f(y1),f(300-x1),f(y1),R,R,f(300-x0),f(y0))
    d=''
    for (yy,h) in hs: d+=seg(prev,yy); prev=yy+h
    d+=seg(prev,600)
    b.append(path(d,'url(#g)')); save(name,S,S,b)
sun('sun_synth','#ffe24a','#ff7a3c','#ff1f8f',1); sun('sun_pink','#ffb84a','#ff4f8a','#d020c8',1)
sun('sun_day','#fffef0','#fff3b0','#ffe27a',0); sun('sun_blood','#ff7a2a','#ff2a3c','#a0104a',1); sun('sun_ice','#ffffff','#ffd0f0','#ff8fd0',0); sun('sun_vapor','#ffe49a','#ff9ab8','#ff5fb0',1)

# ---------------- cars. extra slots: SKYA / SKYB are reflected from the stage palette ----------------
SA,SB='#a0b0c1','#c1b0a0'
LAMP,LAMPH='#ff2436','#ffd0a8'
def tyre2(xs,y0,w):
    o=''
    for x in xs:
        o+=rect(x,y0,w,296-y0,'#0c0d14',10)+rect(x+w*.12,y0+6,w*.1,296-y0-10,'#262a3a')+rect(x+w*.45,y0+6,w*.1,296-y0-10,'#262a3a')+rect(x+w*.78,y0+6,w*.1,296-y0-10,'#262a3a')
    return o
def plate(cx,y,w=84,h=30): 
    return rect(cx-w/2,y,w,h,'#151722',4)+rect(cx-w/2+4,y+3,w-8,h-6,'#ffe9a8',3)+line('M%s %sH%s'%(f(cx-w/2+14),f(y+h/2),f(cx+w/2-12)),'#3a2c4a',h*.32,'stroke-dasharray="1 13"')
def arrow_car():
    """Louvred mid-engine wedge: full-width light bar, black tail, flying buttresses."""
    b=[tyre2((24,404),196,92), path('M84 214H436L424 272H96Z','#0d0e16')]
    b.append(line('M150 232V268M205 232V270M260 232V270M315 232V270M370 232V268','#2a2e42',6))
    # greenhouse + buttresses
    b.append(path('M196 22H324L402 116H118Z',D)); b.append(path('M196 22H324L330 32H190Z',SA)); b.append(path('M210 34H310L352 108H168Z','#0a0c18'))
    for i in range(6):
        t=i/5; y=40+t*62; x0=206-t*36; x1=314+t*36
        b.append(path('M%s %sH%sL%s %sH%sZ'%(f(x0),f(y),f(x1),f(x1+3),f(y+6.5),f(x0-3)),DD)); b.append(rect(x0,y,x1-x0,2.6,SA))
    b.append(path('M324 22L402 116H360L310 34Z',B)); b.append(path('M196 22L118 116H160L210 34Z',DD))
    # deck and haunches
    b.append(path('M8 150L30 122L128 106H392L490 122L512 150V206L496 226H24L8 206Z',B))
    b.append(path('M8 150L30 122L128 106H392L490 122L512 150L494 140L400 126H120L26 140Z',Lc))
    b.append(path('M128 106H392L400 114H120Z',SA)); b.append(path('M392 106L490 122L498 132L396 114Z',SA))
    b.append(path('M8 150L26 140L34 150V226H24L8 206Z',D)); b.append(path('M34 150H500L506 158H34Z',D))
    # tail: black panel, one long bar
    b.append(path('M36 152H484L476 200H44Z','#08090f'))
    b.append(path('M46 158H198L194 192H52Z','#8c0a1c')); b.append(path('M474 158H322L326 192H468Z','#8c0a1c'))
    for k in range(5):
        for s in (0,1):
            x=(54+k*28) if s==0 else (328+k*28)
            b.append(rect(x,161,24,13,LAMP,2)); b.append(rect(x,177,24,12,LAMP if k%4 else '#ffa024',2)); b.append(rect(x+5,163,13,5,LAMPH,1))
    b.append(rect(200,172,120,6,LAMP,2)); b.append(plate(260,182,76,26))
    b.append(path('M8 206L24 226H496L512 206V214L498 238H22L8 214Z',D)); b.append(path('M260 208H506L500 214H260Z',SB))
    for x in (112,140,380,408): b.append(circ(x,246,12,'#d8deea')+circ(x,247,8,'#07070c'))
    b.append(path('M56 90H70V122H56ZM450 90H464V122H450Z',DD)); b.append(path('M26 74H494L500 92H20Z',B)); b.append(path('M26 74H494L496 80H24Z',SA)); b.append(path('M20 92H500L498 97H22Z',DD))
    b.append(path('M238 106H250L247 152H232ZM270 106H282L288 152H273Z',ST))
    return b
def spyder():
    """Open two-seater, long flat deck, two occupants, hair in the wind."""
    b=[tyre2((26,408),200,86),path('M80 214H440L430 268H90Z','#0d0e16')]
    b.append(path('M150 60L168 34H352L370 60L380 112H140Z','#1b1430'))              # windscreen frame + cabin
    b.append(line('M144 108L170 36H350L376 108',SA,7)); b.append(path('M176 44H344L352 78H168Z','#3a2a60')); b.append(path('M286 44H330L344 78H304Z',SB,'fill-opacity=".7"'))
    # occupants
    b.append(path('M166 112Q168 82 200 80Q232 82 236 112Z','#f4f4ff')); b.append(path('M284 112Q288 84 318 82Q350 84 354 112Z','#ff5fa8'))
    b.append(path('M182 60Q180 38 201 36Q223 38 221 62Q220 80 201 82Q183 80 182 60Z','#4a2618')); b.append(path('M188 42Q200 32 216 44L212 50Q200 42 190 50Z','#8a4a2a'))
    b.append(path('M298 58Q296 36 319 34Q342 36 340 58Q360 62 378 54Q368 72 344 76Q350 84 372 82Q350 98 322 88Q298 84 298 58Z','#ffc93c')); b.append(path('M304 42Q318 30 336 44Q352 54 366 56Q346 64 334 56Q320 44 306 52Z','#fff0a0'))
    b.append(rect(170,92,62,22,'#100c1c',8)+rect(288,92,62,22,'#100c1c',8))
    b.append(path('M10 152Q14 122 60 114L140 106H380L460 114Q506 122 510 152V208L494 228H26L10 208Z',B))
    b.append(path('M10 152Q14 122 60 114L140 106H380L460 114Q506 122 510 152Q470 132 390 128H130Q50 132 10 152Z',Lc)); b.append(path('M140 106H380L460 114Q486 118 498 130Q450 118 380 114H140Q80 118 40 124Q50 116 60 114Z',SA))
    b.append(path('M10 152Q20 146 34 142V228H26L10 208Z',D)); b.append(path('M226 106H256L254 154H219ZM268 106H280L281 154H267Z',ST)); b.append(rect(34,154,452,46,'#08090f',6))
    for i in range(5): b.append(rect(170,159+i*8.4,180,3.6,'#2a2e42'))
    for x in (42,358):
        b.append(rect(x,159,120,36,'#8c0a1c',4)); b.append(rect(x+(4 if x<200 else 40),163,76,28,LAMP,3)); b.append(rect(x+(84 if x<200 else 4),163,32,28,'#ffa024',3)); b.append(rect(x+(12 if x<200 else 60),167,40,8,LAMPH,2))
    b.append(path('M10 208L26 228H494L510 208V216L496 238H24L10 216Z',D)); b.append(path('M260 208H506L500 214H260Z',SB)); b.append(plate(260,204,84,28))
    for x in (130,160,360,390): b.append(circ(x,250,12,'#d8deea')+circ(x,251,8,'#07070c'))
    b.append(path('M112 72L146 78L142 98L112 92ZM408 72L374 78L378 98L408 92Z',B)); b.append(path('M374 78L408 72V80L376 85Z',SA))
    return b
def gt():
    """Fastback GT: ducktail, twin round lamps, deep window with sunset reflection."""
    b=[tyre2((28,402),202,90),path('M78 218H442L432 268H88Z','#0d0e16')]
    b.append(path('M178 18H342Q360 20 370 34L420 118H100L150 34Q160 20 178 18Z',B)); b.append(path('M178 18H342Q360 20 370 34L374 40H146L150 34Q160 20 178 18Z',SA)); b.append(path('M150 34L100 118H132L170 44Z',D))
    b.append(path('M178 44H342L384 112H136Z','#0a0c18')); b.append(path('M178 44H342L356 66H164Z','#2c2358')); b.append(path('M164 66H356L366 82H154Z',SB,'fill-opacity=".55"')); b.append(path('M300 44H326L364 112H330Z',SA,'fill-opacity=".5"'))
    b.append(path('M12 146Q18 124 58 116L110 110H410L462 116Q502 124 508 146V210L492 230H28L12 210Z',B)); b.append(path('M84 104H436L470 124Q440 118 410 118H110Q80 118 50 124Z',Lc)); b.append(path('M84 104H436L444 109H76Z',SA))
    b.append(path('M12 146Q18 130 40 122L36 230H28L12 210Z',D)); b.append(path('M42 140H478L470 200H50Z','#08090f'))
    for x in (92,152,368,428): b.append(circ(x,170,27,'#c9d2e4')+circ(x,170,23,'#8c0a1c')+circ(x,170,18,LAMP)+circ(x+5,164,7,LAMPH))
    b.append(plate(260,152,96,34)); b.append(path('M12 210L28 230H492L508 210V218L494 240H26L12 218Z','#b8c2d8')); b.append(path('M20 212H500L496 218H24Z','#ffffff'))
    for x in (226,254,282): b.append(circ(x+6,254,12,'#d8deea')+circ(x+6,255,8,'#07070c'))
    b.append(path('M190 18H214V44H190ZM224 18H232V44H224Z',ST)); b.append(path('M186 110H216L212 140H180ZM226 110H236L234 140H223Z',ST))
    return b
save('car_arrow',520,300,arrow_car()); save('car_spyder',520,300,spyder()); save('car_gt',520,300,gt())
def van2():
    b=[rect(60,300,74,92,'#0c0d14',10)+rect(326,300,74,92,'#0c0d14',10)]
    b.append(path('M42 60Q46 18 92 14H368Q414 18 418 60L434 326L420 352H40L26 326Z',B)); b.append(path('M42 60Q46 18 92 14H130Q92 24 88 70L74 352H40L26 326Z',D)); b.append(path('M92 14H368Q400 17 412 38Q380 27 340 27H120Q80 27 48 38Q60 17 92 14Z',SA))
    b.append(path('M30 206L230 262L432 180V226L230 308L28 252Z',PK)); b.append(path('M30 226L230 282L432 200V210L230 294L29 238Z',YE))
    b.append(rect(84,58,292,100,'#0a0c18',12)); b.append(path('M90 62H370L374 96H86Z','#2c2358')); b.append(path('M86 96H374V112H86Z',SB,'fill-opacity=".55"')); b.append(line('M230 58V330',DD,5))
    for x in (36,382): b.append(rect(x,176,42,96,'#8c0a1c',6)+rect(x+6,182,30,48,LAMP,4)+rect(x+6,238,30,28,'#ffa024',4)+rect(x+10,186,16,12,LAMPH,2))
    b.append(rect(18,314,424,30,'#b8c2d8',8)+rect(22,315,416,9,'#ffffff',4)+plate(230,274,84,32)); return b
save('car_van',460,400,van2())
def sedan():
    """Plain three-box saloon: traffic only, so it never reads as a racer."""
    b=[tyre2((44,392),214,84),path('M80 232H440V258Q440 268 430 268H90Q80 268 80 258Z','#0d0e16')]
    b.append(path('M150 26Q154 14 170 12H350Q366 14 370 26L402 116H118Z',B)); b.append(path('M150 26Q154 14 170 12H350Q366 14 370 26L372 32H148Z',SA)); b.append(path('M150 26L118 116H146L170 34Z',D))
    b.append(path('M172 38H348L376 108H144Z','#0a0c18')); b.append(path('M172 38H348L354 54H166Z','#2c2358')); b.append(path('M160 72H362L368 88H152Z',SB,'fill-opacity=".5"'))
    b.append(path('M28 134Q30 116 52 114L104 110H416L468 114Q490 116 492 134V216L482 234H38L28 216Z',B)); b.append(path('M52 114L104 110H416L468 114Q486 116 490 128H30Q34 116 52 114Z',Lc)); b.append(path('M104 110H416L424 114H96Z',SA)); b.append(path('M28 134Q30 126 44 124V234H38L28 216Z',D))
    for x in (44,384):
        b.append(rect(x,142,92,40,'#8c0a1c',5)+rect(x+(4 if x<200 else 34),146,54,32,LAMP,3)+rect(x+(62 if x<200 else 4),146,26,32,'#ffa024',3)+rect(x+(10 if x<200 else 54),150,26,8,LAMPH,2))
    b.append(rect(146,146,228,32,DD,4)); b.append(plate(260,148,88,28)); b.append(rect(20,206,480,24,'#b8c2d8',7)+rect(24,207,472,8,'#ffffff',4)); b.append(circ(150,256,10,'#d8deea')+circ(150,257,6,'#07070c')); return b
save('car_sedan',520,300,sedan())

# ---------------- city ----------------
def sign(name,W,H,pc,ec,inner,posts=True):
    b=[]
    if posts: b+=[rect(W*.2,H*.55,12,H*.45,'#2a2148'),rect(W*.8-12,H*.55,12,H*.45,'#2a2148'),rect(W*.8-4,H*.55,4,H*.45,SA)]
    b+=[rect(8,8,W-16,H*.6,'#120a2a',10,'stroke="%s" stroke-width="3"'%ec),neon('M20 20H%sV%sH20Z'%(f(W-20),f(H*.6-4)),ec,5)]+inner(W,H*.6+8); save(name,W,H,b)
chev=lambda c1,c2: (lambda W,H:[neon('M%s %sL%s %sL%s %s'%(f(W*(.2+k*.2)),f(H*.26),f(W*(.34+k*.2)),f(H*.5),f(W*(.2+k*.2)),f(H*.74)),c1 if k%2==0 else c2,9) for k in range(3)])
sign('sign_chevron',360,300,PK,MG,chev(CY,YE))
sign('sign_palm',360,320,PK,CY,lambda W,H:[circ(W*.5,H*.46,H*.27,PK)]+[rect(W*.25,H*(.5+.07*i),W*.5,3+i*1.6,'#120a2a') for i in range(4)]+[neon('M%s %sQ%s %s %s %s'%tuple(f(v) for v in (W*.68,H*.82,W*.7,H*.55,W*.64,H*.34)),YE,4)]+[neon('M%s %sq%s %s %s %s'%tuple(f(v) for v in (W*.64,H*.34,dx*.5,-18,dx,dy)),MI,4) for dx,dy in ((-46,16),(-30,-12),(30,-14),(46,14),(-38,34),(40,34))])
def lamp(name,glow,c):
    W,H=400,760; b=['<g transform="translate(0 60)">']
    b.append('<defs><radialGradient id="h" cx="238" cy="86" r="160" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="%s" stop-opacity=".95"/><stop offset=".3" stop-color="%s" stop-opacity=".5"/><stop offset="1" stop-color="%s" stop-opacity="0"/></radialGradient></defs>'%(c,glow,glow)); b.append(circ(238,86,160,'url(#h)'))
    b+=[rect(70,90,16,600,'#241a48'),rect(80,90,5,600,SA),line('M78 96Q80 62 120 62H222','#3a2c6a',12),rect(196,58,84,18,'#3a2c6a',6),rect(202,74,72,13,c,5),'<ellipse cx="78" cy="690" rx="30" ry="7" fill="#05030f" fill-opacity=".5"/>','</g>']
    save(name,W,H,b)
lamp('lamp_violet','#7a3cff','#f4d8ff'); lamp('lamp_cyan','#10d8ee','#c8ffff')

# ---------------- night road ----------------
W,H=300,820; b=['<ellipse cx="150" cy="810" rx="32" ry="7" fill="#05030f" fill-opacity=".5"/>',path('M142 40H158L162 812H138Z','#2a2148'),path('M152 40H158L162 812H154Z','#5a4a9a'),rect(30,96,240,12,'#2a2148'),rect(60,150,180,10,'#2a2148'),line('M100 104L150 170L200 104','#2a2148',7)]
b+=[rect(x,78,10,20,'#7ac8ff',3) for x in (40,88,202,250)]+[rect(30,96,240,4,'#5a4a9a')]; save('pole',W,H,b)
b=[rect(24,24,32,130,'#efe8ff',5),rect(44,24,12,130,'#b8a8e8',5),rect(24,42,32,26,'#ff2436',2),rect(29,46,14,10,'#ffd0c0',2),'<ellipse cx="40" cy="154" rx="28" ry="5" fill="#05030f" fill-opacity=".5"/>']; save('marker',80,160,b)

# ---------------- vapor ruins / jungle ----------------
MAR=['#6a5a9a','#a89ac8','#e0d4f0','#fff8ff']
def column(name,H,broken):
    W=220; b=['<ellipse cx="110" cy="%d" rx="96" ry="11" fill="#0a1420" fill-opacity=".28"/>'%(H-10)]; t=70
    if broken: b.append(path('M52 %dL66 96L88 124L108 78L132 112L150 88L168 120V%dH52Z'%(H-60,H-60),MAR[1])); t=112
    else: b.append(rect(50,t,120,H-t-58,MAR[1]))
    for i in range(6):
        x=54+i*20; b.append(rect(x,t+20,7,H-t-84,MAR[0] if i<4 else MAR[1])); b.append(rect(x+8,t+20,8,H-t-84,MAR[1] if i<2 else (MAR[2] if i<4 else MAR[3])))
    b+=[rect(36,H-60,148,18,MAR[2],7),rect(120,H-60,64,18,MAR[3],7),rect(22,H-42,176,32,MAR[1]),rect(118,H-42,80,32,MAR[2]),rect(22,H-42,176,6,MAR[3])]
    if not broken:
        b+=[path('M50 88Q30 84 28 62Q30 44 50 46H170Q190 44 192 62Q190 84 170 88Z',MAR[2]),circ(44,64,16,MAR[1]),circ(44,64,7,MAR[0]),circ(176,64,16,MAR[3]),circ(176,64,7,MAR[1]),rect(24,18,172,28,MAR[2]),rect(112,18,84,28,MAR[3])]
    b.append(line('M60 %dQ90 %d 78 %dQ120 %d 100 %d'%(H-60,H-130,H-190,H-240,H-300),'#1fae8a',7)); 
    for k in range(7): b.append('<ellipse cx="%d" cy="%d" rx="13" ry="7" transform="rotate(%d %d %d)" fill="%s"/>'%(66+(k*17)%46,H-86-k*32,(-30 if k%2 else 30),66+(k*17)%46,H-86-k*32,'#3fe0a0' if k%2 else '#17866e'))
    save(name,W,H,b)
column('column_a',620,False); column('column_b',400,True)
def arch():
    W,H=620,560; b=['<ellipse cx="310" cy="548" rx="290" ry="11" fill="#0a1420" fill-opacity=".25"/>']
    b.append(path('M20 546V60H600V546H450V290A140 140 0 0 0 170 290V546Z',MAR[1])); b.append(path('M450 546V290A140 140 0 0 0 310 150V60H600V546Z',MAR[2])); b.append(path('M170 546V290A140 140 0 0 1 310 150V170A120 120 0 0 0 190 290V546Z',MAR[0]))
    b+=[rect(4,28,612,36,MAR[2]),rect(330,28,286,36,MAR[3]),rect(4,64,612,8,MAR[0])]+[line('M%d 110V270M%d 330V540'%(x,x),MAR[0],5,'stroke-opacity=".6"') for x in (60,120,500,560)]
    save('arch_ruin',W,H,b)
arch()
def monstera(name,seed,pal,W=300,H=240):
    r=random.Random(seed); b=[shadow(W/2,H-8,W*.34,8)]
    for k in range(11):
        a=math.pi*(1.05+.9*((k*7)%11)/10); L=r.uniform(.55,.95)*H*.7; x,y=W/2+math.cos(a)*L*.86,H-14+math.sin(a)*L; s=r.uniform(.8,1.15)*38; rot=math.degrees(a)+90
        c=pal[min(2,k//4)]; b.append(line('M%s %sQ%s %s %s %s'%tuple(f(v) for v in (W/2,H-12,W/2+math.cos(a)*L*.4,H-14+math.sin(a)*L*.75,x,y)),pal[0],5))
        leaf='M0 %s'%f(s)
        for sg in (1,-1):
            pts=[(.75,.62),(.38,.42),(.98,.2),(.42,.05),(.95,-.28),(.38,-.32),(.62,-.72),(0,-1.1)]
            if sg==-1: pts=pts[::-1][1:]
            for (u,v) in pts: leaf+='L%s %s'%(f(u*s*sg),f(v*s))
        b.append('<g transform="translate(%s %s) rotate(%s)">'%(f(x),f(y),f(rot))+path(leaf+'Z',c)+line('M0 %sV%s'%(f(s*.9),f(-s*.9)),pal[3],3)+'</g>')
    save(name,W,H,b)
monstera('monstera_teal',2,['#0c5a5e','#12857c','#25b894','#a0ffd0']); monstera('monstera_pink',5,['#8a1a6a','#d0308a','#ff5fa8','#ffc0dc'])

# ---------------- crystals ----------------
def crystal(name,p,W=260,H=340):
    b=[shadow(W/2,H-10,W*.42,9)]
    for (x,w,h,l) in ((60,58,170,-24),(196,60,200,26),(126,84,310,4)):
        t=(x+l,H-12-h); m=h*.24
        b.append(poly([(x-w/2,H-12),(x-w/2+l*.6,t[1]+m),t,(x+l*.6,t[1]+m*1.25),(x,H-12)],p[1])); b.append(poly([(x,H-12),(x+l*.6,t[1]+m*1.25),t,(x+w/2+l*.6,t[1]+m),(x+w/2,H-12)],p[2])); b.append(poly([(x-w/2+l*.6,t[1]+m),t,(x+l*.6,t[1]+m*1.25)],p[3])); b.append(poly([(x-w/2,H-12),(x-w/2+l*.6,t[1]+m),(x-w/2+l*.6+w*.16,t[1]+m*1.1),(x-w/2+w*.2,H-12)],p[0]))
    save(name,W,H,b)
crystal('crystal_ice',['#4a5ac8','#6a9aee','#a8e4ff','#ffffff']); crystal('crystal_pink',['#7a1a9a','#d03ac8','#ff7ad8','#ffe0ff'])

# ---------------- halloween ----------------
def dtree(name,seed,W=420,H=620):
    r=random.Random(seed); d=''
    def br(x,y,a,L,w,dep):
        nonlocal d
        ex,ey=x+math.cos(a)*L,y+math.sin(a)*L; d+=limb(x,y,ex,ey,w,w*.6,r.uniform(-L*.18,L*.18))
        if dep==0: return
        for k in range(2 if dep<3 else 3): br(ex,ey,a+r.uniform(-.95,.95),L*r.uniform(.55,.78),w*.58,dep-1)
    br(W/2,H-12,-1.55,H*.25,24,4)
    b=[shadow(W/2,H-10,90,9),path(d,'#1c1030'),path('M%d %dQ%d %d %d %dH%dQ%d %d %d %dZ'%(W/2-24,H-60,W/2-30,H-20,W/2-66,H-8,W/2+70,W/2+30,H-20,W/2+22,H-60),'#1c1030')]
    save(name,W,H,b)
dtree('dead_a',4); dtree('dead_b',11)
def pumpkin(name):
    W,H=260,220; b=[circ(130,130,120,'#ff8a1a','fill-opacity=".12"'),shadow(130,206,100,10)]
    for x,rx,c in ((56,46,'#b8380a'),(204,46,'#e8620e'),(88,52,'#d84a0a'),(172,52,'#f07a18'),(130,54,'#ff8a1e')): b.append('<ellipse cx="%d" cy="136" rx="%d" ry="70" fill="%s"/>'%(x,rx,c))
    b+=[path('M118 70Q116 34 150 24L160 38Q140 48 142 72Z','#3f7a2a'),path('M66 124L92 88L112 128ZM194 124L168 88L148 128ZM120 146L130 130L140 146Z','#fff06a'),path('M54 148L78 156L90 148L106 162L124 154L138 164L154 152L172 160L206 146Q190 194 130 196Q72 194 54 148Z','#fff06a'),path('M70 160Q130 186 190 160Q174 188 130 190Q88 188 70 160Z','#ffb020')]
    save(name,W,H,b)
pumpkin('pumpkin_neon')
b=[shadow(90,188,78,8),path('M22 188V78Q24 16 90 14Q156 16 158 78V188Z','#4a4270'),path('M104 15Q156 20 158 78V188H118V78Q118 36 104 15Z','#8a7ab8'),path('M84 52H98V74H118V88H98V130H84V88H64V74H84Z','#241a40'),path('M10 188Q40 168 60 186Q90 170 120 187Q150 172 172 188Z','#1f6a3a')]; save('grave',180,200,b)
def house():
    W,H=900,760; K='#150a26'; b=[path('M0 760Q200 560 330 540H620Q760 560 900 760Z','#1c0f30')]
    b.append(path('M300 545V300H280L370 190L460 300H470V240H450L510 90L570 240H556V330H640L600 260H690L660 330V545Z',K)); b.append(rect(372,140,22,70,K)); b.append(line('M510 90V50M496 62H524',K,6)); b.append(path('M560 330L610 262H680L720 330Z',K)); b.append(rect(600,330,90,215,K))
    for x,y,w,h in ((340,330,34,54),(394,330,34,54),(496,270,30,56),(340,430,34,54),(622,360,40,56),(622,450,40,40)): b.append(path('M%d %dV%dQ%d %d %d %dV%dZ'%(x,y+h,y+12,x+w/2,y-10,x+w,y+12,y+h),'#ffd84a')); b.append(line('M%s %dV%dM%d %dH%d'%(f(x+w/2),y,y+h,x,y+h*.55,x+w),K,4))
    b.append(path('M440 545V470Q465 440 490 470V545Z','#ff8a1e'))
    for x,y,s in ((180,170,1),(700,120,1.3),(760,220,.8),(250,80,.7)): b.append('<g transform="translate(%d %d) scale(%s)">'%(x,y,s)+path('M0 0Q-14 -16 -40 -10Q-30 0 -32 12Q-18 4 -6 14L0 8L6 14Q18 4 32 12Q30 0 40 -10Q14 -16 0 0Z',K)+'</g>')
    save('haunted',W,H,b)
house()

# ---------------- candy ----------------
def lolly(name,c1,c2,stick):
    W,H=300,680; b=[shadow(150,668,44,8),rect(140,280,20,388,'#ffffff',8),rect(152,280,8,388,'#d8c0f0',4)]
    b.append(circ(150,152,144,c2)); 
    for i in range(8):
        a=i*math.pi/4; P=lambda t,o:(150+math.cos(a+o+t*1.7)*144*t,152+math.sin(a+o+t*1.7)*144*t)
        pts=[P(t/12,0) for t in range(13)]+[P(1,q*.39/3) for q in range(1,4)]+[P(t/12,.39) for t in range(12,-1,-1)]; b.append(poly(pts,c1))
    b+=[line('M58 92Q84 36 146 28','#ffffff',15,'stroke-opacity=".8"'),circ(48,122,8,'#ffffff','fill-opacity=".8"'),circ(150,152,144,'none','stroke="%s" stroke-width="8"'%stick)]; save(name,W,H,b)
lolly('lolly_pink','#ff4fa0','#fff0fa','#d02a8a'); lolly('lolly_mint','#22d8c0','#f4fffa','#1498a0'); lolly('lolly_lemon','#ffc42a','#fff8d8','#ff8a3a')
W,H=260,640; b=[shadow(76,630,40,8),line('M76 616V160Q78 60 156 58Q226 62 228 150','#ffffff',50),line('M76 616V160Q78 60 156 58Q226 62 228 150','#ff3f7f',50,'stroke-dasharray="34 42"'.replace('stroke-dasharray','data-x')) if False else '']
C=[(76,616-i*38) for i in range(13)]
d=''.join('M%d %dL%d %dV%dL%d %dZ'%(51,y,101,y-26,y-46,51,y-20) for x,y in C if y>190); b.append(path(d,'#ff3f7f')); b.append(path('M58 118Q70 84 92 62L124 92Q108 106 100 130ZM134 36Q160 30 184 38L172 86Q158 82 146 86ZM212 62Q240 90 250 122L204 130Q200 114 188 100Z','#ff3f7f')); b.append(line('M90 610V166Q92 84 156 74','#ffffff',7,'stroke-opacity=".7"')); save('cane',W,H,[x for x in b if x])
def gum(name,p):
    W,H=240,220; b=[shadow(120,208,96,9),path('M20 204Q14 160 34 104Q58 16 120 14Q182 16 206 104Q226 160 220 204Z',p[1]),path('M20 204Q14 160 34 104Q50 46 82 26Q58 90 62 204Z',p[0]),path('M128 22Q180 26 196 104Q206 150 204 190Q170 180 164 116Q158 50 128 22Z',p[2])]
    r=random.Random(3)
    for _ in range(46): b.append(rect(r.uniform(40,196),r.uniform(60,196),5,5,'#ffffff',1,'fill-opacity=".8"'))
    save(name,W,H,b)
gum('gum_mint',['#12a890','#3fe0c0','#a8ffe4']); gum('gum_grape',['#7a3cc8','#b06aff','#e0b8ff']); gum('gum_peach',['#e85a3a','#ff8f6a','#ffd0a8'])
W,H=700,600; b=[shadow(350,588,300,12),path('M30 590V330A320 310 0 0 1 670 330V590H500V340A150 150 0 0 0 200 340V590Z','#e8a05a'),path('M44 560V330A306 296 0 0 1 656 330V540Q630 570 610 530Q590 500 566 536Q540 570 516 520V340A166 166 0 0 0 184 340V530Q160 566 138 526Q116 500 92 540Q64 580 44 560Z','#ff6fb8'),line('M80 330A270 262 0 0 1 350 66','#ffc0e4',18)]
r=random.Random(8)
for i in range(44):
    a=math.pi+r.random()*math.pi; q=r.uniform(196,282); x,y=350+math.cos(a)*q,334+math.sin(a)*q; t=r.random()*180; b.append('<rect x="-13" y="-4" width="26" height="8" rx="4" transform="translate(%s %s) rotate(%s)" fill="%s"/>'%(f(x),f(y),f(t),r.choice(['#ffffff',CY,YE,'#7a3cff',MI])))
save('donut_arch',W,H,b)

# ---------------- coast / miami ----------------
def deco(name,base,sh,trim,ne):
    W,H=520,640; b=[rect(20,170,480,466,sh),rect(20,170,330,466,base),rect(180,60,150,576,base),rect(290,60,40,576,sh),path('M200 60V28H310V60Z',trim),rect(236,-2,38,34,trim)]
    for y in range(210,600,78):
        b+=[rect(40,y,122,40,'#1c1440',3),rect(40,y,122,16,ne,3,'fill-opacity=".75"'),rect(352,y,130,40,'#1c1440',3),rect(352,y,130,16,'#ffd48a',3,'fill-opacity=".85"'),rect(28,y+48,146,8,trim),rect(342,y+48,150,8,trim)]
    b+=[neon('M214 84V470M255 84V470M296 84V470',ne,6),neon('M24 170H176M334 170H496',MG,6),rect(196,500,118,136,'#1c1440',4),rect(206,512,46,124,'#ffd48a',2),rect(258,512,46,124,'#ffb060',2),rect(150,486,210,14,trim)]
    save(name,W,H,b)
deco('deco_pink','#ffb0c8','#c86aa8','#fff0e0',CY); deco('deco_mint','#a0f0dc','#5aa8b8','#fff0e0',PK); deco('deco_lemon','#ffe4a0','#e8a06a','#ffffff',CY)
def parasol(name,a,c):
    W,H=280,260; b=[shadow(140,250,96,8),line('M140 60V246','#ffffff',7),path('M14 118Q30 24 140 18Q250 24 266 118Q236 98 204 118Q172 98 140 118Q108 98 76 118Q46 98 14 118Z',a),path('M76 118Q82 44 140 18Q198 44 204 118Q172 98 140 118Q108 98 76 118Z',c),path('M140 18Q160 60 140 118Q108 98 108 110Q112 50 140 18Z',a),path('M168 232L252 206L262 214L250 246H242L246 226L186 246H176Z',c)]; save(name,W,H,b)
parasol('parasol_pink','#ff4f8a','#fff4f0'); parasol('parasol_teal','#12b8b8','#fff06a')
W,H=300,360; b=[path('M150 20V290','none','stroke="#fff" stroke-width="7"'),path('M160 24Q270 170 266 276H160Z','#ffffff'),path('M160 24Q230 180 222 276H160Z','#ffd0e0'),path('M140 60Q60 190 44 276H140Z','#ff5f9a'),path('M20 292H284Q262 344 220 346H78Q40 342 20 292Z','#ffffff'),path('M20 292H284L276 308H26Z','#12a8d8')]; save('sailboat',W,H,b)
W,H=360,300; b=[shadow(180,288,160,9),path('M30 130L180 30L330 130Z','#e8b84a'),path('M180 30L330 130H200Z','#ffe08a'),rect(60,130,240,156,'#1fb8c8'),rect(180,130,120,156,'#5fe4e8')]+[path('M%d 130H%dV150Q%d 168 %d 150Z'%(x,x+40,x+20,x),'#ff4f8a' if (x//40)%2 else '#ffffff') for x in range(60,300,40)]+[rect(84,176,192,56,'#241a48'),rect(74,230,212,14,'#ffffff')]; save('beach_bar',W,H,b)
grove('palm_row',1300,560,[('palm_a',0,.7),('palm_b',230,.82),('palm_a',470,.68),('palm_b',690,.78),('palm_a',930,.72),('bush_flower',130,.7),('bush_a',560,.7),('bush_flower',860,.7)])
grove('ruin_grove',1300,600,[('palm_a',0,.72),('tree_a',240,.9),('column_a',560,.8),('palm_b',700,.86),('column_b',820,.8),('tree_a',900,.8),('monstera_pink',120,.7),('monstera_teal',480,.8),('monstera_pink',760,.7),('monstera_teal',1080,.7)])
grove('dead_grove',1100,560,[('dead_a',0,.86),('dead_b',320,.78),('dead_a',640,.84),('grave',250,.6),('grave',560,.7),('grave',900,.6),('dead_b',780,.6)])
grove('candy_grove',1200,560,[('lolly_pink',0,.74),('gum_mint',200,.8),('lolly_mint',360,.62),('cane',560,.76),('gum_grape',700,.9),('lolly_lemon',880,.7),('gum_peach',1030,.7)])

# ---------------- pure-neon wireframes (Neon Loop) ----------------
W,H=420,680; b=[neon('M170 668Q180 420 222 210',MG,7)]
for a,L,dr in ((-2.7,170,60),(-.44,170,60),(-2.1,160,10),(-1.04,160,10),(-1.57,150,-10),(2.9,150,110),(.24,150,110)):
    ex,ey=222+math.cos(a)*L,210+math.sin(a)*L*.8+dr; cxx,cyy=222+math.cos(a)*L*.55,210+math.sin(a)*L*.9-26; b.append(neon('M222 210Q%s %s %s %s'%(f(cxx),f(cyy),f(ex),f(ey)),CY,6))
    for t in (.4,.6,.8):
        x=(1-t)**2*222+2*t*(1-t)*cxx+t*t*ex; y=(1-t)**2*210+2*t*(1-t)*cyy+t*t*ey; b.append(line('M%s %sl%s 34'%(f(x),f(y),f(math.cos(a)*16)),CY,4))
save('wire_palm',W,H,b)
W,H=700,460; b=[path('M20 446L350 20L680 446Z','#0a0420'),path('M350 20L680 446H430Z','#1a0838'),neon('M20 446L350 20L680 446Z',MG,6),neon('M350 20L430 446',MG,5)]
for t in (.25,.5,.75): b.append(line('M%s %sL%s %sL%s %s'%tuple(f(v) for v in (350-330*t,20+426*t,350+80*t,20+426*t,350+330*t,20+426*t)),VI,4))
save('wire_pyramid',W,H,b)
W,H=300,900; b=[path('M30 890V120L150 30L270 120V890Z','#0a0420'),neon('M30 890V120L150 30L270 120V890',CY,6),neon('M150 30V890',CY,4)]+[line('M30 %dL150 %dL270 %d'%(y,y-60,y),VI,3.5) for y in range(200,890,70)]; save('wire_tower',W,H,b)

# ---------------- valley ----------------
W,H=170,680; r=random.Random(3); b=[shadow(85,668,52,8),rect(76,600,18,70,'#4b3527')]
def cyp(w,off,c): 
    pts=[]
    for i in range(23): t=i/22; pts.append((85+off+w*math.sin(math.pi*(t**.72))*(1+(.14 if i%2 else -.06)),20+t*600))
    for i in range(22,-1,-1): t=i/22; pts.append((85+off-w*math.sin(math.pi*(t**.72))*(1+(.14 if i%2 else -.06)),20+t*600))
    return path(smooth(pts),c)
b+=[cyp(62,0,'#1c4a34'),cyp(44,12,'#2f7040'),cyp(20,28,'#6fa04a')]; save('cypress',W,H,b)
W,H=300,240; b=[shadow(150,230,120,8)]; r=random.Random(5)
for i in range(15):
    x=30+i*17+r.uniform(-6,6); y=r.uniform(50,120); b.append(line('M%s 228Q%s %s %s %s'%(f(x),f(x-4),f((y+228)/2),f(x),f(y)),'#3f7a34',5)); b.append('<ellipse cx="%s" cy="%s" rx="13" ry="6" fill="#5fa043"/>'%(f(x+9),f(y+60)))
    b+=[circ(x,y,19,'#ffb81e'),circ(x+2,y-2,15,'#ffe04a'),circ(x,y,8,'#5a2a14')]
save('sunflowers',W,H,b)
W,H=260,200; b=[shadow(130,190,112,9),circ(118,104,88,'#b8782a'),circ(138,102,86,'#f0b84a')]+[circ(138,102,q,'none','stroke="#c88a2e" stroke-width="5"') for q in (66,46,26,9)]; save('hay',W,H,b)
W,H=620,460; b=[shadow(310,450,280,9),path('M40 446V200L170 90L300 200V446Z','#ff8f6a'),path('M300 200V446H590V200Z','#d85a5a'),path('M20 210L170 70L320 210L300 222L170 104L40 222Z','#8a2a5a'),path('M170 70H470L610 206H320Z','#c0406a'),rect(130,300,80,146,'#5a1a4a'),rect(140,170,60,60,'#ffe08a')]+[rect(x,270,54,66,'#ffe08a') for x in (350,430,510)]; save('villa',W,H,b)
grove('cypress_row',1100,520,[('cypress',0,.7),('cypress',130,.76),('cypress',270,.68),('villa',380,.6),('cypress',700,.74),('cypress',830,.66),('tree_b',880,.7)])

# ================= skyline strips: 1920 wide, tile left to right =================
def strip(name,H,body): save('bg_'+name,1920,H,body)
def wrap(items,fn):
    o=[]
    for it in items:
        for dx in (-1920,0,1920): o+=fn(it,dx)
    return o
def cumulus(name,seed,cols,n=9,H=420,big=1):
    r=random.Random(seed); o=[]
    banks=[(i*1920/n+r.uniform(-60,60),r.uniform(.55,1.15)*big) for i in range(n)]
    for li,(c,dy,k) in enumerate(((cols[0],0,1),(cols[1],-10,.9),(cols[2],-26,.72))):
        d=[]
        for (x,s) in banks:
            rr=random.Random(int(x)); 
            for j in range(9):
                u=(j-4)/4; rad=(1-abs(u)*.62)*88*s*rr.uniform(.8,1.12); cx=x+u*170*s+li*9; cy=H-60-(1-u*u)*120*s*rr.uniform(.6,1.1)+dy*s
                for dx in (-1920,0,1920):
                    if -200<cx+dx<2120: d.append(circ(cx+dx,cy,rad*k,c))
        o+=d
        if li==0: o.append(rect(0,H-90,1920,90,cols[0]))
    strip(name,H,o)
cumulus('cloud_day',3,('#ffb0d8','#ffe0ee','#ffffff')); cumulus('cloud_pink',5,('#ff8fb8','#ffb8c8','#ffe4d0'),7); cumulus('cloud_candy',8,('#c8a8ff','#ffc0e8','#fff4fc'),7,460,1.2); cumulus('cloud_gold',9,('#d8508a','#ff8a5a','#ffd07a'),6)
def ridge(name,seed,H,n,cols,jag=.5,wire=None,snow=None):
    r=random.Random(seed); pk=[(i*1920/n+r.uniform(-.25,.25)*1920/n,r.uniform(.45,1)) for i in range(n)]; o=[]
    pk.sort(); P=[(x,H*(1-h*.94)) for x,h in pk]; pts=[]
    for i,(x,y) in enumerate(P):
        nx,ny=P[(i+1)%n]; nx+=1920 if i==n-1 else 0; vx,vy=(x+nx)/2+r.uniform(-20,20),max(y,ny)+(H-max(y,ny))*jag; pts+=[(x,y),(vx,vy)]
    ext=[(x-1920,y) for x,y in pts]+pts+[(x+1920,y) for x,y in pts]
    o.append(poly([(-1920,H)]+ext+[(3840,H)],cols[0]))
    for i in range(0,len(ext)-1,2):
        (x,y),(vx,vy)=ext[i],ext[i+1]; 
        if not -500<x<2420: continue
        pv=ext[i-1] if i else (x-200,H); m=(x+(vx-x)*.22,y+(H-y)*.45); o.append(poly([(x,y),(vx,vy),(vx-10,H),(m[0]-30,H),m],cols[1]))
        if snow: 
            q=.6; a=(x+(vx-x)*q,y+(vy-y)*q); c=(x+(pv[0]-x)*q,y+(pv[1]-y)*q); w=(H-y)*1.5
            o.append(poly([(x,y),a,(x+(vx-x)*.16,y+w*.13),(x+w*.03,y+w*.24)],snow[1])); o.append(poly([(x,y),(x+w*.03,y+w*.24),(x-w*.05,y+w*.13),c],snow[0]))
        if wire:
            d='M%s %sL%s %sM%s %sL%s %s'%tuple(f(v) for v in (x,y,m[0]-30,H,x,y,vx,vy)); 
            for k in (.25,.5,.75):
                l=(x+(pv[0]-x)*k,y+(H-y)*k if pv[1]>=y+(H-y)*k else y+(pv[1]-y)*k); rr=(x+(vx-x)*k,y+(vy-y)*k); mm=(x+(m[0]-30-x)*k,y+(H-y)*k); d+='M%s %sL%s %sL%s %s'%tuple(f(v) for v in (x+(pv[0]-x)*k,y+(pv[1]-y)*k,mm[0],mm[1],rr[0],rr[1]))
            o.append(line(d,wire,2.6)); o.append(line('M%s %sL%s %sL%s %s'%tuple(f(v) for v in (pv[0],pv[1],x,y,vx,vy)),wire,4))
    strip(name,H,o)
ridge('alps',4,420,7,('#5a4ab0','#8f7ae0'),.55,None,('#c8b0ff','#ffd8f0')); ridge('alps_far',9,300,10,('#a08ae0','#c8a8f0'),.5,None,('#e8d0ff','#ffe8f4'))
ridge('wire',6,300,9,('#0b0424','#150834'),.5,'#ff2bd6'); ridge('purple',12,240,8,('#5a1a7a','#7a2a90'),.45); ridge('night',14,170,9,('#141440','#1c1c56'),.4)
ridge('valley',21,200,6,('#7a3a8a','#a04a8a'),.3); ridge('valley_near',23,120,8,('#4a2a6a','#5e3474'),.3); ridge('jungle_far',25,260,8,('#4fb8b0','#7ad8c0'),.5); ridge('hallow',27,170,9,('#1a0a30','#26103e'),.4)
def mesas(name,seed,H,c):
    r=random.Random(seed); o=[rect(0,H-26,1920,26,c[0])]; x=40
    while x<1860:
        w=r.uniform(110,330); h=r.uniform(.35,.95)*(H-30); s=22+h*.22
        for dx in (-1920,0,1920):
            X=x+dx
            o.append(poly([(X-s,H-20),(X,H-20-h*.4),(X+4,H-20-h),(X+w-12,H-20-h),(X+w-8,H-20-h*.82),(X+w,H-20-h*.4),(X+w+s,H-20)],c[0])); o.append(poly([(X+w*.55,H-20),(X+w*.55,H-20-h),(X+w-12,H-20-h),(X+w-8,H-20-h*.82),(X+w,H-20-h*.4),(X+w+s,H-20)],c[1])); o.append(rect(X+4,H-20-h,w-16,6,c[2]))
        x+=w+r.uniform(60,260)
    strip(name,H,o)
mesas('mesas',5,230,('#6a1a6a','#a02a6a','#ff8a5a')); mesas('mesas_far',8,150,('#a8357a','#d0507a','#ff9a6a'))
def skyline(name,seed,H,body,wins,edges,beacon=None,dens=.4,wmin=34,wmax=96):
    r=random.Random(seed); o=[]; x=0; W=1920
    while x<W-10:
        w=min(r.uniform(wmin,wmax),W-x); h=r.triangular(.18,1,.45)*(H-40); y=H-h; bc=r.choice(body); o.append(rect(x,y,w+1,h,bc)); k=r.random()
        if k<.22: o.append(poly([(x,y+1),(x+w,y+1),(x+w,y-w*.4)],bc))
        elif k<.36: o.append(rect(x+w*.25,y-18,w*.5,20,bc)); o.append(rect(x+w*.48,y-46,3,30,bc))
        d=''; wc=r.choice(wins); yy=y+9
        while yy<H-6:
            if r.random()<.8:
                xx=x+6
                while xx<x+w-7:
                    if r.random()<dens: d+='M%s %sh5v4h-5Z'%(f(xx),f(yy))
                    xx+=8
            yy+=9
        o.append(path(d,wc))
        if edges and r.random()<.5: e=r.choice(edges); o.append(rect(x,y,w,3.5,e)); o.append(rect(x+w-3.5,y,3.5,h,e,0,'fill-opacity=".8"'))
        if beacon and h>H*.55: o.append(circ(x+w*.49,y-(46 if .22<=k<.36 else 4),4.5,beacon))
        x+=w+(r.uniform(0,10) if r.random()<.4 else 0)
    strip(name,H,o)
skyline('city_far',11,250,['#252a78','#2c2f86','#1f2468'],['#6a9aff','#a0c0ff','#ffb06a'],None,'#ff2a4a',.36,26,80); skyline('miami',15,190,['#b8508f','#c85f94','#a8488c'],['#ffe0a0','#ffc890'],None,None,.3,40,110)
def lumps(name,seed,H,cols,stripes=False):
    o=[]
    for li,(c,amp,n) in enumerate(cols):
        r=random.Random(seed+li)
        for i in range(n):
            x=i*1920/n+r.uniform(-40,40); R=1920/n*r.uniform(.6,.9); y=H-(H*.9*amp)*r.uniform(.7,1)
            for dx in (-1920,0,1920): o.append('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>'%(f(x+dx),f(H+20),f(R),f(H+20-y),c[0])); o.append('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>'%(f(x+dx+R*.16),f(H+20),f(R*.7),f((H+20-y)*.86),c[1]))
    strip(name,H,o)
lumps('candy',4,260,[(('#c08aff','#d8a8ff'),1,6),(('#ff8fc8','#ffb0d8'),.7,8),(('#6ae0d0','#9af4e0'),.42,11)]); lumps('candy_dark',4,260,[(('#3a1a8a','#5028a8'),1,6),(('#a01a90','#c82aa8'),.7,8),(('#0a7a8a','#12a0a8'),.42,11)])
lumps('trees',9,110,[(('#16323a','#1c404a'),1,26),(('#102630','#16323a'),.6,34)]); lumps('trees_night',9,90,[(('#12123a','#181848'),1,28)]); lumps('jungle',12,190,[(('#1f8a90','#2aa8a0'),1,16),(('#0f6a78','#178a8a'),.66,24)])

W,H=200,250; b=[circ(100,125,98,CY,'fill-opacity=".14"'),circ(100,125,74,CY,'fill-opacity=".2"'),path('M58 60H142L160 84V196L142 220H58L40 196V84Z','#140a30'),neon('M58 60H142L160 84V196L142 220H58L40 196V84Z',CY,7),path('M112 78L68 148H96L84 204L134 128H104Z',YE),rect(76,38,48,20,'#f0f4ff',5)]; save('boost',W,H,b)

save('wire',4,4,[rect(0,0,4,4,'#0a0820')])
