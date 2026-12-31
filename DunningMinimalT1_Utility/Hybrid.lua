local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local marks,changes={},{}
local tones={modern=1,heritage=4,minimal=7}
local rgb={.345,.949,.812,1,.72,.28,.86,.87,.89}
local function valid(o)
 if A.restricted(o) or not o then return end
 if o.IsForbidden and o:IsForbidden() then return end
 return true
end
-- Own the decorative regions, never resize, reparent or hide a Blizzard button.
local function stripe(key,parent,color)
 if not valid(parent) or not parent.CreateTexture then return end
 local line=marks[key]
 if not line then
  line=parent:CreateTexture(nil,"OVERLAY")
  marks[key]=line
 end
 line:ClearAllPoints()
 line:SetPoint("BOTTOMLEFT",parent,"BOTTOMLEFT",4,1)
 line:SetPoint("BOTTOMRIGHT",parent,"BOTTOMRIGHT",-4,1)
 line:SetHeight(color==tones.heritage and 3 or 2)
 line:SetColorTexture(rgb[color],rgb[color+1],rgb[color+2],.88)
 line:Show()
end
local function alpha(o,value)
 if not valid(o) or not o.GetAlpha or not o.SetAlpha or (o.IsProtected and o:IsProtected()) then return end
 local before=o:GetAlpha()
 if A.restricted(before) or type(before)~="number" or not (before>value and before<=1) then return end
 changes[o]={before,value}
 o:SetAlpha(value)
end
local function revert(o,entry)
 if not valid(o) or (o.IsProtected and o:IsProtected()) then return false end
 local current=o:GetAlpha()
 if A.restricted(current) or type(current)~="number" then return false end
 if math.abs(current-entry[2])<.0001 then
  o:SetAlpha(entry[1])
  local now=o:GetAlpha()
  if A.restricted(now) or type(now)~="number" or math.abs(now-entry[1])>=.0001 then return false end
 end
 return true
end
local function clear()
 if A.combat() then return false end
 local done=true
 for _,line in pairs(marks) do if not pcall(line.Hide,line) then done=false end end
 for o,entry in pairs(changes) do
  local ok,v=pcall(revert,o,entry)
  if ok and v then changes[o]=nil else done=false end
 end
 return done
end
local function paint(h)
 local c=tones[h.id]
 if not c or A.mode(nil,true)=="READ_ONLY" or C.futureDB then return end
 if h.bar==true and not C.overlap("gryphon") then stripe("bar",MainActionBar or MainMenuBar,c) end
 if h.units==true and A.loaded("ElvUI")==false and A.loaded("BetterBlizzFrames")==false then
  stripe("player",PlayerFrame,c);stripe("target",TargetFrame,c)
 end
 if h.map==true and A.loaded("SexyMap")==false and A.loaded("ElvUI")==false then
  alpha(MinimapBorder,.15)
  if valid(MinimapCluster) then alpha(MinimapCluster.BorderTop,.15) end
  stripe("map",Minimap,c)
 end
 if h.chat==true and not C.overlap("url") then
  alpha(ChatFrame1Background,0)
  stripe("chat",ChatFrame1,c)
 end
end
local active,failed,dirty
local function stop()
 active=nil
 dirty=not clear()
 if dirty then C.trace("Hybrid","RESTORE") end
end
local function start(cfg)
 if A.combat() then return end
 failed=false
 if active or dirty or next(changes) then stop() end
 if dirty or next(changes) then failed=true;return end
 if not cfg or not C.hybrid or cfg.safe or cfg.stock then return end
 active=true
 if not pcall(paint,C.hybrid) then failed=true;stop();C.note("ERROR") end
end
C.register("Hybrid",start,stop)
local function peers(event,id)
 if not active then return end
 if event=="ADDON_LOADED" and (A.restricted(id) or type(id)~="string" or not (" SexyMap BetterBlizzFrames ElvUI Bartender4 Dominos GW2_UI NDui Prat-3.0 WIM "):find(" "..id.." ",1,true)) then return end
 if not A.combat() then start(C.state()) end
end
C.listen("Hybrid","PLAYER_ENTERING_WORLD",peers)
C.listen("Hybrid","ADDON_LOADED",peers)
function C.restoreLook()
 if active then return false end
 return clear()
end
function C.applyLook(d)
 if A.combat() or C.futureDB then return false end
 local p=DunningMinimalT1Prefs
 if type(p)~="table" or p.version~=1 then return false end
 local old=C.hybrid
 local state=C.state()
 if d and (not tones[d.id] or state.safe or state.stock or A.mode(nil,true)=="READ_ONLY") then return false end
 local prior=C.themeName():lower()
 local base=old and old.base or prior
 if not tones[base] then base="modern" end
 local h
 if d then
  h={id=d.id,base=base,v=1}
  for k in ("caps bar units map chat idle"):gmatch("%a+") do h[k]=d[k]==true end
 end
 p.hybrid=h;C.hybrid=h
 if h or old then
  local id=h and h.id or base
  if C.setTheme then C.setTheme(id) else C.chooseTheme(id) end
 end
 C.refreshOptional()
 if h and (failed or not active) then
  C.hybrid=old;p.hybrid=old
  if C.setTheme then C.setTheme(prior) else C.chooseTheme(prior) end
  C.refreshOptional()
  return false
 end
 if not h and not (C.restoreLook() and C.restoreCaps()) then
  print(C.t("일부 복원 미완료. /reload 확인|Restore incomplete. Check /reload"))
  return false
 end
 return true
end
