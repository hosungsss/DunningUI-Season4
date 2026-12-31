from pathlib import Path
import re
def build():
 # Only exact non-escaped, bilingual literals in UI modules. Core and Utility
 # can run before Shared; they must retain standalone strings.
 data={}
 for p in sorted(Path().glob('DunningMinimalT1_*/*.lua')):
  if p.parent.name.split('_')[-1] not in ('Shared','Game','Options','Studio','Diagnostics'):continue
  text=p.read_text('utf8')
  def collect(m):
   pair=m.group(1),m.group(2)
   index=data.setdefault(pair[1],(len(data)+1,pair))[0]
   return 't('+str(index)+')'
  text=re.sub(r'\bt\("([^"|\\\n]+)\|([^"|\\\n]+)"\)',collect,text)
  yield p,text
 def row(i):
  return '|'+''.join(str(n)+'|='+v[i]+'|' for n,v in data.values())
 ko,en=row(0),row(1)
 assert ']=]' not in ko+en and len(data)>80
 yield None,'do local C=DunningMinimalT133Bridge;if C then C.lex=C.language()=="koKR" and [=['+ko+']=] or [=['+en+']=] end end\n'

def catalog(text,lex):
 # Generate directly packed lookup strings so each launch allocates one
 # immutable dictionary, not hundreds of short-lived key/value strings.
 keys=re.search(r'for key in \(\[=\[(.*?)\]=\]',text)[1].split('|')
 en=re.findall(r'\[=\[(.*?)\]=\]',lex)[1]
 ids={}
 for n,label in re.findall(r'(\d+)\|=([^|]+)',en):
  assert label.strip() in keys and label.strip() not in ids
  ids[label.strip()]=(n,label)
 def sub(m):
  vals=m[2].split('|')
  assert len(keys)==len(vals)==265 and all(vals)
  def pair(k,v):
   if k not in ids:return k+'='+v
   n,label=ids[k]
   # Keep authored padding at the label boundary only.
   return n+'|'+k+'='+label.replace(k,v)
  packed='|'.join(pair(k,v) for k,v in zip(keys,vals))
  return 'if active=="'+m[1]+'" then C.words=[=[|'+packed+'|]=];C.lex=nil end'
 start=text.index(' local words')
 end=text.index('\nend\nlocal A=C.api',start)
 rows=[sub(m) for m in re.finditer(r'if active=="(....)" then words=\[=\[(.*?)\]=\]',text)]
 assert len(rows)==10
 return text[:start]+'\n'.join(rows)+text[end:]
