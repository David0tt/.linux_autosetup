import csv,collections
v=collections.Counter()
for row in list(csv.reader(open('vulkan/results.csv')))[1:]:
 v[tuple(row[1:])]+=1
assert len(v)==71 and set(v.values())=={2}
rows=list(csv.reader(open('pixman/results.csv')))[1:]
assert len(rows)==len(set(tuple(r[1:4]) for r in rows))==484
with open('sway-scale-results.csv','w') as file:
 out=csv.writer(file)
 out.writerow('resolution,n,config_scale,reported_scale,logical_width,logical_height,integral_in_exact_math,missing_right_columns,missing_bottom_rows,coverage,vulkan_cross_checked'.split(','))
 for row in rows:
  _,w,h,n,s,l,t,x,y,*_=row
  checked=bool(v.pop(tuple(row[1:]),0))
  w,h,n,x,y=map(int,[w,h,n,x,y])
  out.writerow([f'{w}x{h}',n,f'{n/120:.6f}',s,l,t,120*w%n==120*h%n==0,x,y,'OK' if x+y==0 else 'Gap',checked])
  if n in [128,144,150,160,161,168,170,180,192,200,204]:print(w,n,x,y)
assert not v
