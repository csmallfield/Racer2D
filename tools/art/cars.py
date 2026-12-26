"""Six more racer bodies, one per racer with the three in stages.py.

Rules they all follow, so the game can treat them alike:
  - artwork is 520 wide with the tyres on y=296; height is free
  - body colours are the livery slots, reflections are the sky slots
  - every racer wears a stripe (traffic does not)
  - light from the upper right: left flank D, top edge Lc, highlights SA
Collision size is the same for every body (SpriteCatalog.RACER_W), so a small
car is a look, not an advantage.
"""
from stages import *

INK,PANEL,GLASS,TINT='#0d0e16','#08090f','#0a0c18','#2c2358'
LENS,AMBER,CHROME='#8c0a1c','#ffa024','#d8deea'
def car(name,top,body):
    """`top` is the highest y used: negative for anything taller than 300."""
    h=300-top
    save(name,520,h,['<g transform="translate(0 %s)">'%f(-top)]+body+['</g>'])
def pipe(x,y,r=12): return circ(x,y,r,CHROME)+circ(x,y+1,r*.66,'#07070c')
def lamp(x,y,w,h,flip=0):
    return rect(x,y,w,h,LENS,4)+rect(x+4,y+4,w-8,h-8,LAMP,3)+rect(x+(w-8)*(.5 if flip else .1)+4,y+7,(w-8)*.4,min(8,h*.24),LAMPH,2)

def delta():
    """Hypercar: knee-high, slab wide, all diffuser. The lowest thing on the road."""
    b=[tyre2((10,408),190,102),path('M92 196H428L446 286H74Z',INK)]
    for x,l in ((150,-14),(205,-6),(260,0),(315,6),(370,14)): b.append(path('M%s 214L%s 214L%s 290L%s 290Z'%(f(x-4),f(x+4),f(x+l+5),f(x+l-5)),'#2a2e42'))
    # canopy, engine cover, spine
    b.append(path('M206 78H314L372 142H148Z',D)); b.append(path('M206 78H314L320 86H199Z',SA)); b.append(path('M212 88H308L346 138H174Z',GLASS)); b.append(path('M212 88H308L318 101H202Z',TINT))
    b.append(path('M314 78L372 142H342L306 88Z',B))
    for i in range(3): b.append(path('M%s %sH%sL%s %sH%sZ'%(f(196-i*9),f(110+i*10),f(324+i*9),f(328+i*9),f(115+i*10),f(192-i*9)),DD))
    # body: hard facets
    b.append(path('M2 168L34 132L150 122H370L486 132L518 168V214L486 236H34L2 214Z',B))
    b.append(path('M2 168L34 132L150 122H370L486 132L518 168L470 150L372 138H148L50 150Z',Lc)); b.append(path('M370 122L486 132L506 154L470 146L366 134Z',SA)); b.append(path('M150 122H370L372 127H148Z',SA))
    b.append(path('M2 168L30 156V236L2 214Z',D)); b.append(path('M34 132L74 96L92 128L86 134Z',D)); b.append(path('M486 132L446 96L428 128L434 134Z',B)); b.append(path('M446 96L486 132L472 131L440 106Z',SA))
    # tail
    b.append(path('M40 158H480L462 206H58Z',PANEL))
    for s in (-1,1):
        c=lambda pts,col: b.append(poly([(260+s*x,y) for x,y in pts],col))
        c([(212,163),(100,163),(86,176),(100,190),(202,190)],LENS)
        c([(206,167),(104,167),(97,173),(202,173)],LAMP); c([(97,179),(202,179),(200,186),(104,186)],LAMP)
        c([(150,167),(140,167),(130,186),(140,186)],PANEL); c([(196,167),(168,167),(168,170),(196,170)],LAMPH)
    b.append(path('M186 176H334L330 180H190Z',LAMP))
    for x in (226,262): b.append(path('M%s 186h24l7 12l-7 12h-24l-7-12z'%f(x+5),CHROME)+path('M%s 190h18l5 8l-5 8h-18l-5-8z'%f(x+8),'#07070c'))
    b.append(path('M2 214L34 236H486L518 214V222L488 246H32L2 222Z',D)); b.append(path('M262 218H512L488 233H262Z',D)); b.append(path('M262 214H514L506 220H262Z',SB))
    b.append(plate(260,216,74,22))
    b.append(path('M232 122H250L247 158H226ZM270 122H288L294 158H273Z',ST))
    b.append(path('M256 66H264L268 122H252Z',B)); b.append(path('M260 66H264L268 122H262Z',SA))
    return b

