local C=DunningMinimalT133Bridge
if not C then return end
local A=C.api
local enabled=false
local samples={}
local field,attempts=nil,0
function C.run(key,fn,...)
	if not enabled then return pcall(fn,...) end
	local start=C.api.now()
	local ok,result=pcall(fn,...)
	local finish=C.api.now()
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
	for _,key in ipairs({"Display","Menu","HUD","Vendor","Coordinates","Windows","Links","Gryphons"}) do
		local s=samples[key]
		if s then out[#out+1]=string.format("%s=%d/%.4f/%.4f",key,s[1],s[2]/s[1],s[3]) end
	end
	return "timing(n/avgMs/maxMs) "..(#out>0 and table.concat(out,",") or "N/A")
end
function C.summary()
	local cfg,faults=C.state()
	local rows={"DunningUI Season 4 Alpha 3.9",C.api.buildTag(),cfg.stock and "STOCK" or cfg.safe and "SAFE" or "NORMAL"}
	for _,k in ipairs({"Display","Menu","Vendor","Gryphons","Windows","Coordinates","Links"}) do
		rows[#rows+1]=k.."="..(C.coreState(k) or (faults[k] and "ERROR" or (not C.registered(k) and "NOT LOADED" or "OK")))
	end
	for _,k in ipairs({"fps","latency"}) do rows[#rows+1]=k.."="..C.metric(k,cfg) end
	rows[#rows+1]=C.counts()
	rows[#rows+1]=C.runtimeStatus()
	rows[#rows+1]=C.api.perf()
 rows[#rows+1]=A.policy(rows[2])
local L=C.metrics
 local b=C.bench
 if b and L.total and L.loaded==8 then
 local n=L.total
 b.full=b.full or n
 rows[#rows+1]=string.format("base %d/8 %.2f KB load %s repeat %+.2f KB",b.count,b.start,b.count<8 and string.format("%+.2f KB",b.full-b.start) or "N/A",n-b.full)
 for i,id in ipairs(A.ids) do rows[#rows+1]=string.format("%s %.2f KB",id,L.ram[i]) end
end

	rows[#rows+1]=timings()
	for _,v in ipairs(C.api.impact(true)) do rows[#rows+1]=v end
	return table.concat(rows," ; ")
end
function C.closeExport()
	if field then
		pcall(field.ClearFocus,field);pcall(field.Hide,field);pcall(field.SetText,field,"")
	end
end
function C.tools(msg)
	if msg=="profile" then
		if not enabled then
			if not C.api.now() then print("Minimal: timing N/A");return end
			samples={}
		end
		enabled=not enabled
		print("Minimal",enabled and "ON" or "OFF",timings())
		return
	end
	if not field then
		if attempts>=3 then error("reload required") end
		attempts=attempts+1
		local candidate=C.api.frame("EditBox",nil,UIParent,"InputBoxTemplate")
		candidate:Hide()
		candidate:SetSize(360,32);candidate:SetFrameStrata("DIALOG")
		candidate:SetPoint("CENTER");candidate:SetAutoFocus(false)
		candidate:SetScript("OnEscapePressed",C.closeExport)
		candidate:SetScript("OnEnterPressed",C.closeExport)
		field=candidate
	end
	local ticket
 if msg=="bug" then
  local tag=A.buildTag():gsub("/","-")
  if not tag:match("^%d+%-%d+$") then tag="unknown" end
  local issue=C.problem or "Core-MANUAL"
  if not issue:match("^%a+%-%u+$") then return end
  ticket="DUI39-"..tag.."-"..issue.."-"..C.language()
  print(C.bugLabel,ticket)
  print(C.disclosure)
  ticket="https://github.com/hosungsss/DunningUI-Season4/issues/new?title="..ticket.."&body="..ticket
 end
 local text=ticket or msg=="github" and "https://github.com/hosungsss/DunningUI-Season4" or msg=="links" and C.lastURL() or msg=="snapshot" and C.api.snapshot() or C.summary()
	C.closeDashboard();C.close()
	field:SetText(text);field:Show();field:SetFocus();field:HighlightText()
	print(msg=="github" and C.t("GitHub 주소 복사 Ctrl+C · 닫기 Esc|Copy GitHub URL with Ctrl+C · Esc to close") or "DunningUI: Ctrl+C / Esc")
end

function C.checkClient()
	local cfg,faults=C.state()
	print("DunningUI 4 Alpha 3.9",A.buildTag(),C.runtimeStatus())
	print(C.t("API 변경·누락|API changes / missing"),A.impact(true,true))
	for _,k in ipairs({"fps","latency"}) do
		local v,e=A.read(k)
		print(k,v and "OK" or e)
	end
	print("UI",UIParent and "OK" or "UNAVAILABLE",next(faults) and "CHECK" or "NO MODULE FAULT")
	print(C.counts())
	if C.utilityReady then C.featureCommand("conflicts") end
	print(C.t("상점 작업과 보호 프레임은 검사하지 않습니다.|Vendor actions and protected frames are untested."))
end



