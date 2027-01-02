local _,C=...
local A=C.api
local ticker,invalid

local active={}
-- One low-frequency timer independent of HUD. No per-frame polling.
local wait,native,ended=10
local function monitor()
 if A.combat() then return end
 local r=C.watch or {}
 local n,m,mask=A.measure("mem",r)
 if not n then return false end
 C.stale=nil
 if r.mask~=mask then
  r.window=nil
  r.mask,r.count,r.first,r.peak,r.samples,r.low=mask,m,n,n,0,n
  for i=1,8 do r[i+8]=r[i] end
 end
 r.samples=r.samples+1;r.last=n;r.peak=math.max(r.peak,n)
 r.low=math.min(r.low,n)
 r.sum=(r.sum or 0)+n;r.all=(r.all or 0)+1;r.top=math.max(r.top or 0,n)
 if mask==255 and m==8 and C.trackRAM then C.trackRAM(r,n) end
 C.watch=r
 return true
end
local function pulse()
 if ended or C.fighting then return end
 local ok,valid=pcall(monitor)
 if not ok or valid==false then if C.watch then C.watch.window=nil end;C.stale,C.beforeMask,C.beforeRestart=true,nil,nil end
end
function C.startWatch()
 if native or ended or not C_Timer or type(C_Timer.NewTicker)~="function" or type(C_Timer.NewTimer)~="function" then return end
 local ok,t=pcall(C_Timer.NewTicker,60,function() if native then pulse() end end)
 if ok and not A.restricted(t) and (type(t)=="table" or type(t)=="userdata") and type(t.Cancel)=="function" then native=t;C.nativeRAM=true end
