from pathlib import Path
exec(Path('game_test.py').read_text('utf8').split('def check(code')[0])
for lang in ['koKR','enUS']:
 l=boot(base+"locale='"+lang+"'"+"""
 local old=CreateFrame
 edits={}
 function CreateFrame(kind,...)
  local f=old(kind,...)
  if kind=='EditBox' then f.text='';table.insert(edits,f) end
  return f
 end
 function GetSpecialization() if not missingSpec then return 1 end end
 function GetSpecializationInfo() return specID or 104,'Guardian' end
 """)
 l.execute("""
 cmd('profiles')
 local ko=locale=='koKR'
 local link=ko and '연결+적용' or 'Link + apply'
 local p=ns.profiles
 assert(p and DunningProfilePanel.shown)
 edits[1]:SetText('Dunning')
 press(ko and '새로 저장' or 'Save new')
 assert(p.db.profiles.Dunning)
 cmd('right');assert(DunningMinimalT1DB.right)
 cmd('profiles');press('Dunning');press(link)
 assert(not DunningMinimalT1DB.right and p.db.bindings[104].name=='Dunning')
 cmd('right');specID=105;fire('PLAYER_SPECIALIZATION_CHANGED','player')
 assert(DunningMinimalT1DB.right)
 specID=104;fire('PLAYER_SPECIALIZATION_CHANGED','player')
 assert(not DunningMinimalT1DB.right)
 cmd('profiles');press(ko and '연결 해제' or 'Unbind')
 assert(not p.db.bindings[104])
 missingSpec=true;press('Dunning');press(link);assert(not next(p.db.bindings))
 missingSpec=false;press(ko and '캐릭터' or 'Character')
 edits[1]:SetText('Dunning');press(ko and '새로 저장' or 'Save new')
 press('Dunning');press(link)
 assert(p.db.bindings[104].shared and p.db.bindings[104].uid)
 assert(not p.action('link','missing',false) and p.db.bindings[104].shared)
 combat=true;assert(not p.action('link','Dunning',false) and p.db.bindings[104].shared)
 """)
 print(lang,'profile click PASS')