def proto():
    """Endurance prototype: full-width wing on swan necks, shark fin, bubble canopy."""
    b=[rect(40,214,86,82,'#0c0d14',8)+rect(394,214,86,82,'#0c0d14',8)]
    b.append(path('M104 206H416L432 284H88Z',INK)); b.append(path('M128 212Q134 272 112 284H214Q222 250 218 212Z','#1c2030')); b.append(path('M392 212Q386 272 408 284H306Q298 250 302 212Z','#1c2030')); b.append(rect(236,210,48,70,'#07070c',4))
    # canopy and fin
    b.append(path('M192 142Q196 74 236 66H284Q324 74 328 142Z',B)); b.append(path('M206 138Q210 84 240 78H280Q310 84 314 138Z',GLASS)); b.append(path('M212 112Q218 84 240 78H280Q302 84 308 112Z',TINT)); b.append(path('M284 66Q324 74 328 142H316Q312 86 278 74Z',SA))
    # pontoons: two rolling fenders either side of a sunk deck
    b.append(path('M4 176Q8 116 66 110Q122 106 150 136H370Q398 106 454 110Q512 116 516 176V226L502 240H18L4 226Z',B))
    b.append(path('M4 176Q8 116 66 110Q122 106 150 136L142 142Q114 122 70 126Q22 130 4 176Z',Lc)); b.append(path('M370 136Q398 106 454 110Q512 116 516 176Q500 128 452 125Q406 122 380 142Z',Lc)); b.append(path('M392 120Q420 108 454 110Q492 114 508 142Q488 122 452 119Q418 117 396 126Z',SA)); b.append(path('M150 136H370L374 142H146Z',SA))
    b.append(path('M4 176Q8 150 22 136V240H18L4 226Z',D))
    for s in (0,1):
        for i in range(4):
            x=52+i*18 if not s else 414+i*18
            b.append(rect(x-4,126+abs(i-1.5)*2,9,22,DD,3))
    b.append(path('M26 160H494L486 208H34Z',PANEL))
    for x in (66,118,402,454): b.append(circ(x,184,21,LENS)+circ(x,184,16,LAMP)+circ(x+4,178,6,LAMPH))
    for i in range(5): b.append(rect(160,166+i*8,200,3.6,'#2a2e42'))
    b.append(rect(248,164,24,18,'#5f0a10',3)+rect(251,167,18,12,'#ff2436',2)); b.append(plate(260,186,74,22))
    b.append(path('M4 226L18 240H502L516 226V232L500 248H20L4 232Z',D)); b.append(path('M262 214H510L504 220H262Z',SB))
    b.append(path('M150 136H190L186 160H138ZM206 136H222L220 160H200Z',ST))
    # wing: necks go up from the deck and hook over from above
    b.append(path('M253 22H267L272 142H248Z',B)); b.append(path('M260 22H267L272 142H262Z',SA)); b.append(path('M253 22H257L252 142H248Z',D))
    b.append(path('M170 140L184 40H198L190 140ZM350 140L336 40H322L330 140Z',DD))
    b.append(path('M12 34H508L512 58H8Z',B)); b.append(path('M12 34H508L509 41H11Z',SA)); b.append(path('M8 58H512L510 64H10Z',DD)); b.append(path('M190 41H226L224 58H186ZM238 41H250L249 58H236Z',ST))
    b.append(path('M4 20H16L20 84H2Z',D)); b.append(path('M504 20H516L518 84H500Z',B)); b.append(path('M511 20H516L518 84H513Z',SA))
    return b

