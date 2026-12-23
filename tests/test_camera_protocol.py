"""Checks the virtual camera over the USB/IP protocol. Needs a running headless-mic."""
import socket,struct
A=('127.0.0.1',3249)
def ex(s,n):
    b=b''
    while len(b)<n:
        p=s.recv(n-len(b)); assert p,'connection lost'; b+=p
    return b
s=socket.create_connection(A,5); s.sendall(struct.pack('>HHI',0x111,0x8005,0)); r=ex(s,12+312+4); assert struct.unpack('>HHII',r[:12])==(0x111,5,0,1); assert r[-4:-1]==b'\x0e\x01\x00'; s.close()
s=socket.create_connection(A,5); s.sendall(struct.pack('>HHI32s',0x111,0x8003,0,b'camera-1')); r=ex(s,320); assert r[4:8]==b'\0'*4
seq=0
def ctl(t,q,v,i,n):
    global seq; seq+=1; d=1 if t&0x80 else 0
    s.sendall(struct.pack('>IIIIIIIIII',1,seq,65537,d,0,0,n,0,0,0)+struct.pack('<BBHHH',t,q,v,i,n)); h=ex(s,48); c,sq,_,_,_,st,ac=struct.unpack('>IIIIIiI',h[:28]); assert (c,sq)==(3,seq); return st,ex(s,ac) if d and ac else b''
st,dev=ctl(0x80,6,0x100,0,18); assert st==0 and len(dev)==18 and dev[7]==64
st,cfg=ctl(0x80,6,0x200,0,9); n=struct.unpack('<H',cfg[2:4])[0]; st,cfg=ctl(0x80,6,0x200,0,n); assert len(cfg)==n
o=9; ifs=[]
while o<n: 
    assert cfg[o]>=2; ifs+= [cfg[o+5:o+7]] if cfg[o+1]==4 else []; o+=cfg[o]
assert o==n and ifs==[b'\x0e\x01'] and cfg[4]==1
assert ctl(0x80,6,0x302,0x409,255)[1][2:].decode('utf-16le')=='Virtual Camera'
assert ctl(0,9,1,0,0)[0]==0; assert ctl(0xa1,0x81,0x200,0,1)[0]==-32
s.sendall(struct.pack('>IIIII',2,99,65537,0,0)+b'\0'*28); assert struct.unpack('>II',ex(s,48)[:8])==(4,99)
bad=socket.create_connection(A,5); bad.sendall(struct.pack('>HHI32s',0x111,0x8003,0,b'wrong')); assert ex(bad,8)[4:]==b'\0\0\0\1'
print('Camera protocol: all checks passed')
