from pathlib import Path
exec(Path('launcher_test.py').read_text('utf8').split('for lang in')[0])
launcher=pre
exec(Path('game_test.py').read_text('utf8').split('def check(code')[0])
pre=base+launcher
codes='koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split()
for code in codes+['esMX','enGB','xxXX']:
 expected={'esMX':'esES','enGB':'enUS','xxXX':'enUS'}.get(code,code)
 l=boot(pre+"locale='"+code+"'")
 assert l.eval('ns.language()')==expected
 l.execute("""
 right();pick('lang')
 local choices={}
 for _,b in ipairs(buttons) do if b.lang then choices[b.lang]=b end end
 assert(choices.koKR and choices.trTR and choices.auto)
 choices.trTR:OnClick();assert(DunningUILanguage=='trTR')
 cmd('lang jaJP');assert(DunningUILanguage=='jaJP')
 cmd('lang invalid');assert(DunningUILanguage=='jaJP')
 cmd('lang auto');assert(DunningUILanguage==nil)
 cmd('');assert(ns.labels.hud and DunningMinimalT1Menu.shown)
 cmd('profiles');assert(DunningProfilePanel.shown)
 cmd('studio');assert(DunningStudio2.shown)
 cmd('game');assert(ns.gameReady and ns.game.by.autoLootDefault)
 cmd('diag');assert(ns.diagnosticsReady)
 cmd('export');assert(exportBox.selected:find('Alpha 3.9',1,true))
 assert(timers==1 and DunningMinimalT1History.ERROR==0)
 """)
 if expected not in ['enUS','koKR']:
  assert l.eval('ns.t("설정|Settings")')!='Settings'
  assert l.eval('ns.game.by.autoLootDefault.label')!='Auto loot'
  assert l.eval('ns.t("설정|Missing translation")')=='Missing translation'
 if code in codes:
  v=boot(pre+"DunningUILanguage='"+code+"'")
  assert v.eval("ns.language()")==code
  v.execute("cmd('');assert(ns.optionsReady)")
 print(code,'PASS')

import zipfile,re
payload=next(Path('DunningMinimalT1').glob('Languages.lua'),Path('DunningMinimalT1/Loader.lua')).read_text('utf8')
packs=re.findall(r'\[=\[(.*?)\]=\]',payload)
assert len(packs)==12
notice=packs.pop(0).split('|')
assert len(notice)==12 and {item.split(':',1)[0] for item in notice}==set(codes)
for item in notice:
 code,label,description=item.split(':',2)
 assert label and description
 vm=boot(pre+"locale='"+code+"'")
 assert vm.eval("ns.bugLabel")==label and vm.eval("ns.disclosure")==description
assert len(packs)==11
for row in packs:
 assert len(row.split('|'))==229 and all(s.strip() for s in row.split('|'))

keys=packs[-1].split('|')
assert len(set(keys))==229
for code,values in zip(codes[2:],packs[:-1]):
 l=boot(pre+"locale='"+code+"'")
 tr=l.eval("ns.t")
 for key,val in zip(keys,values.split('|')):
  assert tr("test|"+key)==val,(code,key)