def rally():
    """Homologation special: a box with box arches, roof wing and mudflaps."""
    b=[tyre2((20,404),196,96),path('M96 220H424V266H96Z',INK)]
    b.append(path('M30 236H112V288H30ZM408 236H490V288H408Z',D)); b.append(rect(38,262,66,8,ST)+rect(416,262,66,8,ST))
    b.append(path('M120 -2H400L426 112H94Z',B)); b.append(path('M120 -2H146L128 112H94Z',D)); b.append(path('M400 -2L426 112H410L388 -2Z',Lc))
    b.append(path('M148 22H372L388 96H132Z',GLASS)); b.append(path('M148 22H372L378 48H142Z',TINT)); b.append(path('M142 48H378L382 64H139Z',SB,'fill-opacity=".55"')); b.append(path('M320 22H342L360 96H334Z',SA,'fill-opacity=".45"'))
    b.append(line('M160 94L236 78',INK,5)); b.append(circ(160,96,6,INK))
    # roof wing and lamp-pod scoop
    b.append(path('M214 -30H306L314 -12H206Z',B)); b.append(path('M214 -30H306L308 -25H212Z',SA)); b.append(path('M222 -22H298L302 -12H218Z',PANEL))
    b.append(path('M88 -12H432L440 12H80Z',B)); b.append(path('M88 -12H432L434 -5H86Z',SA)); b.append(path('M80 12H440L437 19H83Z',DD)); b.append(line('M384 -12L398 -58',INK,3))
    # hatch and arches
    b.append(path('M92 108H428V228H92Z',B)); b.append(path('M92 108H428V116H92Z',Lc))
    b.append(path('M6 160L22 132H92L104 108V236H18L6 222Z',B)); b.append(path('M514 160L498 132H428L416 108V236H502L514 222Z',B))
    b.append(path('M6 160L22 132H94V143H30L14 168Z',Lc)); b.append(path('M514 160L498 132H426V143H490L506 168Z',Lc)); b.append(path('M426 132H498L504 143H426Z',SA)); b.append(path('M6 160L24 150V236H18L6 222Z',D))
    for x,fl in ((40,0),(420,1)):
        b.append(rect(x-4,148,68,64,PANEL,5)+lamp(x,152,60,28,fl)+rect(x,182,60,13,AMBER,3)+rect(x,197,60,11,'#fff4e0',3))
    b.append(rect(120,146,280,60,D,4)+rect(124,150,272,52,B,3)+path('M124 150H396V155H124Z',SA)); b.append(plate(300,166,100,28))
    b.append(path('M150 108H188V206H150ZM198 108H210V206H198Z',ST))
    b.append(rect(8,212,504,28,'#1b1e2c',6)+rect(12,213,496,6,'#3a3f56',3)); b.append(path('M262 206H504L500 212H262Z',SB)); b.append(rect(410,220,20,22,'#ff2436',3)+circ(420,231,5,'#1b1e2c')); b.append(pipe(150,254,14))
    return b

def bubble():
    """Teardrop coupe: no edges at all, one hairline light from hip to hip."""
    b=[tyre2((30,400),204,90),path('M84 214H436L424 272H96Z',INK)]
    b.append(path('M118 128Q138 26 212 22H308Q382 26 402 128Z',B)); b.append(path('M118 128Q138 26 212 22H226Q164 36 150 128Z',D)); b.append(path('M212 22H308Q352 24 376 58Q342 32 304 31H216Q178 32 144 58Q168 24 212 22Z',SA))
    b.append(path('M160 116Q172 46 222 42H298Q348 46 360 116Z',GLASS)); b.append(path('M168 82Q182 46 222 42H298Q338 46 352 82Z',TINT)); b.append(path('M168 82H352L356 98H164Z',SB,'fill-opacity=".55"')); b.append(path('M306 43Q340 50 354 116H336Q326 60 290 42Z',SA,'fill-opacity=".5"'))
    b.append(path('M8 176Q8 124 78 114Q150 104 260 104Q370 104 442 114Q512 124 512 176V204Q506 236 470 238H50Q14 236 8 204Z',B))
    b.append(path('M8 176Q8 124 78 114Q150 104 260 104Q370 104 442 114Q512 124 512 176Q496 140 430 130Q350 120 260 120Q170 120 90 130Q24 140 8 176Z',Lc)); b.append(path('M260 104Q370 104 442 114Q486 122 504 146Q474 126 420 120Q340 112 260 112Q190 112 130 117Q190 104 260 104Z',SA))
    b.append(path('M8 176Q12 148 34 138Q26 190 50 238Q14 236 8 204Z',D))
    # ducktail lip, and the single line of light
    b.append(path('M96 134Q260 112 424 134L436 150Q260 130 84 150Z',D)); b.append(path('M96 134Q260 112 424 134L427 138Q260 118 93 138Z',SA))
    b.append(path('M30 160Q260 146 490 160Q490 182 478 192Q260 180 42 192Q30 182 30 160Z',PANEL)); b.append(path('M38 165Q260 152 482 165L480 176Q260 163 40 176Z',LAMP)); b.append(path('M38 165Q90 161 140 159L140 162Q90 164 39 169ZM482 165Q430 161 380 159L380 162Q430 164 481 169Z',LAMPH)); b.append(path('M60 181Q90 178 124 177L124 184Q92 185 64 187ZM460 181Q430 178 396 177L396 184Q428 185 456 187Z',AMBER))
    b.append(plate(260,190,88,28)); b.append(path('M262 224H484Q498 220 505 210Q496 214 484 214H262Z',SB)); b.append(path('M50 238Q26 236 14 220Q30 230 60 230H460Q490 230 506 220Q494 236 470 238Z',D))
    b.append(path('M224 22H244L238 42H217ZM276 22H296L303 42H282Z',ST)); b.append(path('M212 105H236L233 127H207ZM284 105H308L313 127H287Z',ST))
    for x in (206,314): b.append(rect(x-26,244,52,18,CHROME,9)+rect(x-21,248,42,11,'#07070c',5))
    b.append(path('M104 92Q84 78 74 88Q76 104 108 106Z',D)); b.append(path('M416 92Q436 78 446 88Q444 104 412 106Z',B)); b.append(path('M416 92Q436 78 446 88L444 92Q434 86 416 98Z',SA))
    return b

