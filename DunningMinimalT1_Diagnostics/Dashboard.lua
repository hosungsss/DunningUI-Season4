local C=DunningMinimalT133Bridge
if not C then return end
local U=C.ui
local t=C.t
local box,lines,safe,ready,summary,fpsLabel
local first,last,mean,count,lastPerf,pulse,trend,peak
local num=C.metrics.num
local breakdown,impact,previousCount
local parts,modules,overlap,samples,view
local function resetDashboard()

 C.liveHealth,C.memoryAlert=nil,nil
 breakdown,impact,previousCount,first,last,mean,count,lastPerf,peak,trend,pulse=nil
 parts,modules,overlap,samples,view=nil
 U.release(box)
end
function C.closeDashboard()
 C.liveHealth,C.memoryAlert=nil,nil
 if box and pcall(box.Hide,box) and C.host==box then resetDashboard() end
end
local function paint(live)
 if not parts then parts,modules,overlap,samples,view={},{},{},{},{} end
	local cfg,faults=C.state(view)
	local state=cfg.stock and "STOCK" or cfg.safe and "SAFE" or (faults.Display and "ERROR" or "OK")
	if state=="OK" and cfg.hud then
		for k in ("fps latency bags"):gmatch("%S+") do
			if cfg[k] and C.metric(k,cfg)~="OK" then state="CHECK" end
		end
	end
	local A=C.api
	local ok,f=A.call("fps")
	if ok and num(f) then
		count=math.min(10,(count or 0)+1)
		mean=(mean or f)+(f-(mean or f))/count
	else f=nil end
	local net,_,_,home,world=A.call("latency")
	if not net then home=nil;world=nil end
	local history=DunningMinimalT1History or {}
	pulse=(pulse or 0)+1
	if not live or not lastPerf or pulse%5==0 then
		local perf=A.perf()
		local totalText
  local cpu=not perf:find("CPU  N/A",1,true)
	local n,loaded=C.metrics.total,0
 for i,id in ipairs(C.api.ids) do
  local value=n and C.metrics.ram[i]

  if value then
   loaded=loaded+1
   local m=C.metrics.cpu[i]
			local prev=samples[i]
			samples[i+8]=prev and value>prev+1 and math.min(5,samples[i+8]+1) or 0
			samples[i]=value
			parts[loaded]=(samples[i+8]>=5 and "|cffffbf69+|r" or "")..id:sub(1,2).." "..string.format("%.0f",value).."/"..(cpu and num(m) and string.format("%.1f",m) or "-")
		end
	end
	breakdown=n and loaded.."/8 KB/ms   "..table.concat(parts,"  ",1,loaded) or "RAM N/A"
	if previousCount~=loaded or not n then first,last,peak,trend=nil,nil,nil,0;previousCount=loaded end
	if not n then C.memoryAlert=nil;totalText="N/A" else
	first=first or n
	trend=last and n>last+1 and math.min(5,(trend or 0)+1) or 0
	if trend==5 and not C.memoryAlert then C.trace("RAM","RISING") end
	C.memoryAlert=trend==5
	peak=math.max(n,peak or 0)
	last=n
	totalText=string.format("Total %.1f KB   %+.1f  peak %.1f%s",n,n-first,peak,trend>=5 and "  |cffffbf69CHECK|r" or trend>0 and " UP" or " -")
  end
  lastPerf=perf.."  /  "..totalText
		impact=A.impact(true,true)
	end
	local tint=state=="OK" and C.color() or state=="ERROR" and "|cffff647c" or "|cffffbf69"
	summary:SetText("HUD    "..tint..(cfg.hud and state or "OFF").."|r             Menu    "..(faults.Menu and "|cffff647cERROR" or C.color().."OK").."|r             Core 6.1")
	fpsLabel:SetText((f and math.floor(f) or "-").." FPS                     "..(num(world) or "-").." ms                     "..C.color()..C.autoStatus().."|r")
	local i,count=0,0
	for k,flag in ("Display hud Coordinates coords Gryphons gryphon Windows move Vendor vendor Links url"):gmatch("(%a+) (%a+)") do
		i=i+1
		local enabled=flag=="vendor" and (cfg.sell or cfg.repair) or cfg[flag]
		local yield=flag~="hud" and C.conflict(flag)
		if yield then count=count+1;overlap[count]=flag end
		modules[i]=k.." "..(C.coreState(k) or faults[k] and "ERROR" or enabled and not cfg.safe and not cfg.stock and (yield and "YIELD" or "ON") or "OFF")
	end
	lines:SetText(table.concat({
		t("모듈 상태|Module status").."    "..C.metric("fps",cfg).." / "..C.metric("latency",cfg).."     avg "..(mean and math.floor(mean) or "-").."    Home "..(num(home) or "-").." ms",
		lastPerf.."\n"..breakdown.."\n"..C.t("로그인 HUD 표본 |Login HUD sample ")..(C.loginKB or "–").." KB   /   "..C.scene(),
		table.concat(modules,"   ",1,3),
		table.concat(modules,"   ",4,6),
		C.runtimeStatus(),
		"Core 6.1   RECOVERED "..(history.RECOVERED or 0).."  ISOLATED "..(history.ISOLATED or 0).."   API ! "..impact,
		"Overlap   "..(count>0 and table.concat(overlap," / ",1,count) or "-"),
		t("정상 설정 사본    |Snapshot    ")..(C.snapshot() and "OK" or "–").."    "..C.latest()
	},"\n\n"))
	safe:SetText(cfg.safe and t("안전 모드 해제|Exit safe mode") or t("안전 모드|Safe mode"))
end

function C.dashboard()
	C.close()
	if not ready or C.host~=box then C.closeDashboard();do
	if not ready then
  box=U.dialog("DunningMinimalT1Health",588,566)
		box:SetScript("OnHide",resetDashboard)
	end
	U.mount(box)
	U.label(20,-19,"|cff58f2cfDunningUI|r  /  "..t("시스템 진단 4.4.2|Health 4.4.2"),"GameFontNormalLarge")
	summary=U.label(22,-51)
	fpsLabel=U.label(22,-81,"","GameFontNormalLarge")
	lines=U.label(22,-127,"","GameFontHighlightSmall")
	if lines.SetWidth then lines:SetWidth(546);lines:SetHeight(294) end
	if lines.SetJustifyV then lines:SetJustifyV("TOP") end
	local function selectAction(b)
  local cmd=b.duKey
  if cmd=="close" then C.closeDashboard();return end
  if cmd~="refresh" then C.command(cmd) end
  if C.host==box and not pcall(paint) then C.closeDashboard() end
 end
 for x,y,w,k,label in ("535,12,36,close,X;18,433,130,refresh,새로 고침|Refresh;154,433,129,recovery,복구 이력|Recovery;296,433,130,modules,모듈|Modules;432,433,130,restart,모듈 재시작|Restart;18,467,266,safe,;296,467,266,restore,정상 설정 복원|Restore;18,501,266,export,보고서 복사|Copy report;296,501,266,profile,시간 측정 전환|Toggle timing;"):gmatch("(%d+),(%d+),(%d+),(%w+),([^;]*);") do
  local b=U.button(tonumber(x),-tonumber(y),tonumber(w),t(label),selectAction)
  b.duKey=k
  if k=="safe" then safe=b end
 end
 ready=true
end end
	U.fit(box,610,583)
	paint();box:Show()
	C.liveHealth=function()
		if C.host==box and box:IsShown() and not C.api.combat() then paint(true) else C.liveHealth=nil;C.memoryAlert=nil end
	end
end

C.diagnosticsReady=type(C.checkClient)=="function" and C.metrics~=nil
