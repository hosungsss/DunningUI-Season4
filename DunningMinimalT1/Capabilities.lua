-- Core 7.0. Resolve current functions on each check, never cache callable references.
local _,C=...
local A=C.api
local contracts={
 sell="junk junkOK shift",repair="repair cost canRepair money shift",
 game="info write",delete="hook frame",hud="fps latency clock",
 menu="frame loadUI",map="map position",bags="bags"
}

local state,restored,changes={},0,0
local order="hud menu sell repair game delete map bags"
local function mode(tag,visual)
 tag=tag or A.buildTag()
 local policy=A.policy(tag)
 if policy=="TARGET" or policy=="PATCH" then return policy end
 if policy=="PTR" and (visual or A.ptr) and A.bootstrap() then
  local ok,v,b,_,toc=A.call("build")
  if ok and not A.restricted(v) and v=="12.2.0" and not A.restricted(b) and not A.restricted(toc) and toc==120200 and (b=="71601" or b==71601) then return "PATCH" end
 end
 return "READ_ONLY"
end
A.mode=mode
function A.capability(id,tag)
 if A.restricted(id) or type(id)~="string" or A.restricted(tag) or (tag~=nil and type(tag)~="string") then return "UNKNOWN" end
 local keys=contracts[id]
 if not keys then return "UNKNOWN" end
 local result,key="READY"
 if id=="sell" or id=="repair" or id=="game" or id=="delete" then
  local policy=not C.futureDB and mode(tag)
  if C.futureDB then result="SCHEMA"
  elseif policy=="READ_ONLY" then result="BUILD"
  elseif not A.bootstrap() then result="GUARD"
  elseif id=="delete" and type(StaticPopup_Show)~="function" then result,key="MISSING","StaticPopup_Show"
  elseif id=="sell" and policy=="PATCH" and not A.resolve("junkCount") then result,key="MISSING","junkCount" end
 end
 if result=="READY" then
  for k in keys:gmatch("%S+") do
   local fn,reason=A.resolve(k)
   if not fn then result,key=reason,k;break end
  end
 end
 local old=state[id]
 if old and old~=result then
  changes=math.min(999999,changes+1);C.trace(id,result)
  if result=="READY" then restored=math.min(999999,restored+1) end
 end
 state[id]=result
 return result,key
end
function A.scan(tag)
 tag=tag or A.buildTag()
 for id in order:gmatch("%S+") do A.capability(id,tag) end
end
function A.summary()
 local tag=A.buildTag()
 local out={"Core 7.0 (Core 5.0 compatible)",tag,mode(tag),false,C.futureDB and "DB=SESSION" or "DB=3"}
 for id in order:gmatch("%S+") do
  local v,k=A.capability(id,tag)
  out[#out+1]=id.."="..v..(k and "/"..k or "")
 end
 out[4]="API_RESTORED="..restored.." API_CHANGES="..changes
 return table.concat(out," ")
end
C.listen("Menu","PLAYER_ENTERING_WORLD",function()
 if not C.fighting and not A.combat() then A.scan();if C.refreshDelete then C.refreshDelete() end end
end)