def tuner():
    """City runabout with delusions: tall, narrow, round-eyed, wing off something bigger."""
    b=[tyre2((62,384),206,74),path('M112 220H408V270H112Z',INK)]
    b.append(path('M120 150Q122 22 176 10H344Q398 22 400 150Z',B)); b.append(path('M120 150Q122 22 176 10H198Q156 30 152 150Z',D)); b.append(path('M176 10H344Q372 16 386 50Q366 22 336 20H184Q154 22 134 50Q148 16 176 10Z',SA))
    b.append(path('M156 112Q158 42 192 36H328Q362 42 364 112Q260 124 156 112Z',GLASS)); b.append(path('M160 74Q166 42 192 36H328Q354 42 360 74Z',TINT)); b.append(path('M160 74H360L362 90H158Z',SB,'fill-opacity=".55"')); b.append(path('M312 36H332Q358 46 363 100L340 115Q338 60 312 36Z',SA,'fill-opacity=".45"'))
    b.append(path('M46 184Q48 138 92 130Q176 118 260 118Q344 118 428 130Q472 138 474 184V214Q470 242 440 244H80Q50 242 46 214Z',B)); b.append(path('M46 184Q48 138 92 130Q176 118 260 118Q344 118 428 130Q472 138 474 184Q462 150 420 142Q340 132 260 132Q180 132 100 142Q58 150 46 184Z',Lc)); b.append(path('M260 118Q344 118 428 130Q458 137 468 158Q446 140 410 134Q330 125 260 125Z',SA)); b.append(path('M46 184Q48 160 68 146Q62 200 80 244Q50 242 46 214Z',D))
    for x in (102,418):
        b.append(circ(x,176,36,PANEL)+circ(x,176,31,LENS)+circ(x,176,24,LAMP)+circ(x,176,11,AMBER)+circ(x+9,163,7,LAMPH))
    b.append(rect(158,152,204,46,D,10)+rect(163,157,194,38,B,8)); b.append(plate(260,162,92,28))
    b.append(path('M206 119Q216 118 230 118V157H206ZM240 118H248V157H240Z',ST))
    b.append(path('M46 212Q50 222 74 222H446Q470 222 474 212V218Q470 248 438 250H82Q50 248 46 218Z',D)); b.append(path('M262 208H466L456 216H262Z',SB)); b.append(path('M164 226H356L346 246H174Z',PANEL)); 
    b.append(circ(372,250,22,CHROME)+circ(372,251,16,'#07070c')+circ(372,251,9,'#3a2030')); b.append(rect(120,236,18,26,'#ff2436',3))
    # the wing
    b.append(path('M156 128L142 -6H156L174 124ZM364 128L378 -6H364L346 124Z',INK))
    b.append(path('M60 2H460L464 24H56Z',B)); b.append(path('M60 2H460L461 9H59Z',SA)); b.append(path('M56 24H464L462 30H58Z',DD)); b.append(path('M74 -26H446L450 -10H70Z',D)); b.append(path('M74 -26H446L447 -20H73Z',SA))
    b.append(path('M48 -36H60L66 42H44Z',D)); b.append(path('M460 -36H472L476 42H454Z',B)); b.append(path('M467 -36H472L476 42H470Z',SA)); b.append(path('M206 9H232L231 24H204ZM242 9H250V24H241Z',ST))
    return b

