-- Vendor Engine 3.0. A visit owns two independent, single-use permissions.
local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local cfg,visit,checking
local function amount(v)
 return not A.restricted(v) and type(v)=="number" and v>=0 and v<math.huge and v==math.floor(v)
end
local function fault(key)
 local s=visit
 if not s then return end
 if key=="cost" or key=="money" or key=="canRepair" then s.badRepair=true end
 if s.fault then return end
 s.fault=key
 C.note("ERROR");C.note("Vendor");C.incident("Vendor","ERROR")
end
local function read(key)
 local ok,v=A.call(key)
 if ok and not A.restricted(v) then return v end
 fault(key)
end
local function clock()
 local ok,v=pcall(GetTime)
 if ok and not A.restricted(v) and type(v)=="number" and v>=0 and v<math.huge then return v end
end
local function count()
 local fn=A.resolve("junkCount")
 if not fn then return nil,"ABSENT" end
 local ok,n=pcall(fn)
 if ok and amount(n) then return n end
 fault("count");return nil,"UNKNOWN"
end
-- Only compare delayed sales with the original poor-quality slots.
local function snapshot(old)
 local api=C_Container
 if not api or not api.GetContainerNumSlots or not api.GetContainerItemInfo then return end
 local t=old or {}
 local n=0
 for bag=0,5 do
  local slots=api.GetContainerNumSlots(bag)
  if not amount(slots) or slots>256 then return end
  for slot=1,slots do
   local item=api.GetContainerItemInfo(bag,slot)
   if A.restricted(item) then return end
   if item then
    if A.restricted(item.quality) or not amount(item.quality) then return end
    if item.quality==0 then
     local id,qty,link=item.itemID,item.stackCount,item.hyperlink
     if not amount(id) or not amount(qty) or A.restricted(link) or type(link)~="string" then return end
     local pos=bag*512+slot
     if old then
      if old[n+1]~=pos or old[n+2]~=id or old[n+3]~=qty or old[n+4]~=link then return end
     else
      t[n+1],t[n+2],t[n+3],t[n+4]=pos,id,qty,link
     end
     n=n+4
    end
   end
  end
 end
 if n>0 and n==#t then return t end
end
local function inventory(old)
 local ok,t=pcall(snapshot,old)
 if ok then return t end
end
local function visible()
 if A.restricted(MerchantFrame) or not MerchantFrame then return false end
 local ok,v=pcall(MerchantFrame.IsShown,MerchantFrame)
 return ok and not A.restricted(v) and v==true
end
local function gate()
 if not cfg or not (cfg.sell or cfg.repair) then return "OFF" end
 if A.combat() then return "COMBAT" end
 local tag=A.buildTag()
 if C.futureDB then return "SCHEMA" end
 if A.mode(tag)=="READ_ONLY" then return "BUILD" end
 if read("shift")~=false then return "SHIFT/UNKNOWN" end
 return C.conflict("vendor")
end
local function fail()
 C.note("Vendor");C.incident("Vendor","ERROR")
 return "ERROR"
end
local function send(s,key,...)
 if visit~=s or s.stop or (s.expired and not (key=="repair" and s.credit)) or not visible() then return "PAUSED" end
 local reason=gate()
 if reason then s.stop=reason;return "PAUSED" end
 -- Consume before calling Blizzard, including exceptions and synchronous events.
 if visit~=s or s.stop then return "PAUSED" end
 if A.capability(key=="junk" and "sell" or "repair")~="READY" then return "PAUSED" end
 s[key]=true
 local ok,result,extra=A.call(key,...)
 if not A.receipt(ok,result,extra) then fault(key);return "ERROR" end
 return "SENT"
end
local function sale(s,first)
 if s.junk then
  if s.sale=="SENT" and count()==0 then s.sale="CLEAR" end
  return
 end
 if s.expired or s.sale~="WAIT" then return end
 local n,why=count()
 if first then
  s.initial=n
  if n==0 then s.sale="EMPTY";return end
  if why=="UNKNOWN" or (why=="ABSENT" and A.policy(A.buildTag())~="TARGET") then s.sale="UNKNOWN";return end
 elseif not n or n~=s.initial then s.sale="BAG_CHANGED";return end
 if A.capability("sell")~="READY" then s.sale="MISSING";return end
 local allowed=A.flag(read("junkOK"))
 if allowed==nil then fault("junkOK");s.sale="UNKNOWN";return end
 if visible() and allowed then
  if s.items and not inventory(s.items) then s.sale="BAG_CHANGED";return end
  s.items=nil
  s.sale=send(s,"junk")
 elseif first and n then s.items=inventory()
 elseif not n then s.sale="UNKNOWN" end
end
local function repair(s)
 if s.badRepair or (s.repair and s.fix~="SENT") then return end
 if not s.repair and s.expired and not s.credit then return end
 if A.capability("repair")~="READY" then
  if not s.repair then s.fix="MISSING";s.badRepair=true end
  return
 end
 local service=A.flag(read("canRepair"))
 if service==nil then fault("canRepair");if not s.repair then s.fix="UNKNOWN" end;return end
 if not service then
  if not s.repair then s.fix="NO_SERVICE" end
  return
 end
 local cost,can=A.quote()
 if not cost then
  fault("cost");if not s.repair then s.fix="UNKNOWN" end
 elseif s.repair then
  if cost==0 then s.fix="CLEAR" end
 elseif cost==0 then s.fix="INTACT"
 elseif can~=true then s.fix="WAIT"
 else
  local cash=read("money")
  if not amount(cash) then fault("money");s.fix="UNKNOWN"
  elseif cash<cost then s.fix="FUNDS";s.balance=cash;s.due=cost
  elseif s.expired and (cash<=s.balance or cost~=s.due) then return
  else s.fix=send(s,"repair",false) end
 end
