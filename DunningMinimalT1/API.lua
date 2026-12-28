local _,C=...
local A={}
C.api=A
local registry={
	junkCount={"C_MerchantFrame.GetNumJunkItems"},junk={"C_MerchantFrame.SellAllJunkItems"},junkOK={"C_MerchantFrame.IsSellAllJunkEnabled"},
	repair={"RepairAllItems"},cost={"GetRepairAllCost"},canRepair={"CanMerchantRepair"},money={"GetMoney"},
	shift={"IsShiftKeyDown"},map={"C_Map.GetBestMapForUnit"},position={"C_Map.GetPlayerMapPosition"},
	after={"C_Timer.After"},cursor={"GetCursorPosition"},hook={"hooksecurefunc"},bags={"C_Container.GetContainerNumFreeSlots"},
	addons={"C_AddOns.IsAddOnLoaded","IsAddOnLoaded"},
	fps={"GetFramerate"},latency={"GetNetStats"},clock={"C_Timer.NewTicker"},
	build={"GetBuildInfo"},combat={"InCombatLockdown"},secret={"issecretvalue"},
	elapsed={"debugprofilestop"},mem={"GetAddOnMemoryUsage"},memUpdate={"UpdateAddOnMemoryUsage"},
	cpu={"GetAddOnCPUUsage"},cpuUpdate={"UpdateAddOnCPUUsage"},
	loadUI={"C_AddOns.LoadAddOn","LoadAddOn"},spec={"C_SpecializationInfo.GetSpecialization","GetSpecialization"},specInfo={"C_SpecializationInfo.GetSpecializationInfo","GetSpecializationInfo"},rest={"IsResting"},
	info={"C_CVar.GetCVarInfo","GetCVarInfo"},write={"C_CVar.SetCVar","SetCVar"},
	instance={"IsInInstance"},challenge={"C_ChallengeMode.IsChallengeModeActive"},groupSize={"GetNumGroupMembers"},
	settings={"Settings.OpenToCategory","C_SettingsUtil.OpenSettingsPanel"},showPanel={"ShowUIPanel"},
	profiling={"C_CVar.GetCVar","GetCVar"},locale={"GetLocale"},frame={"CreateFrame"}
}

local primary,dual={},{}
for key,paths in pairs(registry) do
 if #paths==1 then primary[key]=paths[1] else dual[key]=paths end
end
registry=primary
local function lookup(path)
	local ns,method=path:match("^([%w_]+)%.([%w_]+)$")
	if not ns then return _G[path] end
	local obj=_G[ns]
	if type(obj)=="table" then return obj[method] end
end
local function resolve(key)
	local paths=registry[key] or dual[key]
	if not paths then return nil,"MISSING" end
	local single=type(paths)=="string"
	for i=1,single and 1 or #paths do
		local path=single and paths or paths[i]
		local fn=rawget(_G,path)
		if not fn or path:find(".",1,true) then
			local ok
			ok,fn=pcall(lookup,path)
			if not ok then if single then return nil,"UNREADABLE" end;fn=nil end
		end
		if type(fn)=="function" then return fn,path end
	end
	return nil,"MISSING"
end
local function call(key,...)
	local fn=resolve(key)
	if not fn then return false end
	return pcall(fn,...)
end
function A.bootstrap()
	return resolve("combat")~=nil and resolve("secret")~=nil
end
local function restricted(v)
	local fn=rawget(_G,"issecretvalue")
	if type(fn)~="function" then return true end
	local ok,result=pcall(fn,v)
	return not ok or result~=false
end
function A.combat()
	local ok,v=call("combat")
 if not ok or restricted(v) then return true end
 return v~=nil and v~=false
end
function A.locale()
	local ok,v=call("locale")
	if ok and type(v)=="string" and not A.restricted(v) then return v end
end
function A.frame(...)
	local fn=resolve("frame")
	if fn then local ok,v=pcall(fn,...);if ok then return v end end
end

function A.escape(name)
	if type(UISpecialFrames)=="table" then table.insert(UISpecialFrames,name) end
