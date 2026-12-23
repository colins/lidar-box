import re,zlib,struct,math,os
def load(n):
    v=[tuple(map(float,m)) for m in re.findall(r'vertex (\S+) (\S+) (\S+)',open(f'out/{n}.stl').read())]
    return [v[i:i+3] for i in range(0,len(v),3)]
M={n:load(n) for n in ['tub','lid','m_lidar','m_pi','m_usb']}
# printed lid is flipped; put it back in place
M['lid']=[[(x,-y,62-z) for x,y,z in t] for t in M['lid']]
C={'tub':(74,144,217),'lid':(245,166,35),'m_lidar':(70,70,70),'m_pi':(60,150,80),'m_usb':(200,80,60)}
def render(name,az,el,lift,cut=False,W=1100,H=800):
    a,e=math.radians(az),math.radians(el)
    r=(math.cos(a),math.sin(a),0); f=(-math.sin(a)*math.cos(e),math.cos(a)*math.cos(e),-math.sin(e))
    u=(r[1]*f[2]-r[2]*f[1],r[2]*f[0]-r[0]*f[2],r[0]*f[1]-r[1]*f[0])
    d=lambda p,q:p[0]*q[0]+p[1]*q[1]+p[2]*q[2]
    tris=[]
    for n,T in M.items():
        if n not in lift: continue
        for t in T:
            t=[(x,y,z+lift[n]) for x,y,z in t]
            p=[(d(v,r),d(v,u),d(v,f)) for v in t]
            A=[t[1][i]-t[0][i] for i in range(3)];B=[t[2][i]-t[0][i] for i in range(3)]
            N=(A[1]*B[2]-A[2]*B[1],A[2]*B[0]-A[0]*B[2],A[0]*B[1]-A[1]*B[0]);L=math.sqrt(d(N,N)) or 1
            s=0.4+0.6*abs(d(N,(0.3,0.45,0.84)))/L
            tris.append((p,bytes(int(c*s) for c in C[n]),n))
    xs=[q[0] for p,_,_ in tris for q in p];ys=[q[1] for p,_,_ in tris for q in p]
    k=min((W-40)/(max(xs)-min(xs)),(H-40)/(max(ys)-min(ys)))
    cx=(max(xs)+min(xs))/2;cy=(max(ys)+min(ys))/2
    img=bytearray(b'\xff'*(W*H*3));Z=[1e18]*(W*H)
    for p,col,n in tris:
        (x0,y0,z0),(x1,y1,z1),(x2,y2,z2)=[((q[0]-cx)*k+W/2,H/2-(q[1]-cy)*k,q[2]) for q in p]
        den=(y1-y2)*(x0-x2)+(x2-x1)*(y0-y2)
        if abs(den)<1e-9: continue
        for y in range(max(0,int(min(y0,y1,y2))),min(H-1,int(max(y0,y1,y2))+1)+1):
            for x in range(max(0,int(min(x0,x1,x2))),min(W-1,int(max(x0,x1,x2))+1)+1):
                l0=((y1-y2)*(x-x2)+(x2-x1)*(y-y2))/den;l1=((y2-y0)*(x-x2)+(x0-x2)*(y-y2))/den;l2=1-l0-l1
                if l0<-1e-6 or l1<-1e-6 or l2<-1e-6: continue
                z=l0*z0+l1*z1+l2*z2;i=y*W+x
                if z<Z[i]: Z[i]=z;img[3*i:3*i+3]=col
    raw=b''.join(b'\0'+bytes(img[y*W*3:(y+1)*W*3]) for y in range(H))
    c=lambda t,b:struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
    open(f'out/{name}.png','wb').write(b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>IIBBBBB',W,H,8,2,0,0,0))+c(b'IDAT',zlib.compress(raw))+c(b'IEND',b''))
allm={n:0 for n in M}
render('assembled',145,28,allm)
render('exploded',130,28,{'tub':0,'m_lidar':60,'m_pi':60,'m_usb':60,'lid':150})
render('inside_top',180,89,{n:0 for n in M if n!='lid'})
render('side',90,0,allm)
