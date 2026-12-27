"""Only parse the finite public report format. Never run posted code or print raw issue text."""
import time,urllib.error,collections,json,os,re,urllib.request,urllib.parse
RX=re.compile(r'DUI(?:3[89]|4[01])-(\d{5,6}-\d{4,8}|unknown)-(Core|Display|Menu|Vendor|Coordinates|Gryphons|Windows|Links|fps|latency|bags)-(MANUAL|ERROR|BLOCKED|MISSING|INVALID|ISOLATED|RESTRICTED)-(enUS|koKR|deDE|frFR|esES|itIT|ptBR|ruRU|zhCN|zhTW|jaJP|trTR)',re.ASCII)
MARK='<!-- dui38-auto -->'
def plan(items):
    groups=collections.defaultdict(list)
    result={}
    for i in items:
        if 'pull_request' in i:continue
        n=int(i['number'])
        body=(i.get('body') or '').strip()
        m=RX.fullmatch(body)
        if any(l['name'].startswith('dui38:') for l in i['labels']):result[n]=(set(),None)
        if m and body==i['title'] and i['state']=='open':
            build,module,reason,lang=m.groups()
            # Unverified reports without a build or fault may be unrelated.
            unique=n if build=='unknown' or reason=='MANUAL' else 0
            groups[body[:5],build,module,reason,unique].append((n,lang))
    for (version,build,module,reason,_),entries in groups.items():
        master=min(entries)[0]
        count=len(entries)
        locales=len({l for n,l in entries})
        severity='urgent-review' if module=='Vendor' or reason=='BLOCKED' else 'high' if count>=10 else 'review' if count>=5 else 'watch' if count>=3 else 'normal'
        for n,lang in entries:
            labels={'dui38:'+x for x in [module,reason,severity,'primary' if n==master else 'duplicate']}
            text=(f'Open reports: {count} · Locales: {locales}. Counts reflect issues, not unique users.' if n==master else f'Related report: #{master}.')
            result[n]=labels,MARK+'\n'+text
    return result
def api(path,method='GET',data=None):
    url='https://api.github.com/repos/'+os.environ['GITHUB_REPOSITORY']+'/'+path
    req=urllib.request.Request(url,method=method,headers={'Authorization':'Bearer '+os.environ['GH_TOKEN'],'Content-Type':'application/json','Accept':'application/vnd.github+json'},data=None if data is None else json.dumps(data).encode())
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req,timeout=20) as r:
                return json.loads(r.read() or b'null')
        except urllib.error.HTTPError as e:
            if method!='GET' or attempt==2 or e.code not in (429,500,502,503,504): raise
            time.sleep(min(60,int(e.headers.get('Retry-After',2**attempt))))
        except (urllib.error.URLError,TimeoutError):
            if method!='GET' or attempt==2:raise
            time.sleep(2**attempt)
def pages(path):
    for page in range(1,101):
        rows=api(path+('&' if '?' in path else '?')+'per_page=100&page='+str(page))
        yield from rows
        if len(rows)<100:return
    raise RuntimeError('pagination limit')
def sync():
    items=list(pages('issues?state=all&sort=created&direction=asc'))
    by_id={i['number']:i for i in items}
    desired=plan(items)
    if not desired:return
    known={l['name'] for l in pages('labels')}
    for n,(want,text) in desired.items():
        path=f'issues/{n}'
        old={l['name'] for l in by_id[n]['labels'] if l['name'].startswith('dui38:')}
        for label in sorted(want-known):
            api('labels','POST',{'name':label,'color':'b60205' if label.endswith('urgent-review') else '0969da'})
            known.add(label)
        if want-old:api(path+'/labels','POST',{'labels':sorted(want-old)})
        comments=[c for c in pages(path+'/comments') if c['user']['login']=='github-actions[bot]' and (c.get('body') or '').startswith(MARK)]
        if not comments and text:api(path+'/comments','POST',{'body':text})
        for idx,c in enumerate(comments):
            key='issues/comments/'+str(int(c['id']))
            if idx or not text:api(key,'DELETE')
            elif c['body']!=text:api(key,'PATCH',{'body':text})
        for l in old-want:api(path+'/labels/'+urllib.parse.quote(l,safe=''),'DELETE')
if __name__=='__main__':sync()
