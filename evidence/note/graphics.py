"""Rebuild the two vector figures and typeset the numeric appendix."""
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor
ROOT = Path(__file__).resolve().parents[1]
ink, teal, sea, grey, pale, white = map(HexColor, ['#112B3C','#00695F','#DFF2EB','#4A6573','#F1F5F7','#FFFFFF'])
def label(c, x, y, msg, size=10, font='Helvetica', color=ink, center=False):
    c.setFillColor(color)
    c.setFont(font,size)
    (c.drawCentredString if center else c.drawString)(x,y,msg)
def grid(c,x,y,w,pattern):
    c.setFillColor(white)
    c.rect(x,y,w,w,fill=1,stroke=0)
    c.setFillColor(ink)
    for r in range(4):
        for j in range(4):
            if (pattern >> (4*r+j)) & 1:
                c.rect(x+j*w/4,y+(3-r)*w/4,w/4,w/4,stroke=0,fill=1)
    c.setStrokeColor(ink)
    c.setLineWidth(.6)
    c.rect(x,y,w,w,fill=0,stroke=1)
def turn(x):
    return sum(((x>>(4*r+j))&1)<<(4*j+3-r) for j in range(4) for r in range(4))
def example():
    c=Canvas('example.pdf',pagesize=(492,132),invariant=1)
    x=int((ROOT/'markers.txt').read_text().split()[0],16)
    for col in range(2):
        pos=col*252
        c.setFillColor(sea if not col else pale)
        c.roundRect(pos,0,240,132,6,fill=1,stroke=0)
        label(c,pos+120,112,'HALF-TURN PAIR   '+('A' if col==0 else 'B'),9,'Helvetica-Bold',teal if col==0 else grey,True)
        for j in range(2):
            mid=pos+65+j*110
            grid(c,mid-33,33,66,x if j==0 else turn(turn(x)))
            label(c,mid,12,str(90*col+180*j)+'°',10,'Helvetica-Bold',ink,True)
        x=turn(x)
    c.save()
def append():
    rows=[list(map(int,r.split())) for r in (ROOT/'weights.txt').read_text().splitlines()]
    c=Canvas('table.pdf',pagesize=(492,484),invariant=1)
    for col in range(2):
        x=col*251
        c.setFillColor(ink)
        c.rect(x,464,241,20,fill=1,stroke=0)
        cols=[12,34,50,66,89,106,123,140,157,174,213]
        for j,v in enumerate(['#','u','v','h','w3','w4','w5','w6','w7','w8','scale']):
            label(c,x+cols[j],470,v,8,'Helvetica-Bold',white,True)
        for i in range(24):
            row=24*col+i
            if row>=len(rows): continue
            y=464-(i+1)*19
            c.setFillColor(sea if row==0 else (pale if not i%2 else white))
            c.rect(x,y,241,19,stroke=0,fill=1)
            for j,v in enumerate([row+1]+rows[row]):
                label(c,x+cols[j],y+6,str(v),8.9 if j else 8,
                      'Courier-Bold' if j==10 else ('Courier' if j else 'Helvetica'),
                      grey if j==0 else (teal if j==10 else ink),True)
        c.setLineWidth(.4)
        c.setStrokeColor(HexColor('#C8D6DC'))
        for dx in (22,77,187):
            c.line(x+dx,8+19*col,x+dx,464)
        c.line(x,8+19*col,x+241,8+19*col)
    c.save()
def hexlist():
    markers=(ROOT/'markers.txt').read_text().split()
    c=Canvas('hex.pdf',pagesize=(492,111),invariant=1)
    c.setFillColor(pale)
    c.roundRect(0,0,492,111,5,stroke=0,fill=1)
    for i,m in enumerate(markers):
        label(c,27.5+48.5*(i%10),91-16*(i//10),m.upper(),10.8,'Courier-Bold',ink,True)
    c.save()
example()
append()
hexlist()
