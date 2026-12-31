local _,C=...
-- One shared 3 s clock. No new timers per failure.
local pending
function C.incident(k,why)
 if k then
  -- Internal callers only pass registered module keys and normalized reason codes.
  local id=k.."-"..why
  if C.problem==id then return end
  C.problem=id;pending=true
 end
 if pending and not C.api.combat() then
  pending=nil;print("DunningUI",C.bugLabel,"/dmin bug")
 end
end


local function reset(s)
	s[2],s[3],s[4],s[5],s[6],s[7]=0,0,0,"READY",nil,nil
end
-- Slots: errors, wait ticks, strikes, successes, phase, last reason
local states={fps={0,0,0,0,"READY"},latency={0,0,0,0,"READY"}}
local function read(key,s,tick,reader)
	if s[5]~="OK" then
 if s[5]=="OPEN" then return end
	if (s[8] or s[2]>0) and (C.fighting or C.api.combat()) then return end
 if s[2]>0 then
		if not tick then return end
		s[2]=s[2]-1
 if s[2]>0 then return end
	end
	end
 local value,reason
	if reader then
		local ok,result,why=pcall(reader)
		if ok and result then value=result else reason=ok and why or "ERROR" end
	else value,reason=C.api.read(key) end
	if value then
		if s[5]=="OK" then return value end
  if s[6] then C.trace(key,"RESUMED") end
		if tick and s[4]<3 then s[4]=s[4]+1 end
		if s[4]==3 then
   s[3]=0
   if s[8] then
    s[8],s[9]=nil,nil;C.note("RECOVERED");C.trace(key,"RECOVERED")
   end
  end
		s[5]=(s[8] or s[3]>0) and "PROBATION" or "OK"
		s[6]=nil
		return value
	end
	s[4]=0
	s[1]=math.min(999999,s[1]+1)
	s[3]=s[3]+1
	if s[3]==2 then C.trace(key,"UNSTABLE") end
	if s[3]>=4 then
  s[7]=C.api.resolve(key);s[8]=true
 end
	if s[3]~=2 and s[6]~=reason then C.trace(key,reason) end
	s[6]=reason
	C.note(reason)
	s[2]=s[3]<3 and s[3] or s[3]==3 and 10 or 0
	s[5]=s[2]>0 and "WAIT" or "OPEN"
	if s[5]=="OPEN" then
  C.incident(key,reason)
		print("DunningUI",key,reason,C.t("표시 중단 · /dmin retry|paused · /dmin retry"))
	end
end
local values={}
function C.collect(cfg,tick)
 -- A nil HUD request is the separately throttled bag sample.
 if not cfg then
  if not states.bags then states.bags={0,0,0,0,"READY",nil} end
  return read("bags",states.bags,tick,C.bags)
 end
	values.fps=cfg.fps and read("fps",states.fps,tick) or nil
 values.latency=cfg.latency and read("latency",states.latency,tick) or nil
 return values,(cfg.fps and states.fps[5]~="OPEN") or (cfg.latency and states.latency[5]~="OPEN")
end
local function reviewAPI()
 if C.fighting then return end
 if pending then C.incident() end
 local cfg,faults,found
 for k,s in pairs(states) do
  if s[5]=="OPEN" then
   if not cfg then
    if not C.api.bootstrap() or C.api.combat() then return end
    cfg,faults=C.state()
    if cfg.safe or cfg.stock or not cfg.hud or faults.Display then return end
   end
   local fn=C.api.resolve(k)
   if cfg[k] and fn and fn~=s[7] and (s[9] or 0)<3 then
    reset(s);s[9]=(s[9] or 0)+1;found=true
   end
  end
 end
 if found then C.note("REBIND");C.rebind() end
end
function C.retry()
	for _,s in pairs(states) do
		if s[5]=="OPEN" or s[5]=="WAIT" then reset(s);s[9]=nil end
	end
end
function C.metric(key,cfg)
 if not key then
  for k in ("fps latency bags"):gmatch("%S+") do
   local row=states[k]
   print(k,C.metric(k,cfg),row and row[1] or 0)
  end
  return
 end
	local s=states[key]
	if cfg.safe or cfg.stock or not cfg.hud or not cfg[key] then return "OFF" end
	if not s then return "READY" end
	return s[5]..(s[6] and " / "..s[6] or "")
end
for _,event in ipairs({"PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","ADDON_LOADED"}) do
	C.listen("Resilience",event,reviewAPI)
end
C.listen("Resilience","PLAYER_REGEN_ENABLED",C.protect)
