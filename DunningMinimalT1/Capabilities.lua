-- Core 5.0. Resolve current functions on each check, never cache callable references.
local _,C=...
local A=C.api
local contracts={
 sell="junk junkOK shift",repair="repair cost canRepair money shift",
 game="info write",delete="hook frame",hud="fps latency clock",
 menu="frame loadUI",map="map position",bags="bags"
}
local writes={sell=true,repair=true,game=true,delete=true}
local state,detail,restored={},{},0
local function mode(tag)
 local policy=A.policy(tag)
 if policy=="TARGET" or policy=="PATCH" then return policy end
 return "READ_ONLY"
end
A.mode=mode
local function inspect(id,tag)
 if not contracts[id] then return "UNKNOWN" end
 if writes[id] then
  if C.futureDB then return "SCHEMA" end
  if mode(tag)=="READ_ONLY" then return "BUILD" end
  if not A.bootstrap() then return "GUARD" end
  if id=="delete" and type(StaticPopup_Show)~="function" then return "MISSING","StaticPopup_Show" end
  if id=="sell" and mode(tag)=="PATCH" and not A.resolve("junkCount") then return "MISSING","junkCount" end
 end
 for key in contracts[id]:gmatch("%S+") do
  local fn,reason=A.resolve(key)
  if not fn then return reason,key end
 end
 return "READY"
end
function A.capability(id,tag)
 local result,key=inspect(id,tag or A.buildTag())
 if contracts[id] then
  if state[id] and state[id]~=result then
   if C.trace then C.trace(id,result) end
   if result=="READY" then restored=math.min(999999,restored+1) end
  end
  state[id],detail[id]=result,key
 end
 return result,key
end
function A.scan()
 local tag=A.buildTag()
 for id in pairs(contracts) do A.capability(id,tag) end
end
function A.summary()
 A.scan()
 local out={"Core 5.0",A.buildTag(),mode(A.buildTag()),"API_RESTORED="..restored,C.futureDB and "DB=SESSION" or "DB=3"}
 for id in ("hud menu sell repair game delete map bags"):gmatch("%S+") do
  out[#out+1]=id.."="..state[id]..(detail[id] and "/"..detail[id] or "")
 end
 return table.concat(out," ")
end
-- These adapters only normalize public return values. Never retry a write.
function A.flag(v)
 if A.restricted(v) then return end
 if type(v)=="boolean" then return v end
 if type(v)=="number" and (v==0 or v==1) then return v==1 end
end
function A.receipt(ok,v,extra)
 if not ok or A.restricted(v) or A.restricted(extra) or extra~=nil then return false end
 return v==nil or v==true
end
function A.quote()
 local ok,cost,can,extra=A.call("cost")
 if not ok or A.restricted(cost) or A.restricted(can) or A.restricted(extra) or extra~=nil then return end
 if type(cost)~="number" or cost<0 or cost>=9007199254740992 or cost~=math.floor(cost) then return end
 -- Do not infer personal-spending permission from a missing flag.
 if type(can)~="boolean" then return end
 return cost,can
end
C.listen("Menu","PLAYER_ENTERING_WORLD",function()
 if not A.combat() then A.scan();if C.refreshDelete then C.refreshDelete() end end
end)