end
local tickerBroken
function A.timer(fn)
	local factory=resolve("clock")
	if not factory or tickerBroken==factory then error("ticker unavailable") end
	local alive=false
	local ok,v=pcall(factory,3,function() if alive then fn() end end)
	if ok and (type(v)=="table" or type(v)=="userdata") then
		local check,cancel=pcall(function() return v.Cancel end)
		if check and type(cancel)=="function" then
			alive=true
			return {Cancel=function() alive=false;cancel(v) end}
		end
	end
	tickerBroken=factory
	error("invalid ticker, reload required")
end
A.call=call
A.restricted=restricted
A.resolve=resolve
function A.loaded(id,strict)
 local ok,v,done=call("addons",id)
 if not ok or restricted(v) then return end
 if strict then
  if restricted(done) then return end
  if done~=nil and (type(done)~="boolean" or v~=done) then return end
 end
 if v==nil or v==false then return false end
 if v==true or v==1 then return true end
end
-- Read only public numbers before formatting.
local fps,ms,fpsText,msText
local function sample(key)
 local fn
 if key=="fps" then fn=GetFramerate elseif key=="latency" then fn=GetNetStats end
 if type(fn)~="function" then fn=resolve(key) end
	if not fn then return nil,"MISSING" end
	local v,_,_,world=fn()
	if key=="latency" then v=world end
	if restricted(v) then return nil,"RESTRICTED" end
	if type(v)~="number" or not (v>=0 and v<=1000000) then return nil,"INVALID" end
	if key=="latency" then
  if v~=ms then msText=string.format("%.0f",v);ms=v end
  return msText
 elseif key=="fps" then
  if v~=fps then fpsText=string.format("%.0f",v);fps=v end
  return fpsText
 end
 return string.format("%.0f",v)
end
function A.read(key)
	local ok,v,reason=pcall(sample,key)
	if not ok then return nil,"ERROR" end
	return v,reason
end
function A.baseline(old,store)
	local keys,codes,prior={},{},{}
	for k in pairs(registry) do keys[#keys+1]=k end
	for k in pairs(dual) do keys[#keys+1]=k end
 table.sort(keys)
 -- Preserve the previous compact inventory when inserting junkCount.
 if type(old)=="string" and old:sub(1,4)=="A29:" and #old==3+#keys then
  for i,k in ipairs(keys) do
   if k=="junkCount" then old=old:sub(1,i+3).."-"..old:sub(i+4);break end
  end
 end
	for i,k in ipairs(keys) do
		local _,path=resolve(k)
		local p=registry[k] or dual[k]
		local first=type(p)=="string" and p or p[1]
		local last=type(old)=="table" and old[k] or type(old)=="string" and  #old==4+#keys and old:sub(1,4)=="A29:" and old:sub(4+i,4+i)
		if last=="?" then last="UNREADABLE" elseif last=="1" then last=first elseif last=="2" and type(p)=="table" then last=p[2] elseif last=="0" then last="MISSING" end
		if last~=path and (last=="MISSING" or last=="UNREADABLE" or last==first or type(p)=="table" and last==p[2]) then prior[k]=last end
		codes[i]=path=="MISSING" and "0" or path=="UNREADABLE" and "?" or path==first and "1" or "2"
	end
	store.paths="A29:"..table.concat(codes)
	A.inventory={registry,lookup,prior,store.paths,dual}
end
function A.ready(name,cfg)
	if name=="Display" and cfg.hud then return resolve("clock")~=nil end
	if name=="Menu" then return resolve("frame")~=nil end
	return true
end
function A.buildTag()
	local ok,_,b,_,toc=call("build")
	if not ok or restricted(b) or restricted(toc) then return "unknown" end
	if type(toc)~="number" or (type(b)~="string" and type(b)~="number") then return "unknown" end
	local digits=tostring(b)
	if #digits>12 or not digits:match("^%d+$") then return "unknown" end
	return tostring(toc).."/"..digits
end

setmetatable(A,{__index=function(_,k)
	if k=="report" or k=="impact" or k=="perf" or k=="now" or k=="snapshot" then
		if C.metrics or C.options("diagnostics") then return C.metrics[k] end
		return function() if k=="impact" then return {} end end
	end
end})
