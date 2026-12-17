import sys, re, itertools, subprocess, tempfile, os
R = sys.argv[1]
sys.path.insert(0, R)
import importlib
nr60 = importlib.import_module('nr60')
W = nr60.WORDS
ev = [int(s,16) for s in open(os.path.join(R,'..','evidence','markers.txt')).read().split()]
print('WORDS == evidence/markers.txt order:', list(W)==ev)
# independent clockwise rotation: new(r,c) = old(3-c, r)  (same as Spec.rot)
def rot(w):
    out=0
    for r in range(4):
        for c in range(4):
            if (w>>(4*(3-c)+r))&1: out|=1<<(4*r+c)
    return out
print('package rotate == independent clockwise (all 65536):', all(nr60.rotate(w)==rot(w) for w in range(65536)))
# check clockwise meaning on a picture: top-left black cell (bit 0) should move to top-right (bit 3)
print('bit0 -> bit', nr60.rotate(1).bit_length()-1, '(clockwise sends top-left to top-right = bit 3)')
views=[(i,t,nr60.encode(i,t)) for i in range(60) for t in range(4)]
print('views distinct:', len({v for *_,v in views}), 'min dist:', min(bin(a^b).count('1') for (_,_,a),(_,_,b) in itertools.combinations(views,2)))
# decoder acceptance, full sweep
acc={0:0,1:0,2:0}; bad=0
for w in range(65536):
    for r in (0,1,2):
        h=nr60.decode(w,r)
        if h is not None:
            acc[r]+=1
            if bin(w^nr60.encode(h.marker_id,h.clockwise_turns)).count('1')!=h.errors or h.errors>r: bad+=1
print('accepted payloads r0/r1/r2:', acc, 'inconsistent hits:', bad)
# every error mask of weight<=2 decodes to the right id/turn/count
ok=all(nr60.decode(v^m,2)==(i,t,e) for i,t,v in views for e in range(3) for p in itertools.combinations(range(16),e) for m in [sum(1<<k for k in p)])
print('all 32,880 views+masks decode correctly:', ok)
# weight-3 errors: none may decode to the true marker; count wrong-id decodes
w3=0; tot=0
for i,t,v in views:
    for p in itertools.combinations(range(16),3):
        h=nr60.decode(v^sum(1<<k for k in p),2); tot+=1
        if h is not None and (h.marker_id,h.clockwise_turns)!=(i,t): w3+=1
print(f'3-flip errors decoded to a WRONG id/turn at r=2: {w3}/{tot}')
# YAML (OpenCV, white=1, row-major)
y=open(os.path.join(R,'assets','nr60.yml')).read()
ym=dict((int(a),b) for a,b in re.findall(r'marker_(\d+): "([01]{16})"',y))
yok=all(ym[i]==''.join(str(1-((W[i]>>k)&1)) for k in range(16)) for i in range(60))
print('YAML: 60 markers, white=1, row-major, witness order:', len(ym)==60 and yok, '| maxCorrectionBits', re.search(r'maxCorrectionBits: (\d+)',y).group(1))
# AprilTag header: recompute from coordinates independently
h=open(os.path.join(R,'assets','nr60.h')).read()
codes=[int(x,16) for x in re.findall(r'0x([0-9a-f]{4})',h)]
xs=list(map(int,re.search(r'xs\[16\] = \{([^}]*)\}',h).group(1).split(',')))
ys=list(map(int,re.search(r'ys\[16\] = \{([^}]*)\}',h).group(1).split(',')))
mine=[sum((1-((w>>(4*(yy-1)+xx-1))&1))<<(15-n) for n,(xx,yy) in enumerate(zip(xs,ys))) for w in W]
print('nr60.h codes == (1=white) bits read at (bit_x,bit_y), MSB first:', codes==mine, '| cells cover 4x4 once:', sorted(zip(xs,ys))==sorted((a,b) for a in range(1,5) for b in range(1,5)))
# AprilTag rotate90 for 16 bits = rotate code by 4 bits (quadrant layout); check that this equals a grid rotation and h=6
def arot(c): return ((c<<4)|(c>>12))&0xffff
def tocode(w): return sum((1-((w>>(4*(yy-1)+xx-1))&1))<<(15-n) for n,(xx,yy) in enumerate(zip(xs,ys)))
print('4-bit code shift == a grid quarter turn:', all(arot(tocode(w)) in {tocode(rot(w)), tocode(rot(rot(rot(w))))} for w in range(0,65536,7)))
ac=[c for x in codes for c in [x,arot(x),arot(arot(x)),arot(arot(arot(x)))]]
print('AprilTag-side 240 rotated codes distinct:', len(set(ac))==240, 'min dist:', min(bin(a^b).count('1') for a,b in itertools.combinations(ac,2)))
# A4 SVG: recover each marker from the drawn rects
s=open(os.path.join(R,'assets','NR60-A4.svg')).read()
rects=[(float(a),float(b),float(c),float(d),e) for a,b,c,d,e in re.findall(r'<rect x="([\d.]+)" y="([\d.]+)" width="([\d.]+)" height="([\d.]+)" fill="(\w+)"',s)]
labels=re.findall(r'<text[^>]*>(\d\d)</text>',s)
blacks=[r for r in rects if r[4]=='black' and r[2]==18]
whites=[r for r in rects if r[4]=='white' and r[2]==3]
rec=[]
for (x,y,_,_,_) in blacks:
    w=0xffff
    for (a,b,_,_,_) in whites:
        if x<a<x+18 and y<b<y+18:
            c=int(round((a-x)/3))-1; r=int(round((b-y)/3))-1; w&=~(1<<(4*r+c))
    rec.append(w)
print('SVG: 60 black squares 18mm, payload == witness in label order:', len(blacks)==60 and rec==list(W) and labels==[f'{i:02d}' for i in range(60)])
# A4 PDF: render and sample cell centres (1 px = 0.1 mm at 254 dpi)
with tempfile.TemporaryDirectory() as d:
    subprocess.run(['pdftoppm','-r','254','-gray','-singlefile',os.path.join(R,'assets','NR60-A4.pdf'),os.path.join(d,'p')],check=True)
    data=open(os.path.join(d,'p.pgm'),'rb').read()
    parts=data.split(b'\n',3); wd,ht=map(int,parts[1].split()); px=parts[3]
    def g(xmm,ymm): return px[int(round(ymm*10))*wd+int(round(xmm*10))]
    pr=[]; border=True
    for idx in range(60):
        x,y=16+32*(idx%6),16+27*(idx//6)
        w=0
        for b in range(16):
            if g(x+3*(1+b%4)+1.5,y+3*(1+b//4)+1.5)<128: w|=1<<b
        pr.append(w)
        border&=all(g(x+1.5,y+t)<128 and g(x+16.5,y+t)<128 for t in (1.5,9,16.5)) and g(x-1.5,y+9)>128
    print('PDF render: payload == witness by position:', pr==list(W), '| border black, margin white:', border, f'| page {wd}x{ht}px')
