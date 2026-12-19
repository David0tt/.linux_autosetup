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
  print(w,h,fmt,end=' ')
  assert (w,h,stride)==(2560,1440,10240)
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
from collections import Counter
print(pixel(50,50),Counter(pixel(x,1439) for x in range(w)).most_common(3),Counter(pixel(2559,y) for y in range(h)).most_common(3),pixel(2558,1438))
