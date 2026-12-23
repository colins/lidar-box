import re,sys,collections
for f in sys.argv[1:]:
    v=re.findall(r'vertex (\S+ \S+ \S+)',open(f).read())
    T=[v[i:i+3] for i in range(0,len(v),3)]
    E=collections.Counter(); P={}
    def find(a):
        while P.setdefault(a,a)!=a: P[a]=P[P[a]]; a=P[a]
        return a
    vol=0
    for t in T:
        for i in range(3): E[(t[i],t[(i+1)%3])]+=1
        P[find(t[1])]=find(t[0]); P[find(t[2])]=find(t[0])
        a,b,c=[list(map(float,p.split())) for p in t]
        vol+=(a[0]*(b[1]*c[2]-b[2]*c[1])-a[1]*(b[0]*c[2]-b[2]*c[0])+a[2]*(b[0]*c[1]-b[1]*c[0]))/6
    bad=sum(1 for (a,b),n in E.items() if E[(b,a)]!=n)
    print(f,'open_edges',bad,'bodies',len({find(a) for a in P}),'solid_cm3',round(vol/1000))
