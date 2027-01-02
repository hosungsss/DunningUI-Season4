local C=DunningMinimalT133Bridge
if not C then return end
local U=C.ui
local A,P,L=C.api,C.profiles,{}
local function valid(s)
	return type(s)=="string" and #s>0 and #s<=48 and not s:find("[%c|]") and s:find("%S")~=nil
end
local function spec()
 local ok,i=A.call("spec")
 if not ok or A.restricted(i) then return end
 if type(i)~="number" or not (i>=1 and i<=10) then return end
 local got,id,title=A.call("specInfo",i)
 if not got or A.restricted(id) then return end
 if type(id)=="table" then title=id.name;id=id.specializationID or id.specID or id.id end
 if not A.restricted(id) and type(id)=="number" and id>0 and id<100000 then
  return id,not A.restricted(title) and valid(title) and title or tostring(id)
 end
end
L.spec=spec
function C.switchSpec()
	local id=spec()
	local b=id and P.db.bindings[id]
	if type(b)=="table" and valid(b.name) and type(b.shared)=="boolean" then
		if b.shared and P.account then
			local ids=DunningProfiles24T1.ids
			if not b.uid then b.uid=ids[b.name] end
			if not b.uid then return end
			if ids[b.name]~=b.uid then
				local found
				for n in pairs(P.account) do if ids[n]==b.uid then if found then return end;found=n end end
				if not found then return end
				b.name=found
			end
		end
		if not P.action("apply",b.name,b.shared) then print("DunningUI: /dmin profiles") end
	end
end

local fields={"hud","fps","latency","bags","right","coords","move","gryphon","advanced"}

function L.capture()
	local cfg=C.state()
	local bits={}
 for i,k in ipairs(fields) do bits[i]=cfg[k] and "1" or "0" end
 return "DU24:"..table.concat(bits)..":"..C.themeName()
end
local function decode(data)
	if type(data)~="string" or #data>40 then return end
	local bits,theme=data:match("^DU24:([01]+):(%a+)$")
	if not bits or #bits~=#fields or (theme~="Modern" and theme~="Heritage" and theme~="Minimal") then return end
	local cfg=C.state()
	for i,k in ipairs(fields) do cfg[k]=bits:sub(i,i)=="1" end
	if cfg.hud and not (cfg.fps or cfg.latency) then return end
	return cfg,theme:lower()
end
function L.apply(data)
	if A.combat() or not P.db then return false end
	local cfg,theme=decode(data)
	if not cfg or cfg.stock or cfg.safe then return false end
	local before=P.capture()
	if before==data then return true end
	if not C.applyProfile(cfg) then return false end
	if before~=P.db.backup then P.db.older=P.db.backup;P.db.backup=before end
	C.setTheme(theme)
	return true
end
function L.store(shared)
	if shared then return P.account end
	return P.db and P.db.profiles
end
function L.action(op,name,shared,value)
	local store=P.store(shared)
	if A.combat() or not P.db or not store then return false end
	if op=="older" then return P.apply(P.db.older) end
	if op=="backup" then return P.apply(P.db.backup) end
	if op=="unbind" then
		local id=spec()
		if not id then return false end
		P.db.bindings[id]=nil;return true
	end
	if not valid(name) then return false end
	if op=="delete" and value==name and store[name]~=nil then
		for id,b in pairs(P.db.bindings) do
			if type(b)=="table" and b.name==name and b.shared==(shared==true) then P.db.bindings[id]=nil end
		end
		if shared then DunningProfiles24T1.ids[name]=nil end
		store[name]=nil;return true
	end
	local data=store[name]
	if op=="apply" then return P.apply(data) end
	if op=="export" then if decode(data) then return data end;return false end
	if op=="bind" or op=="link" then
		local id=spec()
		if not id or not decode(data) then return false end
		if op=="link" and not P.apply(data) then return false end
		P.db.bindings[id]={name=name,shared=shared==true,uid=shared and DunningProfiles24T1.ids[name] or nil};return true
	end
	if op=="save" then data=P.capture()
	elseif op=="import" then data=value
	elseif op=="copy" or op=="rename" then
		if not valid(value) or store[value]~=nil or not decode(data) then return false end
		if op=="rename" then
			for _,b in pairs(P.db.bindings) do if type(b)=="table" and b.shared==(shared==true) and b.name==name then b.name=value end end
			if shared then local ids=DunningProfiles24T1.ids;ids[value]=ids[name];ids[name]=nil end
			store[name]=nil
		end
		name=value
	else return false end
	if not decode(data) or store[name]~=nil then return false end
	local count=0
	for _ in pairs(store) do count=count+1 end
	if count>=32 and op~="rename" then return false end
	if shared and op~="rename" then
		local a=DunningProfiles24T1
		a.seq=a.seq+1;a.ids[name]=a.seq
	end
	store[name]=data;return true
end

C.profileLib=L
C.sharedReady=C.layout and type(U.mount)=="function" and type(L.action)=="function"

function C.benchmark(start,count)
 if A.combat() then return end
 if not C.bench then
  if not start then start,count=A.measure("mem") end
  if not start then print("RAM N/A");return end
  C.bench={start=start,count=count}
 end
 for i=2,8 do
  if not C.options(A.ids[i]:lower()) then print("Incomplete",A.ids[i]);return end
 end
 C.tools("export")
end
function C.route(msg)
	if msg=="profile older" then return P.action("older") end
	local op,arg=msg:match("^(%w+) (.*)$")
	if op~="find" and op~="layout" then op=msg end
	local kind=(op=="game" or op=="studio") and op or op=="layout" and "studio"
		or (op=="profiles" or op=="compat" or op=="find" or op=="setup") and "options"
		or (op=="diag" or op=="check" or op=="report" or op=="snapshot" or op=="export" or op=="profile") and "diagnostics"
	if not kind then print("/dmin memory modules recovery profiles compat game optimize setup theme studio check hud fps latency right bags advanced sell repair gryphon move coords url links stock positions conflicts reset undo health retry report restore diag safe restart export profile snapshot");return end
	if not C.options(kind) then return end
	if op=="game" then C.game.open()
	elseif op=="studio" then if not pcall(C.studio) then C.cancelStudio();print("Studio: /dmin check") end
	elseif op=="layout" then C.layoutManage(arg)
	elseif op=="profiles" or op=="compat" then C.profileUI(op)
	elseif op=="find" then C.findSetting(arg)
	elseif op=="setup" then C.showSetup()
	elseif op=="diag" then C.closeExport();C.dashboard()
	elseif op=="check" then C.checkClient()
	elseif op=="report" then A.impact();A.report();print(A.perf());C.counts(true);C.command("health")
	else C.tools(op) end
end

do
local codes=" enUS koKR deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR "
function C.chooseLanguage(code)
 if C.api.combat() then return end
 if A.restricted(code) or type(code)~="string" then return end
 code=code:lower():gsub("[-_]","")
 if code=="esmx" then code="eses" elseif code=="engb" then code="enus" end
 if #code==4 and code~="auto" then code=code:sub(1,2)..code:sub(3):upper() end
 if code=="auto" then DunningUILanguage=nil
 elseif #code==4 and codes:find(" "..code.." ",1,true) then DunningUILanguage=code
 else print("/dmin lang auto"..codes);return end
 print("DunningUI",code,C.t("저장했습니다. /reload 입력 후 적용됩니다.|Saved. Use /reload to apply."))
end
end