end
function C.endWatch()
 if ended then return end;ended=true
 if native then pcall(native.Cancel,native);native=nil end
 local r=C.watch
 if not r or C.futureDB then return end
 local h=DunningMinimalT1History
 local a=h.ram431 or {}
 if #a>=10 then table.remove(a,1) end
 a[#a+1]=string.format("%d/%.1f/%.1f/%d/%d/%d",r.all,r.sum/r.all,r.top,C.encounters or 0,C.minFPS or 0,h.ERROR or 0)
 h.ram431=a
end
local function step()
 if C.probe then C.probe.ticks=C.probe.ticks+1 end
	local hud=active.Display
	if hud then hud() end
	-- Map labels were cleared on combat entry. All remaining jobs require peace.
 if C.fighting then return end
 if not native then
  wait=wait-1
  if wait==0 then wait=20;pulse() end
 end
 if C.game.armed() and not pcall(C.game.sync) then
		C.trace("Game","SYNC");pcall(C.game.stop)
	end
	local map=active.Coordinates;if map then map() end
	if C.liveHealth and not pcall(C.liveHealth) then C.liveHealth=nil;C.memoryAlert=nil;C.trace("Diagnostics","PAUSED") end
	if C.needsProtection then C.protect() end
end
function C.shared(key,callback)
	if invalid or active[key] then error("timer state") end
	if not ticker then ticker=A.timer(step) end
	active[key]=callback
	return {Cancel=function()
		if active[key]~=callback then return end
		active[key]=nil
		if not next(active) and ticker then
			local old=ticker;ticker=nil
			if not pcall(old.Cancel,old) then invalid=true;error("cancel failed") end
		end
	end}
end

-- Restart only read-only output modules. Never replay merchant actions.
local pending={}

function C.cancelRecovery(faults)
	if C.cancelVerify then C.cancelVerify() end
	-- Clear interrupted read-only retries so leaving stock/safe can reapply.

	for m in pairs(pending) do
		if faults then faults[m[1]]=nil end
		m.attempt,m.good,m.waiting,pending[m]=nil,nil,nil,nil
	end
end
function C.stable(m,ok)
	if not m.attempt or C.fighting then return end
	if not A.bootstrap() or invalid or not active[m[1]] then C.fail(m);return end
	if ok==false then
		m.good=0;m.bad=(m.bad or 0)+1
		if m.bad==3 then C.trace(m[1],"UNSTABLE");C.fail(m) end
		return
	end
	m.bad=nil
	m.good=(m.good or 0)+1
	if m.good>=3 then m.attempt=nil;m.good=nil;C.note("RECOVERED");C.trace(m[1],"STABLE") end
end
local function recover(m,read,faults,key)
	local now=read()
	if not faults[m[1]] or now.stock or now.safe then return end
	faults[m[1]]=nil
	if not now[key] then m.attempt=nil;return end
	if A.ready(m[1],now) and C.run(m[1],m[2],now,m) then
		C.clearIsolation(m[1]);C.trace(m[1],"VERIFY")
	else C.fail(m) end
end
function C.schedule(m,read,faults)
	if not m[1] then m[1],m[2],m[3]=m.name,m.apply,m.stop end
	if m[1]~="Display" and m[1]~="Coordinates" then return end
	if pending[m] then return end
	if invalid or not A.bootstrap() then C.isolate(m);return end
	local cfg=read()
	local key=m[1]=="Display" and "hud" or "coords"
	if cfg.stock or cfg.safe or not cfg[key] then return end
	m.good,m.waiting,m.bad=0,nil,nil
	local n=(m.attempt or 0)+1
	m.attempt=n
	local now=GetTime
	if n==1 and type(now)=="function" then
		local ok,v=pcall(now)
		if ok and not A.restricted(v) and type(v)=="number" and v>=0 and v<math.huge then
			if not m.since or v<m.since or v-m.since>=60 then m.since,m.bursts=v,0 end
			m.bursts=m.bursts+1
			if m.bursts>3 then C.trace(m[1],"FLAPPING");C.isolate(m);return end
		end
	end
	local delay=n==1 and 3 or n==2 and 9 or n==3 and 30
	if not delay then C.isolate(m);return end
	-- One slot per failed display. The callback identity guards against stale timers.
	local function run()
		if pending[m]~=run then return end
		if not A.bootstrap() then
			pending[m]=nil;C.trace(m[1],"GUARD");C.isolate(m);return
		end
		if C.fighting or A.combat() then m.waiting=true;return end
		m.waiting,pending[m]=nil,nil
		local ok=pcall(recover,m,read,faults,key)
		if not ok then
			pending[m]=nil;faults[m[1]]=true;pcall(m[3])
			C.trace(m[1],"RETRY ERROR");C.isolate(m)
		end
		pcall(C.protect)
	end
	pending[m]=run;C.trace(m[1],"RETRY "..delay)
	local ok,result=A.call("after",delay,run)
	if pending[m]==run and (not ok or A.restricted(result) or result==false) then
		pending[m]=nil;C.isolate(m)
	end
end
function C.resumeRecovery()
	if not next(pending) then return end
	local hud,map
	for m,job in pairs(pending) do
		if m.waiting then
			if m[1]=="Display" then hud=job else map=job end
		end
	end
	if hud then hud() end
	if map then map() end
end
function C.retryState(k)
	for m,job in pairs(pending) do if m[1]==k then return m.waiting and "COMBAT" or "RETRY" end end
end
function C.clocks() return ticker,pending end
local function blocked(_,name)
 if A.restricted(name) or type(name)~="string" then return end
 for i,id in ipairs(A.ids) do
  if name==(i==1 and "DunningMinimalT1" or A.packages[id:lower()]) then
   C.note("BLOCKED");C.incident("Core","BLOCKED");return
  end
 end
end
C.listen("Runtime","ADDON_ACTION_BLOCKED",blocked)
C.listen("Runtime","ADDON_ACTION_FORBIDDEN",blocked)
function C.clockStopped() return not ticker and not invalid end
function C.verifyRestore()
	if not C.clockStopped() then C.trace("Display","CANCEL") end
end