def pickup():
    """Lifted pickup: roll bar, four lamps, two chimneys. Subtlety not included."""
    b=[tyre2((14,398),176,108)]
    b.append(path('M120 214H400V234H120Z',INK)); b.append(rect(112,236,296,14,'#1b1e2c',6)); b.append(circ(260,243,26,'#1b1e2c')+circ(260,243,18,'#2f3448')+circ(264,239,6,'#5a6280'))
    b.append(line('M150 214L132 242M370 214L388 242','#ffe14d',8))
    # Cab, hoop and chimneys are squashed toward the bed (y=84): any taller and
    # the truck hides the road from whoever is driving it.
    b.append('<g transform="translate(0 21.84) scale(1 .74)">')
    b.append(path('M128 -60Q132 -72 146 -72H374Q388 -72 392 -60L414 84H106Z',B)); b.append(path('M128 -60Q132 -72 146 -72H164Q152 -68 150 -56L136 84H106Z',D)); b.append(path('M146 -72H374Q388 -72 392 -60L394 -52Q386 -62 370 -62H150Q134 -62 126 -52L128 -60Q132 -72 146 -72Z',SA))
    b.append(path('M160 -44H360L374 34H146Z',GLASS)); b.append(path('M160 -44H360L365 -16H155Z',TINT)); b.append(path('M155 -16H365L368 0H152Z',SB,'fill-opacity=".55"')); b.append(path('M312 -44H334L350 34H322Z',SA,'fill-opacity=".45"')); b.append(line('M260 -44V34',D,5))
    b.append(path('M112 84L128 -88H146L132 84ZM408 84L392 -88H374L388 84Z','#1b1e2c')); b.append(rect(118,-100,284,17,'#1b1e2c',7)+rect(124,-98,272,4,'#4a5070',2))
    for x in (72,430):
        b.append(path('M%s 92V-52L%s -72H%sV92Z'%(f(x-2),f(x+2),f(x+20)),'#9aa4bc')); b.append(rect(x+11,-66,6,158,'#ffffff')+rect(x-1,-46,5,138,'#5a6280')); b.append('<ellipse cx="%s" cy="-70" rx="10" ry="5" fill="#07070c"/>'%f(x+10)); b.append(rect(x-5,10,28,8,'#5a6280',3)+rect(x-5,50,28,8,'#5a6280',3))
    b.append('</g>')
    for x in (160,226,294,360): b.append(circ(x,-58,20,'#1b1e2c')+circ(x,-58,15,'#ffe9a8')+circ(x+4,-63,6,'#ffffff'))
    # bed: fat step-side fenders round a flat tailgate
    b.append(path('M8 168Q10 110 60 100L74 78H446L460 100Q510 110 512 168V198H8Z',B)); b.append(path('M8 168Q10 110 60 100H88V116Q30 120 8 168Z',Lc)); b.append(path('M512 168Q510 110 460 100H432V116Q490 120 512 168Z',Lc)); b.append(path('M432 100H460Q496 106 508 138Q486 112 432 109Z',SA)); b.append(path('M74 78H446L452 88H68Z',SA)); b.append(path('M8 168Q10 132 30 116V198H8Z',D))
    b.append(rect(96,94,328,104,D,6)+rect(100,97,320,98,B,5)+rect(100,97,320,6,Lc,3)); b.append(rect(132,116,256,58,D,8)+rect(136,120,248,52,B,6)); b.append(rect(226,104,68,10,PANEL,4))
    b.append(path('M150 97H196V195H150ZM208 97H222V195H208Z',ST))
    for x,fl in ((40,0),(434,1)): b.append(rect(x-3,116,52,72,PANEL,6)+lamp(x,120,46,34,fl)+rect(x,157,46,27,AMBER,4)+rect(x+6,161,18,6,'#ffe2a0',2))
    b.append(rect(10,198,500,30,'#b8c2d8',8)+rect(14,199,492,9,'#ffffff',4)+rect(262,216,240,6,SB,3)); b.append(plate(300,202,86,24)); b.append(rect(166,204,56,16,'#1b1e2c',4))
    b.append(path('M24 228H116V272H24ZM404 228H496V272H404Z','#161926')); b.append(rect(36,246,68,7,ST)+rect(416,246,68,7,ST))
    return b

car('car_delta',62,delta()); car('car_proto',12,proto()); car('car_rally',-60,rally())
car('car_bubble',14,bubble()); car('car_tuner',-40,tuner()); car('car_pickup',-80,pickup())
