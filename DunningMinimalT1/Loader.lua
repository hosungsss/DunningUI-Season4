local _,C=...
local A=C.api
local function noop() end
C.dismiss=noop
function C.restoreCaps() return true end
C.restoreWindows=C.restoreCaps
C.close=noop;C.closeDashboard=noop;C.cancelStudio=noop;C.inputPosition=noop
C.game={stop=noop,close=noop,armed=noop}
local loading,config
local shared={__index=C,__newindex=C}
local packages={shared="DunningMinimalT1_Shared",bags="DunningMinimalT1_Bags",utility="DunningMinimalT1_Utility",diagnostics="DunningMinimalT1_Diagnostics",game="DunningMinimalT1_Game",studio="DunningMinimalT1_Studio",options="DunningMinimalT1_Options"}
A.packages=packages
A.ids={"Core","Shared","Options","Game","Studio","Utility","Bags","Diagnostics"}
function A.policy(tag)
 if tag=="120107/71586" then return "TARGET" end
 if type(tag)=="string" and tag:match("^120107/[1-9]%d*$") then return "PATCH" end
 if tag=="120200/71601" then return "PTR" end
 return "UNTESTED"
end
function A.measure(key,values)
 if not A.resolve(key) then return end
 local ok,v=A.call(key.."Update")
 if not ok or A.restricted(v) or v==false then return end
 local sum,count=0,0
 for i,id in ipairs(A.ids) do
  local kind=id:lower()
  local pkg=packages[kind] or "DunningMinimalT1"
  local active=i==1 or C[kind.."Ready"]
  if not active then
   active=A.loaded(pkg,true)
   if active==nil then return end
  end
  local n
  if active then
   ok,n=A.call(key,pkg)
   if not ok or A.restricted(n) or type(n)~="number" or not (n>=0 and n<10000000) then return end
   sum=sum+n;count=count+1
  end
  if values then values[i]=n end
 end
 return sum,count
end
function C.benchmark()
 if A.combat() then return end
 if not C.bench then
  local start,count=A.measure("mem")
  if not start then print("RAM N/A");return end
  C.bench={start=start,count=count}
 end
 for i=2,8 do
  if not C.options(A.ids[i]:lower()) then print("Incomplete",A.ids[i]);return end
 end
 C.tools("export")
end
function C.options(kind)
	kind=kind or "options"
	local flag=kind.."Ready"
	if loading or A.combat() then return false end
	if C[flag] then return true end
	if DunningMinimalT133Bridge~=nil then return false end
	if not packages[kind] then return false end
	if kind~="utility" and kind~="bags" and kind~="shared" and not C.sharedReady and not C.options("shared") then return false end
	-- Stage callbacks and exports until the package confirms complete initialization.
	local staged=setmetatable({},{__index=C})
	local bridge=setmetatable({},{__index=staged,__newindex=staged})
	local pending,seen={},{}
	local function queue(fn)
		return function(name,a,b)
			assert(type(name)=="string" and type(b)=="function")
			if fn==C.register then
				assert(type(a)=="function" and not seen[name] and not C.registered(name))
				seen[name]=true
			else assert(type(a)=="string") end
			pending[#pending+1]={fn,name,a,b}
		end
	end
	staged.register=queue(C.register);staged.listen=queue(C.listen)
	loading=true
	DunningMinimalT133Bridge=bridge
	local invoked,ok,v=pcall(A.call,"loadUI",packages[kind])
	DunningMinimalT133Bridge=nil;loading=false
	if invoked and ok and not A.restricted(v) and v and rawget(staged,flag)==true then
		staged.register=nil;staged.listen=nil
		for k,entry in pairs(staged) do C[k]=entry end
		setmetatable(bridge,shared)
		C.installing=true
		for _,rec in ipairs(pending) do rec[1](unpack(rec,2)) end
		C.installing=nil
		if kind=="shared" then setmetatable(C.profiles,nil);for k,v in pairs(C.profileLib) do C.profiles[k]=v end;C.profileLib=nil
		elseif kind=="diagnostics" then setmetatable(A,{__index=C.metrics});A.inventory=nil end
		C.trace(kind,"LOADED")
		if kind=="options" then C.renderMenu(config) end
		for id in pairs(packages) do if not C[id.."Ready"] then return true end end
		-- All private module registrations have finished. Dispatch remains active.
		C.listen,C.register,C.layout=nil,nil,nil
		function C.options(id)
			id=id or "options"
			return packages[id]~=nil and C[id.."Ready"]==true and not A.combat()
		end
		return true
	end
	C.trace(kind,"LOAD FAILED")
	print(C.t("설정 모듈 확인|Check addon").." "..packages[kind].." /reload")
	return false
end
C.register("Menu",function(cfg)
	config=cfg
	if C.optionsReady then C.renderMenu(cfg) end
end,function() C.close() end)
