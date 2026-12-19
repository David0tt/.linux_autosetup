import csv,math,struct,collections
f=lambda x:struct.unpack('f',struct.pack('f',x))[0]
bykey={}
for renderer in ['pixman','vulkan']:
 a=collections.defaultdict(list)
 mismatches=[]
 for r in list(csv.reader(open(renderer+'/results.csv')))[1:]:
  _,w,h,n,s,l,t,x,y,u,v,c=r
  w,h,n,l,t,x,y,u,v=map(int,(w,h,n,l,t,x,y,u,v));s=float(s)
  assert u==(h-2)*bool(x) and v==(w-2)*bool(y) and (c=='True')==(x+y==0),r
  assert (int(f(w/s)),int(f(h/s)))==(l,t),r
  pred=(w-math.floor(f(l*s)+.5),h-math.floor(f(t*s)+.5))
  if pred!=(x,y):mismatches.append((w,n,pred,x,y))
  key=w,n
  if key in bykey and bykey[key]!=(x,y):print("difference",r,bykey[key])
  bykey[key]=(x,y)
  exact=120*w%n==120*h%n==0
  a[w].append((n,x+y==0,exact,l,t,x,y))
 print(renderer,len(mismatches),mismatches[:15])
 for w,rows in a.items():
  print(w,len(rows),collections.Counter((p,e) for n,p,e,*_ in rows))
  if renderer=='pixman':
   print('pass',*[n for n,p,*_ in rows if p])
   print('failed exact',*[r for r in rows if r[2] and not r[1]])
   print('near',*[r for r in rows if 164<=r[0]<=172])