end
local function verify(s)
 if A.combat() or not visible() then return end
 if s.sale=="SENT" and count()==0 then s.sale="CLEAR" end
 if s.fix=="SENT" then
  local cost=A.quote()
  if cost==0 then s.fix="CLEAR" end
 end
end
local function step(s,first,event)
 if not s.stop and not s.expired then s.stop=gate() end
 if s.stop then verify(s);return end
 local now=s.start and clock()
 if s.start and (not now or now<s.start) then s.stop="CLOCK";verify(s);return end
 if s.start and now-s.start>=8 then s.expired=true end
 if s.expired then
  verify(s)
  if event~="PLAYER_MONEY" or not now or now-s.start<8 or now-s.start>=15
   or s.sale~="CLEAR" or s.fix~="FUNDS" or s.repair or gate() or not visible() then return end
  s.credit=true;repair(s);s.credit=nil
  return
 end
 if not visible() then
  if first and s.sale=="WAIT" then
   s.initial=count()
   if s.initial==0 then s.sale="EMPTY" elseif not s.initial then s.sale="UNKNOWN"
   else s.items=inventory() end
  end
  s.frame=true;return
 end
 s.frame=nil
 if s.sale~="OFF" then sale(s,first) end
 if visit==s and not s.stop and s.fix~="OFF" and visible() then repair(s) end
end
local function check(s,first,event)
 if s~=visit or checking then return end
 checking=true
 local ok=pcall(step,s,first,event)
 checking=nil
 if not ok then s.stop=fail() end
end
local function set(v)
 if visit and (not v or not cfg or v.sell~=cfg.sell or v.repair~=cfg.repair) then visit.stop="REOPEN" end
 cfg=v
end
C.register("Vendor",set,function() set(nil) end)
C.listen("Vendor","MERCHANT_CLOSED",function() visit=nil end)
C.listen("Vendor","PLAYER_REGEN_DISABLED",function() if visit then visit.stop="COMBAT" end end)
local delay={.06,.12,.24,.48,.96,1.14,2,2,1}
-- A single wakeup across visits. The callback holds no old visit.
local pending,arming
local schedule
local function wake()
 pending=nil
 local s=visit
 if not s or arming or s.stop or s.expired then return end
 s.tick=s.tick+1
 if s.tick>=#delay then s.expired=true end
 check(s,false,"TIMER")
 schedule(s)
end
schedule=function(s)
 if pending or visit~=s or s.stop or s.expired then return end
 if s.sale~="WAIT" and s.sale~="SENT" and (s.fix=="OFF" or s.fix=="CLEAR" or s.fix=="ERROR") then return end
 pending=true;arming=true
 local ok,v=A.call("after",delay[s.tick+1],wake)
 arming=nil
 if not ok or A.restricted(v) or v==false or not pending then
  pending=nil;s.noTimer=true
  if not s.start then s.expired=true end
 end
end
C.listen("Vendor","MERCHANT_SHOW",function()
 if visit or checking or arming then return end
 local s={tick=0,sale=cfg and cfg.sell and "WAIT" or "OFF",fix=cfg and cfg.repair and "WAIT" or "OFF"}
 visit=s
 checking=true;s.start=clock();checking=nil
 check(s,true)
 schedule(s)
end)
local function update(event)
 local s=visit
 if not s or checking or arming then return end
 if s.stop and s.sale~="SENT" and s.fix~="SENT" then return end
 if event=="BAG_UPDATE_DELAYED" and s.sale=="WAIT" and not s.items then s.sale="BAG_CHANGED" end
 if s.sale~="SENT" and s.fix~="SENT" and not (s.expired and event=="PLAYER_MONEY" and s.fix=="FUNDS") and
  (s.expired or (s.sale~="WAIT" and (s.fix=="OFF" or s.fix=="CLEAR" or s.fix=="ERROR"))) then return end
 if s.start and event~="PLAYER_REGEN_ENABLED" and event~="PLAYER_MONEY" then
  checking=true
  local stamp=clock()
  checking=nil
  if stamp and s[event]==stamp then
   if s[event.."Again"]==stamp then return end
   s[event.."Again"]=stamp
  end
  s[event]=stamp
 end
 check(s,false,event)
end
for _,event in ipairs({"MERCHANT_UPDATE","PLAYER_MONEY","BAG_UPDATE_DELAYED","UPDATE_INVENTORY_DURABILITY","PLAYER_REGEN_ENABLED"}) do C.listen("Vendor",event,update) end
function C.vendorStatus()
 local s=visit
 local function current(active,key)
  if not active then return "OFF" end
  if not s then return "IDLE" end
  if s.stop=="REOPEN" then return "PAUSED" end
  return s[key]
 end
 local reason=not (cfg and (cfg.sell or cfg.repair)) and "OFF" or not s and "CLOSED" or s.stop or s.expired and "READ_ONLY" or s.frame and "FRAME" or s.noTimer and "EVENT_ONLY" or "OK"
 if reason=="READ_ONLY" and s.sale=="CLEAR" and s.fix=="FUNDS" and s.start then
  local now=clock()
  if now and now>=s.start+8 and now<s.start+15 then reason="CREDIT_WAIT" end
 end
 return "SELL="..current(cfg and cfg.sell,"sale").." REPAIR="..current(cfg and cfg.repair,"fix").." GATE="..reason..(s and s.fault and " API_ERROR="..s.fault or "")
end
