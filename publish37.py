"""Run on a trusted default branch after passing the local gate."""
import json,subprocess,sys,re
from pathlib import Path
def run(*args):return subprocess.check_output(args,text=True).strip()
def publish(channel,base,run=run):
 if channel not in ('live','ptr','ptr2','beta') or not re.fullmatch('[A-Za-z0-9][A-Za-z0-9._/-]*',base):raise ValueError()
 files=['registry/'+channel+'.json','registry/'+channel+'-history.json','reports/'+channel+'.json']
 if not Path(files[-1]).exists():return 'unchanged'
 run('git','add','--',*files)
 if not run('git','diff','--cached','--name-only','--',*files):return 'unchanged'
 report=json.loads(Path(files[-1]).read_text('utf8'))
 name='automation/api-'+channel+'-'+report['fingerprint'][:12]
 if run('gh','pr','list','--state','open','--head',name,'--json','number','--jq','.[].number'):return 'pending review'
 title='API review '+channel+' '+report['new']
 run('git','switch','-c',name)
 run('git','-c','user.name=github-actions[bot]','-c','user.email=41898282+github-actions[bot]@users.noreply.github.com','commit','-m',title,'--',*files)
 # No forced updates. Reuse a remote branch only when it has identical content.
 remote=run('git','ls-remote','--heads','origin','refs/heads/'+name)
 if remote:
  run('git','fetch','origin','refs/heads/'+name)
  if run('git','diff','--name-only','HEAD','FETCH_HEAD'):raise RuntimeError('Review existing branch before retry')
 else:run('git','push','origin','HEAD:refs/heads/'+name)
 return run('gh','pr','create','--draft','--base',base,'--head',name,'--title',title,'--body',
  'Review '+files[-1]+' and module dependencies. Changed functions '+str(len(report['changes']))+
  '. Metadata and proposed TOC edits only. No new write privileges. Check PTR, combat and memory before approval. Delete branch after review.')
if __name__=='__main__':print(publish(*sys.argv[1:]))
