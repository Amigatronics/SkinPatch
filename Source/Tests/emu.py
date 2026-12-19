# prueba del motor en un 68000 emulado, con las librerias simuladas
import sys,struct
from unicorn import *
from unicorn.m68k_const import *
from PIL import Image
syms={}
for l in open('SkinPatch.sym' if len(sys.argv)<9 else sys.argv[8]):
    p=l.split()
    if len(p)>=2:
        try: syms[p[1]]=int(p[0],16)
        except ValueError:
            try: syms[p[0]]=int(p[1],16)
            except ValueError: pass
B=0x10000
img=bytearray(open('SkinPatch.bin','rb').read())
d=open('SkinPatch','rb').read()
# relocs del hunk
n=struct.unpack('>I',d[28:32])[0]; off=32+n*4; assert d[off:off+4]==b'\0\0\3\xec',d[off:off+4].hex()
off+=4;cnt=struct.unpack('>I',d[off:off+4])[0];off+=8
for i in range(cnt):
    a=struct.unpack('>I',d[off+i*4:off+i*4+4])[0];v=struct.unpack('>I',img[a:a+4])[0];img[a:a+4]=struct.pack('>I',v+B)
uc=Uc(UC_ARCH_M68K,UC_MODE_BIG_ENDIAN)
uc.ctl_set_cpu_model(UC_CPU_M68K_M68000)
uc.mem_map(0,0x800000)
uc.mem_write(B,bytes(img))
EX,DO,GF,CY=0x700000,0x710000,0x720000,0x730000
for b in(EX,DO,GF,CY): uc.mem_write(b-0x800,b'\x4e\x75'*0x400)
D=[UC_M68K_REG_D0+i for i in range(8)];A=[UC_M68K_REG_A0+i for i in range(8)]
R=uc.reg_read;W=uc.reg_write
w32=lambda a,v:uc.mem_write(a,struct.pack('>I',v&0xffffffff));r32=lambda a:struct.unpack('>I',uc.mem_read(a,4))[0]
r8=lambda a:uc.mem_read(a,1)[0]
def cstr(a):
    o=b''
    while uc.mem_read(a,1)!=b'\0':o+=bytes(uc.mem_read(a,1));a+=1
    return o.decode('latin1')
heap=[0x200000];live={};bms={};pens=[];DEPTH=int(sys.argv[2]);skin=sys.argv[1];freed=0;penbal=0
def alloc(n):
    z=(n+63)&~15
    if pool.get(z):a=pool[z].pop()
    else:a=heap[0];heap[0]+=z
    assert heap[0]<0x5f0000
    uc.mem_write(a,b'\xAA'*n+b'\x55'*16);live[a]=n;return a
pool={}
def fre(a):
    n=live.pop(a);assert uc.mem_read(a+n,16)==b'\x55'*16,'desbordado';pool.setdefault((n+63)&~15,[]).append(a)
def lvo(uc,addr,size,u):
    global freed,penbal
    for b,nm in((EX,'ex'),(DO,'do'),(GF,'gf'),(CY,'cy')):
        if b-0x800<=addr<b:
            o=b-addr;break
    else:return
    d0,d1,d2,d3=[R(x) for x in D[:4]];a0,a1,a2=[R(x) for x in A[:3]];ret=d0
    k=(nm,o)
    if k==('ex',684):
        ret=alloc(d0)
        if d1&0x10000:uc.mem_write(ret,b'\0'*d0)
    elif k==('ex',690):
        fre(a1)
    elif k==('ex',552):ret=CY if 'cyber' in cstr(a1) else 0
    elif k in(('ex',414),('ex',564),('ex',570)):pass
    elif k==('do',882):
        s=cstr(d1);f=cstr(d2)
        s=s.rsplit('/',1)[0]+'/'+f[1:] if f[0]=='/' else s+'/'+f
        uc.mem_write(d1,s.encode()+b'\0');ret=1
    elif k==('do',30):
        print('abre',cstr(d1));ret=1 if cstr(d1).endswith('Ofour/skin.recipe') else 0
    elif k==('do',42):
        t=open(skin,'rb').read();uc.mem_write(d2,t);ret=len(t)
    elif k==('do',36):pass
    elif k==('gf',960):ret=DEPTH
    elif k==('gf',840):
        pens.append((d1>>24,d2>>24,d3>>24));ret=len(pens)-1;penbal+=1
    elif k==('gf',948):penbal-=1
    elif k==('gf',918):
        ret=alloc(40);bms[ret]=(d0,d1,None)
    elif k==('gf',924):fre(a0);del bms[a0]
    elif k in(('gf',228),('gf',198)):
        if o==198:uc.mem_write(a1,b'\0'*100)
    elif k==('gf',1056):
        w,h,_=bms[r32(a0+4)];assert d2==w-1 and d3==h-1
        bms[r32(a0+4)]=(w,h,[pens[c] for c in uc.mem_read(a2,w*h)])
    elif k==('cy',198):
        bm=r32(a1+4);w,h,_=bms[bm];assert (d2,R(D[5]),R(D[6]),R(D[7]))==(w,w,h,0)
        bms[bm]=(w,h,[tuple(uc.mem_read(a2+c*4+1,3)) for c in uc.mem_read(a0,w*h)])
    else:raise SystemExit(f'LVO {k}')
    W(D[0],ret);
    for r,v in((D[1],0xDEAD0001),(A[0],0xDEAD0000),(A[1],0xDEAD0010)):W(r,v)
