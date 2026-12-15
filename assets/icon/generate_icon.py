import math, sys
# usage: icon.py <out.svg> <mode: full|fg> 
out, mode = sys.argv[1], sys.argv[2]
S=1024; C=512
R = 330 if mode=='full' else 430
def pent(cx,cy,r,rot):
    return ' '.join(f"{cx+r*math.cos(math.radians(rot+72*k)):.1f},{cy+r*math.sin(math.radians(rot+72*k)):.1f}" for k in range(5))
green='#005128'; dark='#0B2E1A'; amber='#E08A1E'
parts=[]
if mode=='full':
    parts.append(f'<defs><radialGradient id="bg" cx="50%" cy="35%" r="75%"><stop offset="0" stop-color="#0A7A3F"/><stop offset="1" stop-color="{green}"/></radialGradient></defs>')
    parts.append(f'<rect width="{S}" height="{S}" fill="url(#bg)"/>')
# shadow
if mode=='full': parts.append(f'<ellipse cx="{C}" cy="{C+R+38}" rx="{R*0.8:.0f}" ry="{R*0.09:.0f}" fill="#000" opacity="0.22"/>')
parts.append(f'<clipPath id="ball"><circle cx="{C}" cy="{C}" r="{R}"/></clipPath>')
parts.append(f'<circle cx="{C}" cy="{C}" r="{R}" fill="#FFFFFF"/>')
g=[]
rp=R*0.28; d=R*0.84; rq=R*0.28; sw=R*0.045
def verts(cx,cy,r,rot): return [(cx+r*math.cos(math.radians(rot+72*k)),cy+r*math.sin(math.radians(rot+72*k))) for k in range(5)]
g.append(f'<polygon points="{pent(C,C,rp,-90)}" fill="{dark}"/>')
outer=[]
for k in range(5):
    a=-90+72*k
    ox,oy=C+d*math.cos(math.radians(a)),C+d*math.sin(math.radians(a))
    outer.append(verts(ox,oy,rq,a+180))
    g.append(f'<polygon points="{pent(ox,oy,rq,a+180)}" fill="{dark}"/>')
    vx,vy=C+rp*math.cos(math.radians(a)),C+rp*math.sin(math.radians(a))
    ix,iy=outer[-1][0]
    g.append(f'<line x1="{vx:.1f}" y1="{vy:.1f}" x2="{ix:.1f}" y2="{iy:.1f}" stroke="{dark}" stroke-width="{sw:.1f}" stroke-linecap="round"/>')
for k in range(5):
    A,B=outer[k],outer[(k+1)%5]
    p=min(A,key=lambda v: math.dist(v,(sum(x for x,_ in B)/5,sum(y for _,y in B)/5)))
    q=min(B,key=lambda v: math.dist(v,(sum(x for x,_ in A)/5,sum(y for _,y in A)/5)))
    g.append(f'<line x1="{p[0]:.1f}" y1="{p[1]:.1f}" x2="{q[0]:.1f}" y2="{q[1]:.1f}" stroke="{dark}" stroke-width="{sw:.1f}" stroke-linecap="round"/>')
parts.append(f'<g clip-path="url(#ball)">{"".join(g)}</g>')
# shading + rim
parts.append(f'<defs><radialGradient id="sh" cx="38%" cy="32%" r="75%"><stop offset="0.55" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="0.28"/></radialGradient></defs>')
parts.append(f'<circle cx="{C}" cy="{C}" r="{R}" fill="url(#sh)"/>')
# amber balance arc under the ball: "balanced teams"
parts.append(f'<circle cx="{C}" cy="{C}" r="{R+18}" fill="none" stroke="{amber}" stroke-width="14" stroke-dasharray="{math.pi*(R+18)*0.42:.1f} {math.pi*(R+18)*0.08:.1f}" transform="rotate(-157.5 {C} {C})"/>' if False else '')
open(out,'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{S}" height="{S}" viewBox="0 0 {S} {S}">{"".join(parts)}</svg>')
