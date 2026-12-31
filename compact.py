"""Source-only release packing. No bytecode shipped or loaded. Compare the Lua compiler's instructions and constants before accepting shorter debug-local names."""
import re,string
from lupa.lua51 import LuaRuntime
runtime=LuaRuntime(encoding=None)
compile_src=runtime.eval(b'function(s) local f=loadstring(s,"@check"); if f then return string.dump(f) end end')
def metadata(buf):
 if not buf or buf[:6]!=b'\x1bLua\x51\x00' or buf[6]!=1: return None
 n,t,op,num=buf[7:11];off=12
 def take(size):
  nonlocal off
  v=buf[off:off+size];off+=size
  return v
 def integer(size=n):return int.from_bytes(take(size),'little')
 def word():return take(integer(t))
 names=set()
 def chunk():
  word()
  header=take(2*n+4)
  code=take(integer()*op)
  const=[]
  for _ in range(integer()):
   k=integer(1)
   const.append((k,word() if k==4 else take({0:0,1:1,3:num}[k])))
  children=[chunk() for _ in range(integer())]
  lines=take(integer()*n)
  ranges=[]
  for _ in range(integer()):
   names.add(word()[:-1]);ranges.append(take(n*2))
  for _ in range(integer()):names.add(word()[:-1])
  return header,code,const,children,lines,ranges
 body=chunk()
 assert off==len(buf)
 return body,names
token=re.compile(rb'''--[^\n]*|\[=\[.*?\]=\]|"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|[a-zA-Z_]\w*''',re.S)
def shrink(src):
 base=metadata(compile_src(src))
 if not base:return src
 symbols=base[1]
 ids=set(token.findall(src))
 short=iter(x for x in [i.encode() for i in string.ascii_letters]+[('_'+i).encode() for i in string.ascii_letters] if x not in ids)
 hits={}
 for m in token.finditer(src):
  k=m[0]
  if k not in symbols or len(k)<2 or k in (b'self',b'registry',b'owners'):continue
  prev=src[:m.start()].rstrip()[-2:]
  if prev.endswith(b':') or (prev.endswith(b'.') and prev!=b'..'):continue
  if prev.endswith((b'{',b',')) and re.match(rb'\s*=[^=]',src[m.end():]):continue
  hits.setdefault(k,[]).append(m.span())
 # Reuse a small set of existing local names in disjoint scopes.
 # The compiler comparison below must still match all instructions and constants.
 names={}
 for k in sorted(hits,key=lambda x:(-len(x),x)):
  for v in b'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ':
   name=bytes([v])
   if name in ids:continue
   spans=hits[k]
   if any(names[j]==name and not (hits[j][-1][1]<spans[0][0] or spans[-1][1]<hits[j][0][0]) for j in names):continue
   names[k]=name;break
  else:names[k]=next((v for v in short if v not in names.values()),k)
 def attempt(keys):
  nonlocal src
  parts=[];i=0
  for a,b,v in sorted((a,b,names[k]) for k in keys for a,b in hits[k]):
   parts.extend((original[i:a],v));i=b
  parts.append(original[i:])
  return b''.join(parts)
 original=src
 used=[]
 def add(keys):
  nonlocal src
  if not keys:return
  result=attempt(used+keys)
  r=metadata(compile_src(result))
  if r and r[0]==base[0]:src=result;used.extend(keys)
  elif len(keys)>1:
   k=len(keys)//2;add(keys[:k]);add(keys[k:])
 add(list(names))
 return src


