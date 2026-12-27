local _,C=...
-- One shared 3 s clock. No new timers per failure.
local keys={"fps","latency","bags"}

local function reset(s)
	s[2],s[3],s[4],s[5],s[6]=0,0,0,"READY",nil
end
-- Slots: errors, wait ticks, strikes, successes, phase, last reason
local states={}
for i=1,2 do
	local key=keys[i]
	states[key]={0,0,0,0,"READY",nil}
end
local function read(key,s,tick,reader)
	if s[5]=="OPEN" then return end
	if s[2]>0 then
		if not tick or C.api.combat() then return end
		s[2]=s[2]-1
		if s[2]>0 then return end
	end
	local value,reason
	if reader then
		local ok,result,why=pcall(reader)
		if ok and result then value=result else reason=ok and why or "ERROR" end
	else value,reason=C.api.read(key) end
	if value then
		if s[6] then C.trace(key,"RESUMED") end
		if s[5]=="OK" then return value end
		if tick and s[4]<3 then s[4]=s[4]+1 end
		if s[4]>=3 then s[3]=0;s[4]=3 end
		s[5]=s[3]>0 and "PROBATION" or "OK"
		s[6]=nil
		return value
	end
	s[4]=0
	s[1]=math.min(999999,s[1]+1)
	s[3]=s[3]+1
	if s[3]==2 then C.trace(key,"UNSTABLE") end
	if reason=="MISSING" then C.missing(key) end
	if s[3]~=2 and s[6]~=reason then C.trace(key,reason) end
	s[6]=reason
	C.note(reason)
	s[2]=s[3]<3 and s[3] or s[3]==3 and 10 or 0
	s[5]=s[2]>0 and "WAIT" or "OPEN"
	if s[5]=="OPEN" then
		print("DunningUI",key,reason,C.t("표시 중단 · /dmin retry|paused · /dmin retry"))
	end
end
local values={}
function C.collect(cfg,tick)
	local active=false
	values.fps=nil;values.latency=nil
	for i=1,2 do
		local key=keys[i]
		local s=states[key]
		if cfg[key] then
			values[key]=read(key,s,tick)
			if s[5]~="OPEN" then active=true end
		end
	end
	return values,active
end
function C.bagText(tick)
	if not states.bags then states.bags={0,0,0,0,"READY",nil} end
	return read("bags",states.bags,tick,C.bags)
end
function C.reopen(key)
	local s=states[key]
	if s and s[6]=="MISSING" and s[5]=="OPEN" then reset(s);return true end
end
function C.retry()
	for _,s in pairs(states) do
		if s[5]=="OPEN" or s[5]=="WAIT" then reset(s) end
	end
end
function C.metric(key,cfg)
	local s=states[key]
	if cfg.safe or cfg.stock or not cfg.hud or not cfg[key] then return "OFF" end
	if not s then return "READY" end
	return s[5]..(s[6] and " / "..s[6] or "")
end
function C.health(cfg)
	for _,key in ipairs(keys) do
		local s=states[key]
		print(key,C.metric(key,cfg),s and s[1] or 0)
	end
end
