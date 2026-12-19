def capture(W,H):
 globals_by_id={}
 import socket,struct,os,array,mmap
 s=socket.socket(socket.AF_UNIX)
 s.connect(os.path.join(os.environ['XDG_RUNTIME_DIR'],os.environ['WAYLAND_DISPLAY']))
 def pack(*v):return struct.pack('I'*len(v),*v)
 def send(i,op,p,fd=None):
  s.sendmsg([pack(i,((8+len(p))<<16)|op)+p],[] if fd is None else [(socket.SOL_SOCKET,socket.SCM_RIGHTS,array.array('i',[fd]))])
 def event():
  i,h=struct.unpack('II',s.recv(8,socket.MSG_WAITALL))
  return i,h&65535,s.recv((h>>16)-8,socket.MSG_WAITALL)
 send(1,1,pack(2));send(1,0,pack(3))
 while True:
  i,op,p=event()
  if i==3:break
  if i==2:
   name,n=struct.unpack_from('II',p)
   k=p[8:7+n]
   a={b'wl_output':4,b'wl_shm':5,b'zwlr_screencopy_manager_v1':6}.get(k)
   if a:globals_by_id[a]=p[:-4]+pack(1,a)
 for a in (4,5,6):send(2,0,globals_by_id[a])
 send(6,0,pack(7,0,4))
 while True:
  i,op,p=event()
  if i==1 and op==0:raise Exception(p)
  if i!=7:continue
  if op==0:
   fmt,w,h,stride=struct.unpack('IIII',p)
   assert (w,h,stride)==(W,H,W*4) and fmt in (0,1)
   fd=os.memfd_create('capture');os.ftruncate(fd,h*stride)
   b=mmap.mmap(fd,h*stride)
   send(5,0,pack(8,h*stride),fd)
   send(8,0,pack(9,0,w,h,stride,fmt))
   send(7,0,pack(9))
  if op==3:raise Exception('failed')
  if op==2:break
 def pixel(x,y):
  j=y*stride+4*x
  return b[j:j+3].hex()
 s.close();os.close(fd)
 mid=pixel(w//2,h//2)
 def counts(edge):
  return sum(p!=mid for p in edge)
 r=counts(pixel(w-1,y) for y in range(h-2))
 d=counts(pixel(x,h-1) for x in range(w-2))
 def gap(dx,dy):
  for k in range(5):
   if pixel(w-1-dx*k if dx else w//2,h-1-dy*k if dy else h//2)==mid:return k
  return 5
 result=mid,gap(1,0),gap(0,1),r,d,pixel(w-1,h-1)==mid
 b.close()
 return result
import subprocess as sp,json,time,csv,sys,os
def msg(*args):
 return json.loads(sp.check_output(['swaymsg','-r',*args]))
writer=csv.writer(sys.stdout)
writer.writerow('renderer width height n scale logical_width logical_height right_gap bottom_gap right_mismatches_excl_last2 bottom_mismatches_excl_last2 corner_ok'.split())
assert msg('-t','get_outputs')[0]['name']=='HEADLESS-1'
for W,H in [(2560,1440),(1920,1080),(2880,1920),(3840,2160)]:
 msg('output','HEADLESS-1','mode',f'{W}x{H}')
 time.sleep(.15)
 for n in range(120,241):
  gpu=os.environ['WLR_RENDERER']=='vulkan'
  if gpu and n not in [120,128,144,150,160,165,166,167,168,169,170,171,180,192,200,204,240] and 120*W%n+120*H%n:continue
  msg('output','HEADLESS-1','scale',str(n/120))
  o=msg('-t','get_outputs')[0]
  assert abs(o['scale']-n/120)<1e-6
  time.sleep(.035)
  for col in (['2299cc','ff8800'] if gpu else ['2299cc' if n%2==0 else 'ff8800']):
   msg('output','HEADLESS-1','bg','#'+col,'solid_color')
   for attempt in range(15):
    time.sleep(.04)
    mid,*stats=capture(W,H)
    if mid==bytes.fromhex(col)[::-1].hex():break
   else:raise Exception((W,H,n,mid))
   writer.writerow([os.environ['WLR_RENDERER'],W,H,n,o['scale'],o['rect']['width'],o['rect']['height'],*stats])
   sys.stdout.flush()