uc.hook_add(UC_HOOK_CODE,lvo,begin=0x6ff000,end=0x730000)
S=lambda n:B+syms[n]
def call(n,**k):
    for i in range(8):W(D[i],0x11110000+i)
    for i in range(7):W(A[i],0x22220000+i)
    for r,v in k.items():W((D if r[0]=='d' else A)[int(r[1])],v)
    sv=[R(x) for x in D[2:]+A[2:7]]
    W(A[7],0x7F0000);w32(0x7F0000,0x7E0000)
    uc.mem_write(0x7E0000,b'\x4e\x71'*4)
    try: uc.emu_start(S(n),0x7E0000,count=200000000)
    except UcError:
        pc=R(UC_M68K_REG_PC);near=max((v,k) for k,v in syms.items() if v+B<=pc);print('EXC',hex(pc),near[1],hex(pc-B-near[0]),uc.mem_read(pc-4,12).hex());raise
    assert R(UC_M68K_REG_PC)==0x7E0000,hex(R(UC_M68K_REG_PC)-B)
    assert R(A[7])==0x7F0004
    nw=[R(x) for x in D[2:]+A[2:7]]
    if n in('GenPick','ArPick'):sv[6]=nw[6]=0
    assert sv==nw,n
    return R(D[0])
w32(S('SysBase'),EX);w32(S('DOSBase'),DO);w32(S('GfxBase'),GF)
scr=0x600000;w32(scr+88,0x600800);w32(scr+48,0x600900);w32(scr+40,0x600A00);uc.mem_write(0x600A04,b'\0\x08');H0=int(sys.argv[3]);uc.mem_write(scr+35,bytes([H0-9]))
w32(S('RemapScreen'),scr);w32(S('WBScreen'),scr);w32(S('CurBank'),S('BankA'))
uc.mem_write(S('DirBuf'),b'SYS:Prefs/Skins/Ofour/22\0')
call('GenRead');print('receta',r32(S('GenNew')))
call('GenSwap');print('on',r32(S('GenOn')),'color real',r32(S('GenTrue')),'plumas',penbal,'bitmaps',len(bms))
def img(e):
    b=uc.mem_read(e,12);w,h,px=bms[struct.unpack('>I',b[4:8])[0]];assert px
    fw,fh=struct.unpack('>HH',b[8:12]);assert (fw*3,fh)==(w,h)
    im=Image.new('RGB',(w,h));im.putdata(px);return im
def want(fn,res,**k):
    call(fn,**k);a=R(A[res])
    if a in(0,0x123456):
        assert r32(S('WantAny'))==1,fn;call('GenWanted');assert r32(S('WantAny'))==0
        call(fn,**k);a=R(A[res]);assert a not in(0,0x123456),fn
    return img(a)
rows=[]
for T in [int(x) for x in sys.argv[4].split(',')]:
    rows.append([want('FrPick',0,d0=i,d1=T) for i in range(4)])
for w,h in((18,18),(16,10),(18,11),(10,10),(24,24),(13,17)):
    rows.append([want('ArPick',2,a2=0x123456,d0=i,d4=w,d5=h) for i in(4,5,6,7,8)])
rows.append([want('GenPick',2,a2=0x123456,d0=i,d1=H0).crop((0,0,144,H0)) for i in(11,0,1,2,18,100)])
rows.append([img(S('BankA')+12*i) for i in(12,13,14,15,4,5,6,7,8)])
for T in range(6,41): want('FrPick',0,d0=0,d1=T)
for w in range(8,41):
    for h in(8,9,15,40): want('ArPick',2,a2=0x123456,d0=5,d4=w,d5=h)
for h in range(8,61): want('GenPick',2,a2=0x123456,d0=0,d1=h)
print('bitmaps',len(bms),'memoria',len(live))
call('GenSwap');print('recarga: bitmaps',len(bms),'plumas',penbal)
call('GenExit');uc.mem_write(S('GenNew'),b'\0'*4)
w32(A0:=0x650000,0);call('GenBankFree');print('al salir: memoria',len(live),'bitmaps',len(bms),'plumas',penbal)
Z=4;out=Image.new('RGB',(1500,2200),(255,0,255));y=0
for r in rows:
    x=0;m=0
    for im in r:
        im=im.crop((0,0,min(im.width,150),min(im.height,20)));im=im.resize((im.width*Z,im.height*Z),0)
        if x+im.width>1500:x=0;y+=m+4;m=0
        out.paste(im,(x,y));x+=im.width+6;m=max(m,im.height)
    y+=m+8
out.crop((0,0,1500,y)).save(sys.argv[5])
