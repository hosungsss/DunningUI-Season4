local C=DunningMinimalT133Bridge
if not C then return end
local t=C.t
local box,lines,safe,ready,summary,fpsLabel
local first,last,mean,count,lastPerf,pulse,trend,peak
local num=C.metrics.num
local breakdown,impact,previousCount
local parts,modules,overlap={},{},{}
local samples,rising={},{}
local function memory(cpu)
	local n,loaded=0,0
	for i,id in ipairs({"Core","Options","Game","Studio","Utility","Diagnostics","Bags","Shared"}) do
		local active=C.metrics.active(id)
		if active==nil then n=nil end
		if active then
			loaded=loaded+1
			local pkg=i==1 and "DunningMinimalT1" or "DunningMinimalT1_"..id
			local ok,v=C.api.call("mem",pkg)
			local available,m
			local value=ok and num(v)
			local prev=samples[i]
			rising[i]=prev and value and value>prev+1 and math.min(5,rising[i]+1) or 0
			samples[i]=value or nil
			if cpu then available,m=C.api.call("cpu",pkg) end
			if n and value then n=n+value else n=nil end
			parts[loaded]=(rising[i]>=5 and "|cffffbf69+|r" or "")..id:sub(1,2).." "..(value and string.format("%.0f",value) or "-").."/"..(available and num(m) and string.format("%.1f",m) or "-")
		end
	end
	breakdown=loaded.."/8 KB/ms   "..table.concat(parts,"  ",1,loaded)
	if previousCount~=loaded then first,last,peak,trend=nil,nil,nil,0;previousCount=loaded end
	if not n then C.memoryAlert=nil;last=nil;first=nil;peak=nil;trend=0;return "N/A" end
	first=first or n
	trend=last and n>last+1 and math.min(5,(trend or 0)+1) or 0
	if trend==5 and not C.memoryAlert then C.trace("RAM","RISING") end
	C.memoryAlert=trend==5
	peak=math.max(n,peak or 0)
	last=n
	return string.format("Total %.1f KB   %+.1f  peak %.1f%s",n,n-first,peak,trend>=5 and "  |cffffbf69CHECK|r" or trend>0 and " UP" or " -")
end
function C.closeDashboard()
	C.liveHealth=nil;C.memoryAlert=nil
	if box then pcall(box.Hide,box) end
end
local function paint(live)
	local cfg,faults=C.state()
	local state=cfg.stock and "STOCK" or cfg.safe and "SAFE" or (faults.Display and "ERROR" or "OK")
	if state=="OK" and cfg.hud then
		for _,k in ipairs({"fps","latency","bags"}) do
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
		lastPerf=perf.."  /  "..memory(not perf:find("CPU  N/A",1,true))
		impact=A.impact(true,true)
	end
	local tint=state=="OK" and C.color() or state=="ERROR" and "|cffff647c" or "|cffffbf69"
	summary:SetText("HUD    "..tint..(cfg.hud and state or "OFF").."|r             Menu    "..(faults.Menu and "|cffff647cERROR" or C.color().."OK").."|r             Core 3.9")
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
		"Core 3.9   RECOVERED "..(history.RECOVERED or 0).."  ISOLATED "..(history.ISOLATED or 0).."   API ! "..impact,
		"Overlap   "..(count>0 and table.concat(overlap," / ",1,count) or "-"),
		t("정상 설정 사본    |Snapshot    ")..(C.snapshot() and "OK" or "–").."    "..C.latest()
	},"\n\n"))
	safe:SetText(cfg.safe and t("안전 모드 해제|Exit safe mode") or t("안전 모드|Safe mode"))
end
local builds=0
local function build()
	if not ready then
		if builds>=3 then error("reload required") end
		builds=builds+1
		local name=builds==1 and "DunningMinimalT1Health" or "DunningMinimalT1Health"..builds
		box=C.dialog(name,588,566)
		box:SetScript("OnHide",function() C.liveHealth=nil;C.memoryAlert=nil;breakdown=nil;impact=nil;previousCount=nil;first=nil;last=nil;mean=nil;count=nil;lastPerf=nil;peak=nil;trend=nil;pulse=nil;for i=1,8 do samples[i]=nil;rising[i]=nil;parts[i]=nil;modules[i]=nil;overlap[i]=nil end;C.release(box) end)
	end
	C.mount(box,nil,588)
	C.label(20,-19,"|cff58f2cfDunningUI|r  /  "..t("시스템 진단 3.4 Final|Health 3.4 Final"),"GameFontNormalLarge")
	summary=C.label(22,-51)
	fpsLabel=C.label(22,-81,"","GameFontNormalLarge")
	lines=C.label(22,-127,"","GameFontHighlightSmall")
	if lines.SetWidth then lines:SetWidth(546);lines:SetHeight(294) end
	if lines.SetJustifyV then lines:SetJustifyV("TOP") end
	local function button(x,y,w,label,cmd)
		return C.button(x,-y,w,label,function()
			if not cmd then C.closeDashboard();return end
			if C.api.combat() then return end
			if cmd~="refresh" then C.command(cmd) end
			if C.host==box and not pcall(paint) then C.closeDashboard() end
		end)
	end
	button(535,12,36,"X")
	button(18,433,130,t("새로 고침|Refresh"),"refresh")
	button(154,433,129,t("복구 이력|Recovery"),"recovery")
	button(296,433,130,t("모듈|Modules"),"modules")
	button(432,433,130,t("모듈 재시작|Restart"),"restart")
	safe=button(18,467,266,"","safe")
	button(296,467,266,t("정상 설정 복원|Restore"),"restore")
	button(18,501,266,t("보고서 복사|Copy report"),"export")
	button(296,501,266,t("시간 측정 전환|Toggle timing"),"profile")
	ready=true
end
function C.dashboard()
	C.close()
	if not ready or C.host~=box then C.closeDashboard();build() end
	C.fit(box,610,583)
	paint();box:Show()
	C.liveHealth=function()
		if C.host==box and box:IsShown() and not C.api.combat() then paint(true) else C.liveHealth=nil;C.memoryAlert=nil end
	end
end

C.diagnosticsReady=type(C.checkClient)=="function" and C.metrics~=nil
