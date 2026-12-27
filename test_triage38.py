from copy import deepcopy
import triage38 as t
def issue(n,lang='koKR',fault='fps-MISSING',build='120107-71586'):
 token=f'DUI38-{build}-{fault}-{lang}'
 return dict(number=n,body=token,title=token,labels=[],state='open')
request=t.api
def test():
 items=[issue(4),issue(1,'enUS'),issue(5),issue(9,build='120200-71601'),issue(8,fault='Vendor-ERROR'),issue(10,fault='Core-MANUAL'),issue(11,fault='Core-MANUAL')]
 items.extend([dict(issue(18),pull_request={}),dict(issue(19),body='private'),issue(20,'bad'),dict(issue(21),state='closed'),issue(22,fault='$(id)-ERROR')])
 plan=t.plan(items)
 assert len(plan)==7 and 'Open reports: 3' in plan[1][1] and 'Locales: 2' in plan[1][1]
 assert '#1.' in plan[4][1] and 'dui38:urgent-review' in plan[8][0] and 'dui38:primary' in plan[11][0]
 assert 'dui38:high' in t.plan([issue(n) for n in range(1,12)])[1][0]
 assert 'dui38:review' in t.plan([issue(n) for n in range(1,7)])[1][0]
 labels=set();comments={};calls=[]
 def fake(path,method='GET',data=None):
  parts=path.split('?')[0].split('/')
  if method!='GET':calls.append((method,path))
  if parts==['issues']:return deepcopy(items)
  if parts==['labels']:
   if data:labels.add(data['name'])
   return [{'name':x} for x in labels]
  if parts[1]=='comments':
   if method=='DELETE':del comments[int(parts[2])]
   else:comments[int(parts[2])].update(data)
   return
  n=int(parts[1]);o=next(x for x in items if x['number']==n)
  if parts[2]=='labels':
   if method=='POST':o['labels'].extend({'name':x} for x in data['labels'])
   else:o['labels'].remove({'name':t.urllib.parse.unquote(parts[3])})
   return
  if data:comments[n]=dict(id=n,user={'login':'github-actions[bot]'},**data)
  return [comments[n]] if n in comments else []
 t.api=fake;t.sync();calls.clear();t.sync();assert not calls
 items[1]['state']='closed';items[1]['labels'].append({'name':'manual'});t.sync()
 assert items[1]['labels']==[{'name':'manual'}] and 'Open reports: 2' in comments[4]['body']
 items[0]['body']='private';t.sync();assert 4 not in comments and 'Open reports: 1' in comments[5]['body']
 print('PASS classify, locales, duplicate, canonical promotion, replay, manual labels, malformed payload, close, edit')
test()

def extended():
 a=issue(61);b=issue(62,'enUS');c=issue(63)
 for ticket in (a,b):
  ticket['title']=ticket['body']=ticket['body'].replace('DUI38','DUI39')
 assert t.RX.fullmatch(a['title'].replace('DUI39','DUI40'))
 assert t.RX.fullmatch(a['title'].replace('DUI39','DUI41'))
 p=t.plan([b,c,a])
 assert '#61.' in p[62][1] and 'dui38:primary' in p[63][0]
 assert 'dui38:watch' in t.plan([issue(i) for i in range(3)])[1][0]
 assert 'dui38:urgent-review' in t.plan([issue(11,fault='Core-BLOCKED')])[11][0]
 assert len(t.plan([issue(i,build='unknown') for i in range(3)]))==3
 print('PASS versions, thresholds, unknown build, blocked action')
extended()

import unittest.mock as mock,urllib.error
failure=urllib.error.HTTPError('https://api.github.com',503,'temporary',{},None)
with mock.patch.dict(t.os.environ,GH_TOKEN='offline',GITHUB_REPOSITORY='example/test'),mock.patch.object(t.time,'sleep'),mock.patch.object(t.urllib.request,'urlopen',side_effect=failure) as http:
 for method,count in [('GET',3),('POST',1)]:
  http.reset_mock()
  try:request('issues',method)
  except urllib.error.HTTPError:pass
  else:raise AssertionError()
  assert http.call_count==count
print('PASS bounded GET retries and no POST replay')
