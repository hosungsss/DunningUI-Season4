from pathlib import Path
exec(Path('launcher_test.py').read_text(encoding='utf8').split('for lang in')[0])
for lang in 'koKR enUS deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR'.split():
 vm=boot(pre+"locale='"+lang+"'")
 vm.execute('''
 right()
 local count=#items
 for i=1,40 do
  pick('restart');pick('lang')
  local languages,auto=0
  for _,b in ipairs(buttons) do
   assert(not b.action)
   if b.lang then languages=languages+1;if b.lang=='auto' then auto=b end end
  end
  assert(languages==13 and auto)
  auto:OnClick();right()
  for _,b in ipairs(buttons) do assert(not b.lang) end
  assert(#items==count and DunningMinimalT1History.RESTART==0)
 end
 pick('restart');pick('restart');assert(DunningMinimalT1History.RESTART==1)
 right();pick('lang');combat=true;fire('PLAYER_REGEN_DISABLED')
 combat=false;fire('PLAYER_REGEN_ENABLED')
 right();pick('close');assert(#items==count)
 ''')
print('PASS 12 locales, 480 swaps, stable object count, no stale actions')
