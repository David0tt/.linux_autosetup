import sys
n=2560*3
results=set()
while b:=sys.stdin.buffer.read(n*1440):
 mid=b[n*720+300:n*720+303]
 right=b[n-3::n]+b[n-2::n]+b[n-1::n]
 results.add((mid.hex(),b[n-6:n].hex(),b[-n:-n+3].hex(),b[-3:].hex(),b[-n:].count(mid),sum(b[i-3:i]==mid for i in range(n,len(b)+1,n))))
print(results)
