"""Read data only. Never import, compile or execute upstream Lua."""
import hashlib,json,re,sys
from pathlib import Path
from api36 import baseline
from maintain import registry,owners
R=Path('registry')
directory='Interface/AddOns/Blizzard_APIDocumentationGenerated'
channels=('live','ptr','ptr2','beta')
def digest(x):return hashlib.sha256(x.encode()).hexdigest()
def dumps(data):return json.dumps(data,sort_keys=True,ensure_ascii=False,indent=2)+'\n'
def save(path,data):path.write_text(dumps(data),encoding='utf8')
def scan(root):
    f=root/'version.txt'
    if f.is_symlink() or f.stat().st_size>128:raise ValueError('unsafe version')
    ver=f.read_text('utf8').strip()
    if not re.fullmatch(r'\d{1,2}\.\d{1,2}\.\d{1,2}\.\d{4,7}',ver):raise ValueError('version')
    files={};calls={}
    for filename in baseline:
        f=root/directory/filename
        if not f.exists() and not f.is_symlink():continue
        if f.is_symlink() or not f.resolve().is_relative_to(root.resolve()) or f.stat().st_size>2000000:raise ValueError(filename)
        src=f.read_text('utf8')
        files[filename]=digest(src)
        ns=re.search(r'Namespace\s*=\s*"(\w+)"',src)
        blocks=re.findall(r'(?ms)^\t\t\{\n\t\t\tName = "(\w+)",\s+Type = "Function",(.*?)^\t\t\},',src)
        if not ns or not blocks:raise ValueError('review format '+filename)
        for name,body in blocks:
            key=ns[1]+'.'+name
            if key in calls:raise ValueError('duplicate')
            calls[key]=digest(body)
    if not files:raise ValueError("no generated documents")
    # Fingerprint all remaining generated docs without executing or trusting them.
    for f in sorted((root/directory).glob("*Documentation.lua")):
        if f.name in files:continue
        if not re.fullmatch(r"[A-Za-z0-9_]+Documentation\.lua",f.name) or f.is_symlink() or not f.resolve().is_relative_to(root.resolve()) or f.stat().st_size>4000000:raise ValueError("invalid extra file")
        files[f.name]=digest(f.read_text('utf8'))
    return dict(build=ver,files=files,calls=calls)
def changes(a,b):
    before,after=a['calls'],b['calls']
    delta={}
    for k in sorted(before.keys()|after.keys()):
        if before.get(k)==after.get(k):continue
        state='added' if k not in before else 'removed' if k not in after else 'changed'
        mod=sorted({owners[id] for id,paths in registry.items() if k in paths})
        candidates=[v for v in after.keys()-before.keys() if v.split('.')[0]==k.split('.')[0] and after[v]==before.get(k)]
        delta[k]=dict(status=state,modules=mod,candidates=sorted(candidates))
    return dict(old=a['build'],new=b['build'],changes=delta,files=[k for k in sorted(a['files'].keys()|b['files'].keys()) if a['files'].get(k)!=b['files'].get(k)])
def propose(root,branch,folder=R):
    if branch not in channels:raise ValueError(branch)
    p=folder/(branch+'.json')
    new=scan(root)
    old=json.loads((p if p.exists() else folder/'live.json').read_text('utf8'))
    if old==new and p.exists():return None
    report=changes(old,new)
    major,minor,patch,_=map(int,new['build'].split('.'))
    toc=major*10000+minor*100+patch
    report.update(channel=branch,review=True,interface=toc)
    report['allowWrites']=False
    report['patch']=[]
    if branch=='live' and toc>120200 and int(new['build'].split('.')[-1])>int(old['build'].split('.')[-1]):
        for path in sorted(Path().glob('DunningMinimalT1*/*.toc')):
            line=path.read_text('utf8').splitlines()[0]
            if re.fullmatch('## Interface: [0-9, ]+',line) and str(toc) not in re.findall(r'\d+',line):
                report['patch'].append(dict(path=path.as_posix(),before=line,after=line+', '+str(toc)))
    history=folder/(branch+'-history.json')
    records=json.loads(history.read_text('utf8')) if history.exists() else []
    report['fingerprint']=digest(dumps(new))
    records.append(report)
    save(p,new);save(history,records)
    return report
def init():
    save(R/'dependencies.json',{id:dict(paths=v,owner=owners[id]) for id,v in registry.items()})
    save(R/'compatibility.json',{'120107/71586':'TARGET','120200/71601':'PTR','default':'UNTESTED'})
if __name__=='__main__':
    branch=sys.argv[2]
    result=propose(Path(sys.argv[1]),branch)
    if result:
        Path('reports').mkdir(exist_ok=True)
        save(Path('reports',branch+'.json'),result)
        print(dumps(result))
