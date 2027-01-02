local C=DunningMinimalT133Bridge
if not C then return end
local U=C.ui
local A=C.api
-- Five valid full-load samples. Only allocate the sorted copy on report.
function C.trackRAM(r,n)
 local w=r.window or {}
 if #w==5 then table.remove(w,1) end
 w[#w+1]=n;r.window=w
end
local enabled=false
local samples={}
local field
function C.run(key,fn,...)
	if not enabled then return pcall(fn,...) end
	local start=A.now()
	local ok,result=pcall(fn,...)
	local finish=A.now()
	if start and finish and finish>=start then
		local s=samples[key] or {0,0,0}
		local dt=finish-start
		s[1]=s[1]+1;s[2]=s[2]+dt;s[3]=math.max(s[3],dt)
		samples[key]=s
	end
	return ok,result
end
local function timings()
	local out={}
	for key in ("Display Menu HUD Vendor Coordinates Windows Links Gryphons"):gmatch("%S+") do
		local s=samples[key]
		if s then out[#out+1]=string.format("%s=%d/%.4f/%.4f",key,s[1],s[2]/s[1],s[3]) end
	end
	return "timing(n/avgMs/maxMs) "..(#out>0 and table.concat(out,",") or "N/A")
end
function C.summary()
	local cfg,faults=C.state()

 local rows={"DunningUI Season 4 4.5.2",A.buildTag(),cfg.stock and "STOCK" or cfg.safe and "SAFE" or "NORMAL"}
	for k in ("Display Menu Vendor Gryphons Windows Coordinates Links DeleteText"):gmatch("%S+") do
		rows[#rows+1]=k.."="..(C.coreState(k) or (faults[k] and "ERROR" or (not C.registered(k) and "NOT LOADED" or "OK")))
	end
	for k in ("fps latency"):gmatch("%S+") do rows[#rows+1]=k.."="..C.metric(k,cfg) end
	rows[#rows+1]=C.counts()
	rows[#rows+1]=C.runtimeStatus()
	rows[#rows+1]=A.perf()
 rows[#rows+1]=A.policy(rows[2])
 rows[#rows+1]=A.summary()
 
 if next(faults) then rows[#rows+1]="Check /dmin health then /dmin retry" end
 if C.vendorStatus then rows[#rows+1]=C.vendorStatus().." DELETE_TEXT="..C.deleteStatus() end
local L=C.metrics
 local b=C.bench
 if b and L.total and L.loaded==8 then
 local n=L.total

 b.full=b.full or n
 rows[#rows+1]=string.format("base %d/8 %.2f KB load %s repeat %+.2f KB peak(sampled) %.2f KB",b.count,b.start,b.count<8 and string.format("%+.2f KB",b.full-b.start) or "N/A",n-b.full,b.peak)
end
 if L.total then
  local r=C.watch
  if r and r.mask==L.mask and not C.stale then
   rows[#rows+1]=string.format("AUTO n=%d first=%.1f last=%.1f peak=%.1f KB min=%.1f KB",r.samples,r.first,r.last,r.peak,r.low or r.first)
   local w=r.window
   if w and #w==5 then
    local a={unpack(w)}
    table.sort(a)
    local rise=true;for i=2,5 do if w[i]<=w[i-1] then rise=false;break end end
    rows[#rows+1]=string.format("Memory Profiler 4.0 delta5=%+.2f KB %s",w[5]-w[1],rise and "RISING" or "MIXED/FLAT")
    rows[#rows+1]=string.format("last5 median=%.1f spread=%.1f KB %s",a[3],a[5]-a[1],a[5]<=750 and "5/5 <=750" or "over")
   end
  else
   rows[#rows+1]=C.stale and "AUTO unavailable (retry) /dmin bench reset" or "AUTO pending "..(r and "modules changed" or "first sample")..(C.nativeRAM and " / 60s" or C.clockStopped() and " / no timer" or " / HUD timer")
   r=nil
  end
  rows[#rows+1]=string.format("RAM mask=%d %s",L.mask,L.loaded==8 and (L.total<=750 and "within 750 KB" or "over 750 KB") or "partial")
  for i,id in ipairs(A.ids) do
   local v=L.ram[i]
   rows[#rows+1]=id.." "..(v and string.format("%.2f KB",v) or "OFF")..(v and r and r[i+8] and string.format(" (%+.2f)",v-r[i+8]) or "")
  end
  if C.beforeMask and not C.stale and C.beforeMask==L.mask then rows[#rows+1]=string.format("vs last pre-restart sample %+.1f KB",L.total-C.beforeRestart) end
 end
 if C.minFPS then rows[#rows+1]="combat HUD min FPS (session) "..C.minFPS end
 local h=DunningMinimalT1History.ram431
 if h and #h>0 then rows[#rows+1]="sessions n/avgKB/maxKB/fights/minFPS(0=NA)/errors(total) "..table.concat(h,",") end
 if C.lastVendor then rows[#rows+1]=C.lastVendor end
 if U.poolStats then rows[#rows+1]=U.poolStats() end

	rows[#rows+1]=timings()
 if C.loginMs then rows[#rows+1]=string.format("PLAYER_LOGIN %.3f ms",C.loginMs) end
	for _,v in ipairs(A.impact(true)) do rows[#rows+1]=v end
	return table.concat(rows," ; ")
end
function C.closeExport()
	if field then
		pcall(field.ClearFocus,field);pcall(field.Hide,field);pcall(field.SetText,field,"");field=nil
	end
end
function C.tools(msg)
 if msg=="combat" then C.capture("arm");return end
 if msg=="combat report" and not C.lastCombat then print("DunningUI: /dmin combat");return end
	if msg=="profile" then
		if not enabled then
			if not A.now() then print("Minimal: timing N/A");return end
			samples={}
		end
		enabled=not enabled
		print("Minimal",enabled and "ON" or "OFF",timings())
		return
	end
	C.closeDashboard();C.close();if C.closeProfiles then C.closeProfiles() end
 do
		local candidate=U.copyInput(UIParent,C.closeExport)
		candidate:Hide()
		candidate:SetSize(360,32);candidate:SetFrameStrata("DIALOG")
		candidate:SetPoint("CENTER");candidate:SetAutoFocus(false)
		if candidate.SetMaxLetters then candidate:SetMaxLetters(0) end
		field=candidate
	end
	local ticket
 if msg=="bug" then
  local tag=A.buildTag():gsub("/","-")
  if not tag:match("^%d+%-%d+$") then tag="unknown" end
  local issue=C.problem or "Core-MANUAL"
  if not issue:match("^%a+%-%u+$") then return end
  ticket="DUI41-"..tag.."-"..issue.."-"..C.language()
  print(C.bugLabel,ticket)
  print(C.disclosure)
  ticket="https://github.com/hosungsss/DunningUI-Season4/issues/new?title="..ticket.."&body="..ticket
 end
 local text=msg=="combat report" and C.lastCombat or ticket or msg=="github" and "https://github.com/hosungsss/DunningUI-Season4" or msg=="links" and C.lastURL() or msg=="snapshot" and A.snapshot() or C.summary()
	if field.SetWidth then field:SetWidth(msg=="github" and 530 or 360) end
 field:SetText(text);field:Show();field:SetFocus();field:HighlightText()
	print(msg=="github" and C.t("GitHub 주소 복사 Ctrl+C · 닫기 Esc|Copy GitHub URL with Ctrl+C · Esc to close") or "DunningUI: Ctrl+C / Esc")
end

function C.checkClient()
	local cfg,faults=C.state()
	print("DunningUI 4 4.5.2",A.buildTag(),C.runtimeStatus())
	print(C.t("API 변경·누락|API changes / missing"),A.impact(true,true))
	for k in ("fps latency"):gmatch("%S+") do
		local v,e=A.read(k)
		print(k,v and "OK" or e)
	end
	print("UI",UIParent and "OK" or "UNAVAILABLE",next(faults) and "CHECK" or "NO MODULE FAULT")
	print(C.counts())
	if C.utilityReady then C.featureCommand("conflicts") end
	print(C.t("상점 작업과 보호 프레임은 검사하지 않습니다.|Vendor actions and protected frames are untested."))
end

-- One opt-in encounter. Only the final aggregate survives.
local sampler,spare
local cpu=C.metrics.cpuSample
local function percentile(p,q)
 local n=math.ceil(p.frames*q)
 for i=1,251 do
  n=n-(p[i] or 0)
  if n<=0 then return i==251 and ">250" or tostring(i) end
 end
end
local ceil,guard=math.ceil,A.restricted
local function sample(_,dt)
 local p=C.probe
 if not p then return end
 if guard(dt) or type(dt)~="number" or not (dt>0 and dt<1800) then
  C.capture("cancel");return
 end
 p.seconds=p.seconds+dt
 p.frames=p.frames+1
 local i=dt>.25 and 251 or ceil(dt*1000)
 p[i]=(p[i] or 0)+1
 if dt>.033 then
  p.over33=p.over33+1
  if dt>.05 then p.slow=p.slow+1 end
  if dt>.1 then p.over100=p.over100+1 end
 end
 if dt>p.max then p.max=dt end
 if p.seconds>=1800 then C.capture("limit") end
end
function C.capture(action)
 local p=C.probe
 if action=="arm" then
  if p or A.combat() then return end
  sampler=sampler or A.frame("Frame",nil,UIParent)
  if not sampler then print("DunningUI: unavailable");return end
  local t=spare or {}
  spare=nil
  t.max,t.over33,t.over100,t.events,t.ticks,t.seconds,t.frames,t.slow=0,0,0,0,0,0,0,0
  -- Record only observed millisecond buckets, bounded at 251.

  C.probe=t;C.lastCombat=nil
  print("DunningUI: armed /dmin combat off")
 elseif not p then return
 elseif action=="start" then
  if p.active then return end
  p.active=true;p.events=0;p.ticks=0
  p.cpu,p.count,p.mask=cpu()
  if not pcall(sampler.SetScript,sampler,"OnUpdate",sample) then C.probe=nil end
 elseif action=="cancel" or p.active then
  C.probe=nil
  sampler:SetScript("OnUpdate",nil)
  if action=="cancel" or p.frames==0 or not (p.seconds>0) then return end
  local cost="N/A"
  if p.cpu and not A.combat() then
   local n,count,mask=cpu()
   if n and mask==p.mask and count==p.count and n>=p.cpu then
    cost=string.format("%.3f ms/s (%d/8) %.5f ms/frame",(n-p.cpu)/p.seconds,count,(n-p.cpu)/p.frames)
   end
  end
  C.lastCombat=string.format("DUI41 %s %s %.2fs CPU %s frames=%d p95/p99=%s/%s ms >50ms=%d events=%d ticks=%d p50=%s max=%.2fms >33ms=%d >100ms=%d avgFPS=%.1f v4.5.2 events/s=%.1f ticks/s=%.2f",A.buildTag(),action,p.seconds,cost,p.frames,percentile(p,.95),percentile(p,.99),p.slow,p.events,p.ticks,percentile(p,.5),p.max*1000,p.over33,p.over100,p.frames/p.seconds,p.events/p.seconds,p.ticks/p.seconds)
  for k in pairs(p) do p[k]=nil end
  spare=p
  print(C.lastCombat)
 end
end
